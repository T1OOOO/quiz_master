import 'dart:convert';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import 'organ_atlas_models.dart';

const anatomyMeshAsset = 'assets/quizipedia/anatomy-3d.json';
const _systems = {
  'bones': ('Skeleton', 'Скелет', 0xffe5cfad),
  'nerves': ('Nervous system', 'Нервная система', 0xffecb38b),
  'circulation': ('Circulation', 'Кровообращение', 0xffda5a66),
  'breathing': ('Respiratory system', 'Дыхательная система', 0xffe79499),
  'digestion': ('Digestion', 'Пищеварение', 0xffc67d4f),
  'urinary': ('Urinary system', 'Мочевыделительная система', 0xffbd7779),
  'glands': ('Glands', 'Железы', 0xffedbd78),
  'reproductive': (
    'Reproductive anatomy',
    'Репродуктивная система',
    0xffcf8389,
  ),
  'surface': ('Body surface', 'Поверхность тела', 0xffd6aa8f),
};
const _structureColors = {
  'liver': 0xffad5255,
  'gallbladder': 0xff8fa550,
  'pancreas': 0xffe9b761,
  'large_intestine': 0xffa96f83,
  'kidneys': 0xffac566e,
};

class OrganAtlas3D extends StatefulWidget {
  const OrganAtlas3D({
    super.key,
    required this.atlas,
    required this.bundle,
    required this.onDetails,
    required this.onDiagrams,
    required this.onPractice,
  });
  final OrganAtlas atlas;
  final AssetBundle bundle;
  final ValueChanged<OrganStructure> onDetails;
  final VoidCallback onDiagrams, onPractice;

  @override
  State<OrganAtlas3D> createState() => _OrganAtlas3DState();
}

class _OrganAtlas3DState extends State<OrganAtlas3D> {
  late Future<List<_Mesh>> _loading = _load();
  final _frame = _Frame();
  String _mode = 'all';
  String? _selected;
  bool _isolated = false;
  bool _mouseDrag = false;
  double _movement = 0;
  double _yaw = .20, _pitch = .04, _zoom = 1, _gestureZoom = 1;
  bool get _ru => Localizations.localeOf(context).languageCode == 'ru';
  String t(String en, String ru) => _ru ? ru : en;
  String name(OrganStructure item) => _ru ? item.nameRu : item.nameEn;

  Future<List<_Mesh>> _load() async {
    final rows =
        jsonDecode(await widget.bundle.loadString(anatomyMeshAsset)) as List;
    final organs = {for (final item in widget.atlas.organs) item.id: item};
    return [
      for (final row in rows)
        if (organs[row['id']] case final item?)
          _Mesh(
            item,
            row['system'] as String,
            List<int>.from(row['points'] as List),
            List<int>.from(row['faces'] as List),
          ),
    ];
  }

  void _reset() {
    _yaw = .20;
    _pitch = .04;
    _zoom = 1;
  }

  void _scale(double value) => setState(() => _zoom = value.clamp(.65, 5.0));

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(t('Human body in 3D', 'Человек в 3D')),
      actions: [
        IconButton(
          onPressed: widget.onPractice,
          tooltip: t('Anatomy practice', 'Тренировка по анатомии'),
          icon: const Icon(Icons.quiz_outlined),
        ),
        TextButton(onPressed: widget.onDiagrams, child: const Text('2D')),
      ],
    ),
    body: SafeArea(
      child: FutureBuilder<List<_Mesh>>(
        future: _loading,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          final all = snapshot.data;
          if (all == null || all.isEmpty) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    t('3D model unavailable', 'Не удалось загрузить 3D-модель'),
                  ),
                  TextButton(
                    onPressed: () => setState(() => _loading = _load()),
                    child: Text(t('Retry', 'Повторить')),
                  ),
                  TextButton(
                    onPressed: widget.onDiagrams,
                    child: Text(t('Open diagrams', 'Открыть схемы')),
                  ),
                ],
              ),
            );
          }
          final visible = all
              .where(
                (m) =>
                    (_mode == 'all' && m.system != 'surface') ||
                    (_mode == 'organs' &&
                        m.system != 'bones' &&
                        m.system != 'surface') ||
                    m.system == _mode,
              )
              .toList();
          final scene = _isolated
              ? visible.where((mesh) => mesh.item.id == _selected).toList()
              : visible;
          final colors = Theme.of(context).colorScheme;
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                child: Row(
                  children: [
                    Expanded(
                      child: DropdownButton<String>(
                        key: const Key('anatomy-3d-layer'),
                        isExpanded: true,
                        value: _mode,
                        items: [
                          DropdownMenuItem(
                            value: 'all',
                            child: Text(
                              t('Skeleton and organs', 'Скелет и органы'),
                            ),
                          ),
                          DropdownMenuItem(
                            value: 'organs',
                            child: Text(
                              t('Internal organs', 'Внутренние органы'),
                            ),
                          ),
                          for (final entry in _systems.entries)
                            DropdownMenuItem(
                              value: entry.key,
                              child: Text(t(entry.value.$1, entry.value.$2)),
                            ),
                        ],
                        onChanged: (value) {
                          if (value != null)
                            setState(() {
                              _mode = value;
                              _selected = null;
                              _isolated = false;
                              _reset();
                            });
                        },
                      ),
                    ),
                    IconButton(
                      tooltip: t('Front', 'Вид спереди'),
                      onPressed: () => setState(() {
                        _yaw = 0;
                        _pitch = 0;
                      }),
                      icon: const Icon(Icons.person_outline),
                    ),
                    IconButton(
                      tooltip: t('Reset view', 'Вернуть исходный вид'),
                      onPressed: () => setState(_reset),
                      icon: const Icon(Icons.center_focus_strong),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 12),
                  clipBehavior: Clip.antiAlias,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    gradient: const RadialGradient(
                      radius: .8,
                      colors: [Color(0xff294742), Color(0xff101f26)],
                    ),
                  ),
                  child: Stack(
                    children: [
                      RepaintBoundary(
                        child: Listener(
                          onPointerDown: (event) {
                            _mouseDrag = event.kind == PointerDeviceKind.mouse;
                            _movement = 0;
                          },
                          onPointerUp: (_) => _mouseDrag = false,
                          onPointerCancel: (_) => _mouseDrag = false,
                          onPointerMove: (event) {
                            _movement += event.delta.distance;
                            if (_mouseDrag &&
                                event.buttons == kPrimaryMouseButton) {
                              setState(() {
                                _yaw += event.delta.dx * .012;
                                _pitch = (_pitch + event.delta.dy * .012).clamp(
                                  -1.45,
                                  1.45,
                                );
                              });
                            }
                          },
                          onPointerSignal: (event) {
                            if (event is PointerScrollEvent)
                              _scale(
                                _zoom * math.exp(-event.scrollDelta.dy / 600),
                              );
                          },
                          child: GestureDetector(
                            key: const Key('anatomy-3d-canvas'),
                            behavior: HitTestBehavior.opaque,
                            onScaleStart: (_) => _gestureZoom = _zoom,
                            onScaleUpdate: (event) => setState(() {
                              if (_mouseDrag) return;
                              if (event.pointerCount > 1) {
                                _zoom = (_gestureZoom * event.scale).clamp(
                                  .65,
                                  5.0,
                                );
                              } else {
                                _yaw += event.focalPointDelta.dx * .012;
                                _pitch =
                                    (_pitch + event.focalPointDelta.dy * .012)
                                        .clamp(-1.45, 1.45);
                              }
                            }),
                            onTapUp: (event) {
                              if (_movement > 12) return;
                              final item = _frame.pick(event.localPosition);
                              if (item != null) {
                                setState(() => _selected = item.id);
                                widget.onDetails(item);
                              }
                            },
                            child: CustomPaint(
                              painter: _BodyPainter(
                                scene,
                                _frame,
                                _yaw,
                                _pitch,
                                _zoom,
                                _selected,
                              ),
                              child: const SizedBox.expand(),
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        bottom: 8,
                        right: 8,
                        child: Material(
                          color: colors.surface,
                          borderRadius: BorderRadius.circular(12),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                tooltip: t('Zoom out', 'Отдалить'),
                                onPressed: () => _scale(_zoom / 1.25),
                                icon: const Icon(Icons.remove),
                              ),
                              IconButton(
                                tooltip: t('Zoom in', 'Приблизить'),
                                onPressed: () => _scale(_zoom * 1.25),
                                icon: const Icon(Icons.add),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                child: Row(
                  children: [
                    Expanded(
                      child: DropdownButton<String>(
                        isExpanded: true,
                        value: _selected,
                        hint: Text(
                          t('Choose a structure', 'Выбрать структуру'),
                        ),
                        items: [
                          for (final mesh in visible)
                            DropdownMenuItem(
                              value: mesh.item.id,
                              child: Text(
                                name(mesh.item),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                        ],
                        onChanged: (value) {
                          if (value != null) {
                            setState(() => _selected = value);
                            widget.onDetails(widget.atlas.organ(value));
                          }
                        },
                      ),
                    ),
                    IconButton(
                      tooltip: _isolated
                          ? t('Show layer', 'Показать слой')
                          : t(
                              'Isolate selected',
                              'Оставить выбранную структуру',
                            ),
                      onPressed: _selected == null
                          ? null
                          : () => setState(() {
                              _isolated = !_isolated;
                              _reset();
                            }),
                      icon: Icon(
                        _isolated
                            ? Icons.layers_outlined
                            : Icons.filter_center_focus,
                      ),
                    ),
                    IconButton(
                      tooltip: t('Model source', 'Источник 3D-моделей'),
                      icon: const Icon(Icons.info_outline),
                      onPressed: () => showAboutDialog(
                        context: context,
                        applicationName: 'BodyParts3D',
                        children: [
                          const Text(
                            'BodyParts3D, © The Database Center for Life Science licensed under CC Attribution 4.0 International',
                          ),
                          Text(
                            t(
                              'Teaching meshes are grouped, simplified and recolored.',
                              'Модели сгруппированы, упрощены и окрашены для атласа.',
                            ),
                          ),
                          TextButton(
                            onPressed: () => launchUrl(
                              Uri.https(
                                'dbarchive.biosciencedbc.jp',
                                '/en/bodyparts3d/lic.html',
                              ),
                            ),
                            child: Text(
                              t('Source and license', 'Источник и лицензия'),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    ),
  );
}

class _Mesh {
  _Mesh(this.item, this.system, this.points, this.faces);
  final OrganStructure item;
  final String system;
  final List<int> points, faces;
}

typedef _Triangle = ({
  Offset a,
  Offset b,
  Offset c,
  double z,
  int color,
  OrganStructure item,
});

class _Frame {
  List<_Triangle> triangles = [];
  OrganStructure? pick(Offset p) {
    double side(Offset a, Offset b) =>
        (b.dx - a.dx) * (p.dy - a.dy) - (b.dy - a.dy) * (p.dx - a.dx);
    for (final f in triangles.reversed) {
      final x = side(f.a, f.b), y = side(f.b, f.c), z = side(f.c, f.a);
      if ((x >= 0 && y >= 0 && z >= 0) || (x <= 0 && y <= 0 && z <= 0))
        return f.item;
    }
    return null;
  }
}

class _BodyPainter extends CustomPainter {
  _BodyPainter(
    this.meshes,
    this.frame,
    this.yaw,
    this.pitch,
    this.zoom,
    this.selected,
  );
  final List<_Mesh> meshes;
  final _Frame frame;
  final double yaw, pitch, zoom;
  final String? selected;

  @override
  void paint(Canvas canvas, Size size) {
    var minY = double.infinity, maxY = double.negativeInfinity;
    var minX = double.infinity,
        maxX = double.negativeInfinity,
        minZ = double.infinity,
        maxZ = double.negativeInfinity;
    for (final mesh in meshes) {
      final p = mesh.points;
      for (var i = 0; i < p.length; i += 3) {
        minX = math.min(minX, p[i].toDouble());
        maxX = math.max(maxX, p[i].toDouble());
        minZ = math.min(minZ, p[i + 1].toDouble());
        maxZ = math.max(maxZ, p[i + 1].toDouble());
        minY = math.min(minY, p[i + 2].toDouble());
        maxY = math.max(maxY, p[i + 2].toDouble());
      }
    }
    final centerX = (minX + maxX) / 2,
        centerY = (minY + maxY) / 2,
        centerZ = (minZ + maxZ) / 2;
    final scale =
        .88 *
        zoom *
        math.min(
          size.width / math.max(1, math.max(maxX - minX, maxZ - minZ)),
          size.height / math.max(1, maxY - minY),
        );
    final cy = math.cos(yaw),
        sy = math.sin(yaw),
        cp = math.cos(pitch),
        sp = math.sin(pitch);
    final triangles = <_Triangle>[];
    for (final m in meshes) {
      final projected = <Offset>[], depths = <double>[];
      final color = Color(
        selected == m.item.id
            ? 0xffffd277
            : _structureColors[m.item.id] ?? _systems[m.system]!.$3,
      );
      for (var i = 0; i < m.points.length; i += 3) {
        final x = (m.points[i] - centerX) * scale,
            v = (m.points[i + 2] - centerY) * scale,
            z = (centerZ - m.points[i + 1]) * scale;
        final horizontal = x * cy + z * sy, depth = z * cy - x * sy;
        projected.add(
          Offset(
            size.width / 2 + horizontal,
            size.height / 2 - (v * cp - depth * sp),
          ),
        );
        depths.add(v * sp + depth * cp);
      }
      for (var i = 0; i < m.faces.length; i += 3) {
        final a = m.faces[i], b = m.faces[i + 1], c = m.faces[i + 2];
        final pa = projected[a], pb = projected[b], pc = projected[c];
        final u = pb - pa,
            v = pc - pa,
            uz = depths[b] - depths[a],
            vz = depths[c] - depths[a];
        final nx = u.dy * vz - uz * v.dy,
            ny = uz * v.dx - u.dx * vz,
            nz = u.dx * v.dy - u.dy * v.dx;
        if (nz.abs() < .015) continue;
        final light =
            ((nx * -.30 + ny * -.45 + nz * .84) /
                    math.sqrt(nx * nx + ny * ny + nz * nz))
                .abs()
                .clamp(0.0, 1.0);
        final lit = Color.lerp(
          Colors.black,
          color,
          .48 + .52 * light,
        )!.toARGB32();
        triangles.add((
          a: pa,
          b: pb,
          c: pc,
          z: (depths[a] + depths[b] + depths[c]) / 3,
          color: lit,
          item: m.item,
        ));
      }
    }
    triangles.sort((a, b) => a.z.compareTo(b.z));
    frame.triangles = triangles;
    if (triangles.isEmpty) return;
    final points = Float32List(triangles.length * 6),
        colors = Int32List(triangles.length * 3);
    for (var i = 0; i < triangles.length; i++) {
      final f = triangles[i], p = i * 6;
      points[p] = f.a.dx;
      points[p + 1] = f.a.dy;
      points[p + 2] = f.b.dx;
      points[p + 3] = f.b.dy;
      points[p + 4] = f.c.dx;
      points[p + 5] = f.c.dy;
      colors.fillRange(i * 3, i * 3 + 3, f.color);
    }
    canvas.drawVertices(
      ui.Vertices.raw(ui.VertexMode.triangles, points, colors: colors),
      BlendMode.dst,
      Paint(),
    );
  }

  @override
  bool shouldRepaint(_BodyPainter old) =>
      yaw != old.yaw ||
      pitch != old.pitch ||
      zoom != old.zoom ||
      selected != old.selected ||
      !identical(meshes, old.meshes);
}
