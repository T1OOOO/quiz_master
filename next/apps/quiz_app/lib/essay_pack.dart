// Small lazy packs keep the Light file manifest below the installed 2 MiB cap.
String essayPackPath(String key) {
  final bucket = key.codeUnits.fold<int>(0, (n, c) => (n * 31 + c) % 24);
  return 'assets/study/essay_packs/$bucket.json';
}
