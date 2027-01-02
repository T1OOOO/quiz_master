// A flag quiz in a WebXR headset; without one the same scene is turned by drag.
// Plain WebGL 2 and WebXR: the scene is a few textured meshes, no engine needed.
const params = new URLSearchParams(location.search);
const ru = (params.get('lang') || navigator.language).startsWith('ru');
const t = (a, b) => (ru ? a : b);
const $ = id => document.getElementById(id);

// ---- questions
// One code per distinct flag: territories that fly another country's are out.
const CODES = ('ad ae af ag al am ao ar at au az ba bb bd be bf bg bh bi bj bn bo br bs bt bw by bz ca cd cf cg ch ci cl cm cn co cr cu cv cy cz ' +
  'de dj dk dm do dz ec ee eg er es et fi fj fm fr ga gb gd ge gh gm gn gq gr gt gw gy hn hr ht hu id ie il in iq ir is it jm jo jp ' +
  'ke kg kh ki km kn kp kr kw kz la lb lc li lk lr ls lt lu lv ly ma mc md me mg mh mk ml mm mn mr mt mu mv mw mx my mz ' +
  'na ne ng ni nl no np nr nz om pa pe pg ph pk pl pt pw py qa ro rs ru rw sa sb sc sd se sg si sk sl sm sn so sr ss st sv sy sz ' +
  'td tg th tj tl tm tn to tr tt tv tz ua ug us uy uz va vc ve vn vu ws ye za zm zw').split(' ');
// Flags nobody can tell apart at a glance never meet in one question.
const TWINS = ['id mc', 'ro td', 'nl lu', 'ie ci', 'au nz', 'ml gn', 'si sk', 'no is', 'id pl', 'mc pl', 'in ne', 'sn ml', 'ec co', 'co ve', 'ec ve'];
const names = new Intl.DisplayNames([ru ? 'ru' : 'en'], { type: 'region' });
const nameOf = code => names.of(code.toUpperCase());
const flagOf = code => `assets/assets/quizipedia/flag-${code}.png`;
const shuffle = list => {
  const a = [...list];
  for (let i = a.length - 1; i > 0; i--) {
    const j = Math.floor(Math.random() * (i + 1));
    [a[i], a[j]] = [a[j], a[i]];
  }
  return a;
};
const clash = (a, b) => TWINS.includes(`${a} ${b}`) || TWINS.includes(`${b} ${a}`);
function buildRound(count = 10) {
  return shuffle(CODES).slice(0, count).map(answer => {
    const options = [answer];
    for (const code of shuffle(CODES)) {
      if (options.length === 4) break;
      if (!options.includes(code) && !options.some(o => clash(o, code))) options.push(code);
    }
    return { answer, options: shuffle(options) };
  });
}

// ---- state
let screen = 'menu', byName = false, round = [], index = 0, score = 0, chosen = null;
function start(mode) {
  byName = mode; round = buildRound(); index = score = 0; chosen = null; screen = 'question';
  for (const q of round) for (const code of q.options) picture(flagOf(code));
  cat('geography'); paint(); announce();
}
function answer(i) {
  if (screen !== 'question' || chosen !== null) return;
  const q = round[index];
  chosen = q.options[i];
  const right = chosen === q.answer;
  if (right) score++;
  cat(right ? 'holiday' : 'psychology');
  $('live').textContent = right ? t('Верно', 'Correct') : t(`Неверно. Ответ: ${nameOf(q.answer)}`, `Wrong. The answer is ${nameOf(q.answer)}`);
  paint();
}
function next() {
  chosen = null;
  if (++index === round.length) { screen = 'result'; cat(score > 5 ? 'holiday' : 'preparation'); $('live').textContent = `${score} / ${round.length}`; }
  else { cat('geography'); announce(); }
  paint();
}
function announce() {
  const q = round[index];
  $('live').textContent = `${index + 1} / ${round.length}. ${byName ? nameOf(q.answer) + '. ' + t('Где флаг этой страны?', 'Which flag is it?') : t('Чей это флаг?', 'Whose flag is it?')}`;
}

// ---- pictures
const pictures = new Map();
function picture(url) {
  let p = pictures.get(url);
  if (!p) {
    p = new Image();
    pictures.set(url, p);
    p.onload = () => paint();
    p.src = url;
  }
  return p;
}

// ---- the board: one canvas, one list of buttons
const W = 1280, H = 960;
const board = new OffscreenCanvas(W, H), c = board.getContext('2d');
let buttons = [], hover = -1, boardDirty = true;
const TILE = ['#1f5f95', '#1a6355', '#5a4a9c', '#8a4a5e'];
function box(x, y, w, h, r, fill, stroke, line = 2) {
  c.beginPath(); c.roundRect(x, y, w, h, r);
  c.fillStyle = fill; c.fill();
  if (stroke) { c.lineWidth = line; c.strokeStyle = stroke; c.stroke(); }
}
function text(s, x, y, size, { align = 'left', color = '#f3f8ff', weight = 800, width = 1e4 } = {}) {
  c.fillStyle = color; c.textAlign = align; c.textBaseline = 'middle';
  do c.font = `${weight} ${size}px Nunito, sans-serif`; while (c.measureText(s).width > width && --size > 18);
  c.fillText(s, x, y);
}
function flag(code, x, y, w, h) {
  const p = picture(flagOf(code));
  if (!p.naturalWidth) return;
  const k = Math.min(w / p.naturalWidth, h / p.naturalHeight), a = p.naturalWidth * k, b = p.naturalHeight * k;
  c.save(); c.beginPath(); c.roundRect(x + (w - a) / 2, y + (h - b) / 2, a, b, 10); c.clip();
  c.imageSmoothingQuality = 'high';
  c.drawImage(p, x + (w - a) / 2, y + (h - b) / 2, a, b); c.restore();
}
function button(x, y, w, h, act, { fill = '#203551', stroke = '#3f5f82' } = {}) {
  const hot = act && hover === buttons.length;
  box(x, y, w, h, 24, hot ? '#2b527d' : fill, hot ? '#87caff' : stroke, hot ? 6 : 3);
  buttons.push({ x, y, w, h, act });
}
function action(label, y, act) {
  const hot = hover === buttons.length;
  box(390, y, 500, 92, 26, hot ? '#b9e0ff' : '#87caff');
  text(label, 640, y + 48, 40, { align: 'center', color: '#062b49' });
  buttons.push({ x: 390, y, w: 500, h: 92, act });
}
function paint() {
  buttons = [];
  c.clearRect(0, 0, W, H);
  box(8, 8, W - 16, H - 16, 48, '#182840', '#3f5f82', 6);
  c.save(); c.beginPath(); c.roundRect(11, 11, W - 22, H - 22, 45); c.clip();
  c.fillStyle = '#164b76'; c.fillRect(0, 0, W, 126); c.restore();
  if (screen === 'menu') {
    text(t('Квизипедия в VR', 'Quizipedia in VR'), 640, 70, 54, { align: 'center' });
    text(t('Флаги мира, 10 вопросов', 'World flags, 10 questions'), 640, 200, 42, { align: 'center', color: '#bed1e9' });
    [[false, t('Угадай страну по флагу', 'Name the country'), 'br'], [true, t('Найди флаг страны', 'Find the flag'), 'jp']].forEach(([mode, label, code], i) => {
      const y = 290 + i * 290;
      button(130, y, 1020, 240, () => start(mode));
      flag(code, 170, y + 35, 260, 170);
      text(label, 480, y + 122, 50, { width: 630 });
    });
  } else if (screen === 'question') {
    const q = round[index];
    text(`${index + 1} / ${round.length}`, 60, 70, 40);
    text(byName ? t('Где флаг этой страны?', 'Which flag is it?') : t('Чей это флаг?', 'Whose flag is it?'), 640, 70, 46, { align: 'center' });
    text(`★ ${score}`, W - 60, 70, 40, { align: 'right', color: '#ffd486' });
    if (byName) text(nameOf(q.answer), 640, 205, 72, { align: 'center', width: 1120 });
    else flag(q.answer, 340, 150, 600, 300);
    q.options.forEach((code, i) => {
      const tall = byName, w = 560, h = tall ? 250 : 140;
      const x = 60 + (i % 2) * 600, y = (tall ? 275 : 480) + Math.floor(i / 2) * (h + 24);
      const good = chosen !== null && code === q.answer, bad = chosen === code && !good;
      button(x, y, w, h, chosen === null ? () => answer(i) : null,
        good ? { fill: '#135441', stroke: '#95d6a4' } : bad ? { fill: '#713543', stroke: '#ffb4ab' } : {});
      box(x + 24, y + h / 2 - 34, 68, 68, 20, TILE[i]);
      text(good ? '✓' : bad ? '✕' : 'ABCD'[i], x + 58, y + h / 2 + 2, 40, { align: 'center' });
      if (tall) {
        flag(code, x + 120, y + 25, w - 150, chosen === null ? h - 50 : h - 92);
        if (chosen !== null) text(nameOf(code), x + 325, y + h - 32, 32, { align: 'center', width: w - 160 });
      } else text(nameOf(code), x + 118, y + h / 2 + 2, 40, { width: w - 150 });
    });
    if (chosen !== null) action(t('Дальше', 'Next'), 832, next);
  } else {
    text(t('Итог', 'Result'), 640, 70, 54, { align: 'center' });
    text(`${score} / ${round.length}`, 640, 330, 170, { align: 'center', color: '#ffd486' });
    text(score === round.length ? t('Ни одной ошибки!', 'Not a single mistake!') : score > 5 ? t('Отличный результат!', 'Great result!') : t('Кот верит: дальше будет лучше', 'The cat believes in you'), 640, 490, 46, { align: 'center', width: 1120 });
    action(t('Ещё раунд', 'Play again'), 610, () => start(byName));
    action(t('Сменить режим', 'Change mode'), 740, () => { screen = 'menu'; cat('geography'); paint(); });
  }
  if (hover >= buttons.length) hover = -1;
  boardDirty = true;
}

// ---- matrices, column-major
const mul = (a, b) => {
  const o = new Float32Array(16);
  for (let i = 0; i < 4; i++) for (let j = 0; j < 4; j++) for (let k = 0; k < 4; k++) o[i * 4 + j] += a[k * 4 + j] * b[i * 4 + k];
  return o;
};
const place = (x, y, z, turn = 0, sx = 1, sy = 1, sz = 1) => {
  const s = Math.sin(turn), k = Math.cos(turn);
  return new Float32Array([k * sx, 0, -s * sx, 0, 0, sy, 0, 0, s * sz, 0, k * sz, 0, x, y, z, 1]);
};
const perspective = (fovY, aspect, near = .05, far = 100) => {
  const f = 1 / Math.tan(fovY / 2);
  return new Float32Array([f / aspect, 0, 0, 0, 0, f, 0, 0, 0, 0, (far + near) / (near - far), -1, 0, 0, 2 * far * near / (near - far), 0]);
};

// ---- WebGL
const canvas = $('view');
const gl = canvas.getContext('webgl2', { xrCompatible: true, antialias: true });
if (!gl) { $('note').textContent = t('Браузер не умеет показывать 3D', 'This browser cannot show 3D'); throw new Error('no WebGL 2'); }
const shader = (kind, source) => { const s = gl.createShader(kind); gl.shaderSource(s, source); gl.compileShader(s); return s; };
const program = gl.createProgram();
gl.attachShader(program, shader(gl.VERTEX_SHADER, `#version 300 es
layout(location=0) in vec3 p; layout(location=1) in vec2 uv; uniform mat4 m; out vec2 v;
void main(){ gl_Position = m*vec4(p,1.); gl_PointSize = 1.5+2.5*uv.x; v = uv; }`));
gl.attachShader(program, shader(gl.FRAGMENT_SHADER, `#version 300 es
precision mediump float; in vec2 v; uniform sampler2D s; uniform vec4 tint; uniform int mode; out vec4 o;
void main(){
  if(mode==0) o = texture(s,v)*tint;
  else if(mode==1) o = tint;
  else if(mode==2){ vec2 d = gl_PointCoord-.5; o = vec4(tint.rgb, tint.a*v.y*smoothstep(.5,.1,length(d))); }
  else { float r = length(v-.5)*2.; o = vec4(tint.rgb, tint.a*(1.-smoothstep(mode==4?.7:.0,1.,r))); }
  o.rgb *= o.a; }`));
gl.linkProgram(program);
if (!gl.getProgramParameter(program, gl.LINK_STATUS)) throw new Error(gl.getProgramInfoLog(program));
const at = Object.fromEntries(['m', 'tint', 'mode'].map(n => [n, gl.getUniformLocation(program, n)]));
function mesh(data, kind, indices) {
  const vao = gl.createVertexArray();
  gl.bindVertexArray(vao);
  gl.bindBuffer(gl.ARRAY_BUFFER, gl.createBuffer());
  gl.bufferData(gl.ARRAY_BUFFER, new Float32Array(data), gl.STATIC_DRAW);
  gl.enableVertexAttribArray(0); gl.vertexAttribPointer(0, 3, gl.FLOAT, false, 20, 0);
  gl.enableVertexAttribArray(1); gl.vertexAttribPointer(1, 2, gl.FLOAT, false, 20, 12);
  if (indices) {
    gl.bindBuffer(gl.ELEMENT_ARRAY_BUFFER, gl.createBuffer());
    gl.bufferData(gl.ELEMENT_ARRAY_BUFFER, new Uint16Array(indices), gl.STATIC_DRAW);
  }
  gl.bindVertexArray(null);
  return { vao, kind, count: indices ? indices.length : data.length / 5, indexed: !!indices };
}
const quad = mesh([-.5, -.5, 0, 0, 1, .5, -.5, 0, 1, 1, -.5, .5, 0, 0, 0, .5, .5, 0, 1, 0], gl.TRIANGLE_STRIP);
const disc = mesh([-.5, 0, .5, 0, 1, .5, 0, .5, 1, 1, -.5, 0, -.5, 0, 0, .5, 0, -.5, 1, 0], gl.TRIANGLE_STRIP);
const beam = mesh([0, 0, 0, 0, 0, 0, 0, -1, 0, 0], gl.LINES);
const stars = (() => {
  const d = [];
  for (let i = 0; i < 900; i++) {
    const y = Math.random() * 1.2 - .2, a = Math.random() * 6.2832, r = Math.sqrt(Math.max(0, 1 - y * y));
    d.push(r * Math.cos(a) * 40, y * 40, r * Math.sin(a) * 40, Math.random(), .25 + Math.random() * .75);
  }
  return mesh(d, gl.POINTS);
})();
const ball = (() => {
  const d = [], ix = [], rows = 32, cols = 64;
  for (let r = 0; r <= rows; r++) for (let q = 0; q <= cols; q++) {
    const a = Math.PI * r / rows, b = 2 * Math.PI * q / cols;
    d.push(-Math.sin(a) * Math.cos(b), Math.cos(a), Math.sin(a) * Math.sin(b), q / cols, r / rows);
    if (r < rows && q < cols) { const i = r * (cols + 1) + q; ix.push(i, i + cols + 1, i + 1, i + 1, i + cols + 1, i + cols + 2); }
  }
  return mesh(d, gl.TRIANGLES, ix);
})();
function texture(source) {
  const tex = gl.createTexture();
  if (source) upload(tex, source);
  return tex;
}
function upload(tex, source) {
  gl.bindTexture(gl.TEXTURE_2D, tex);
  gl.pixelStorei(gl.UNPACK_PREMULTIPLY_ALPHA_WEBGL, false);
  gl.texImage2D(gl.TEXTURE_2D, 0, gl.RGBA, gl.RGBA, gl.UNSIGNED_BYTE, source);
  gl.generateMipmap(gl.TEXTURE_2D);
  gl.texParameteri(gl.TEXTURE_2D, gl.TEXTURE_MIN_FILTER, gl.LINEAR_MIPMAP_LINEAR);
  gl.texParameteri(gl.TEXTURE_2D, gl.TEXTURE_WRAP_S, gl.CLAMP_TO_EDGE);
  gl.texParameteri(gl.TEXTURE_2D, gl.TEXTURE_WRAP_T, gl.CLAMP_TO_EDGE);
}
const loaded = new Map();
function remote(url) {
  if (!loaded.has(url)) {
    loaded.set(url, null);
    const p = new Image();
    p.onload = () => loaded.set(url, texture(p));
    p.src = url;
  }
  return loaded.get(url);
}
let catName = 'geography';
function cat(name) { catName = name; remote(catUrl()); }
const catUrl = () => `assets/assets/categories/cat-atlas/${catName}.webp`;
['holiday', 'psychology', 'preparation', 'geography'].forEach(cat);
const boardTexture = texture();

// ---- scene: metres, the player stands at 0,0 and looks to -z
const PW = 1.8, PH = PW * H / W, PY = 1.5, PZ = -1.9;
const panel = place(0, PY, PZ, 0, PW, PH);
function drawMesh(mesh, matrix, mode, tint = [1, 1, 1, 1], tex = null) {
  gl.uniformMatrix4fv(at.m, false, matrix);
  gl.uniform1i(at.mode, mode);
  gl.uniform4fv(at.tint, tint);
  if (tex) gl.bindTexture(gl.TEXTURE_2D, tex);
  gl.bindVertexArray(mesh.vao);
  if (mesh.indexed) gl.drawElements(mesh.kind, mesh.count, gl.UNSIGNED_SHORT, 0);
  else gl.drawArrays(mesh.kind, 0, mesh.count);
}
function drawScene(projection, view, time, rays) {
  const vp = mul(projection, view);
  const put = (m, model, ...rest) => drawMesh(m, mul(vp, model), ...rest);
  gl.depthMask(false);
  drawMesh(stars, vp, 2, [.78, .88, 1, 1]);
  put(disc, place(0, 0, 0, 0, 9, 1, 9), 3, [.25, .5, .78, .35]);
  put(quad, place(-2.15, 1.55, -2.3, .55, 1.75, 1.75), 3, [.53, .79, 1, .35]);
  gl.depthMask(true);
  const earth = remote('assets/assets/knowledge_map_relief.webp');
  if (earth) { gl.enable(gl.CULL_FACE); put(ball, place(-2.05, 1.55, -2.1, time / 9000, .55, .55, .55), 0, [1, 1, 1, 1], earth); gl.disable(gl.CULL_FACE); }
  const pet = remote(catUrl());
  if (pet) {
    put(quad, place(1.9, 1.5, -1.62, -.75, 1.06, 1.06), 1, [.25, .37, .51, 1]);
    put(quad, place(1.893, 1.5, -1.613, -.75, 1, 1), 0, [1, 1, 1, 1], pet);
  }
  put(quad, panel, 0, [1, 1, 1, 1], boardTexture);
  gl.depthMask(false);
  for (const ray of rays) {
    if (ray.show) { const s = ray.hit ? ray.hit.far : 3, k = ray.matrix.slice(); k[8] *= s; k[9] *= s; k[10] *= s; put(beam, k, 1, [.53, .79, 1, .8]); }
    if (ray.hit) put(quad, place(ray.hit.x, ray.hit.y, PZ + .01, 0, .035, .035), 4, [1, .83, .53, 1]);
  }
  gl.depthMask(true);
}
function prepare() {
  if (boardDirty) { upload(boardTexture, board); boardDirty = false; }
  gl.useProgram(program);
  gl.enable(gl.DEPTH_TEST); gl.enable(gl.BLEND);
  gl.blendFunc(gl.ONE, gl.ONE_MINUS_SRC_ALPHA);
  gl.clearColor(.043, .086, .157, 1);
  gl.clear(gl.COLOR_BUFFER_BIT | gl.DEPTH_BUFFER_BIT);
}

// ---- pointing: where a ray meets the board, and which button is there
function cast(o, d) {
  const k = (PZ - o[2]) / d[2];
  if (!(k > 0)) return null;
  const x = o[0] + d[0] * k, y = o[1] + d[1] * k;
  const u = (x / PW + .5) * W, v = (.5 - (y - PY) / PH) * H;
  if (u < 0 || u > W || v < 0 || v > H) return null;
  return { x, y, far: k, button: buttons.findIndex(b => b.act && u >= b.x && u <= b.x + b.w && v >= b.y && v <= b.y + b.h) };
}
function point(hit) {
  const now = hit ? hit.button : -1;
  if (now !== hover) { hover = now; paint(); }
}
function press(hit) {
  if (hit && hit.button >= 0) { hover = -1; buttons[hit.button].act(); }
}

// ---- without a headset
let yaw = 0, pitch = 0, drag = null, session = null, mouse = null;
const EYE = [0, 1.5, 0];
function flatCamera() {
  const aspect = canvas.clientWidth / canvas.clientHeight;
  // The whole board must fit, also on a narrow phone.
  const fov = 2 * Math.atan(Math.max(.46, .53 / aspect));
  const sy = Math.sin(yaw), cy = Math.cos(yaw), sp = Math.sin(pitch), cp = Math.cos(pitch);
  const right = [cy, 0, -sy], up = [sy * sp, cp, cy * sp], back = [sy * cp, -sp, cy * cp];
  const dot = a => -(a[0] * EYE[0] + a[1] * EYE[1] + a[2] * EYE[2]);
  const view = new Float32Array([right[0], up[0], back[0], 0, right[1], up[1], back[1], 0, right[2], up[2], back[2], 0, dot(right), dot(up), dot(back), 1]);
  return { aspect, fov, right, up, back, view };
}
function flatHit(e) {
  const { aspect, fov, right, up, back } = flatCamera(), k = Math.tan(fov / 2);
  const x = (e.clientX / canvas.clientWidth * 2 - 1) * k * aspect, y = (1 - e.clientY / canvas.clientHeight * 2) * k;
  return cast(EYE, [0, 1, 2].map(i => right[i] * x + up[i] * y - back[i]));
}
canvas.addEventListener('pointerdown', e => { drag = { x: e.clientX, y: e.clientY, yaw, pitch, moved: false }; canvas.setPointerCapture(e.pointerId); });
canvas.addEventListener('pointermove', e => {
  if (drag) {
    const dx = e.clientX - drag.x, dy = e.clientY - drag.y;
    if (Math.hypot(dx, dy) > 8) drag.moved = true;
    if (drag.moved) { yaw = drag.yaw + dx * .004; pitch = Math.max(-1.2, Math.min(1.2, drag.pitch + dy * .004)); }
  }
  if (e.pointerType === 'mouse') { mouse = e; point(flatHit(e)); canvas.classList.toggle('hot', hover >= 0); }
});
canvas.addEventListener('pointerup', e => { if (drag && !drag.moved) press(flatHit(e)); drag = null; });
canvas.addEventListener('pointercancel', () => { drag = null; });
addEventListener('keydown', e => {
  if (e.target !== document.body || e.ctrlKey || e.metaKey || e.altKey) return;
  const acts = buttons.filter(b => b.act), n = '1234'.indexOf(e.key);
  if (e.key === 'Enter' && acts.length === 1) acts[0].act();
  else if (n >= 0 && n < acts.length) acts[n].act();
});
function flatFrame(time) {
  if (session) return;
  requestAnimationFrame(flatFrame);
  const k = Math.min(devicePixelRatio, 2), w = Math.round(canvas.clientWidth * k), h = Math.round(canvas.clientHeight * k);
  if (canvas.width !== w || canvas.height !== h) { canvas.width = w; canvas.height = h; }
  gl.bindFramebuffer(gl.FRAMEBUFFER, null);
  gl.viewport(0, 0, w, h);
  prepare();
  const { fov, aspect, view } = flatCamera();
  drawScene(perspective(fov, aspect), view, time, []);
}

// ---- in a headset
let space = null;
function rayOf(frame, source) {
  const pose = frame.getPose(source.targetRaySpace, space);
  if (!pose) return null;
  const m = pose.transform.matrix;
  return { matrix: m, show: source.targetRayMode === 'tracked-pointer', hit: cast([m[12], m[13], m[14]], [-m[8], -m[9], -m[10]]) };
}
function headsetFrame(time, frame) {
  session.requestAnimationFrame(headsetFrame);
  const pose = frame.getViewerPose(space);
  if (!pose) return;
  const rays = [...session.inputSources].map(s => rayOf(frame, s)).filter(Boolean);
  // With two controllers the one that points at a button wins.
  const hits = rays.map(r => r.hit).filter(Boolean);
  point(hits.find(h => h.button >= 0) || hits[0]);
  const layer = session.renderState.baseLayer;
  gl.bindFramebuffer(gl.FRAMEBUFFER, layer.framebuffer);
  prepare();
  for (const view of pose.views) {
    const v = layer.getViewport(view);
    gl.viewport(v.x, v.y, v.width, v.height);
    drawScene(view.projectionMatrix, view.transform.inverse.matrix, time, rays);
  }
}
async function enter() {
  if (session) return;
  try {
    const s = await navigator.xr.requestSession('immersive-vr', { optionalFeatures: ['local-floor'] });
    await gl.makeXRCompatible();
    s.updateRenderState({ baseLayer: new XRWebGLLayer(s, gl) });
    try { space = await s.requestReferenceSpace('local-floor'); }
    catch {
      // Without a floor the origin is the head itself.
      space = (await s.requestReferenceSpace('local')).getOffsetReferenceSpace(new XRRigidTransform({ y: -EYE[1] }));
    }
    s.addEventListener('select', e => {
      const ray = rayOf(e.frame, e.inputSource);
      if (ray?.hit?.button >= 0) e.inputSource.gamepad?.hapticActuators?.[0]?.pulse?.(.5, 60);
      press(ray?.hit);
    });
    s.addEventListener('end', () => { session = null; hover = -1; paint(); requestAnimationFrame(flatFrame); });
    session = s;
    s.requestAnimationFrame(headsetFrame);
  } catch (error) {
    $('note').textContent = t('Не удалось войти в VR: ', 'Could not enter VR: ') + error.message;
  }
}

// ---- page
document.documentElement.lang = ru ? 'ru' : 'en';
document.title = t('VR-квиз · Квизипедия', 'VR quiz · Quizipedia');
$('back').textContent = t('← Квизипедия', '← Quizipedia');
$('enter').textContent = t('Войти в VR', 'Enter VR');
$('enter').onclick = enter;
const look = t('Потяните, чтобы осмотреться.', 'Drag to look around.');
const headset = await navigator.xr?.isSessionSupported('immersive-vr').catch(() => false);
$('enter').hidden = !headset;
$('note').textContent = headset ? look : look + ' ' + t('Чтобы играть в VR, откройте эту страницу в браузере шлема.', 'To play in VR, open this page in the headset browser.');
paint();
requestAnimationFrame(flatFrame);
await document.fonts.load('800 40px Nunito').catch(() => {});
paint();
