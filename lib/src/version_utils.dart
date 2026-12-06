/// Lenient semantic-version helpers.
///
/// Store and app versions are not always clean `x.y.z` strings: they can carry
/// a pre-release or build suffix (`2.0.7-beta`, `2.0.7+207`) or whitespace.
/// These helpers keep only the leading numeric part of each segment so a
/// suffix never throws a [FormatException].
library;

/// Parses [version] into its numeric segments.
///
/// `"2.0.7+207"` → `[2, 0, 7]`, `"2.1.0-beta.1"` → `[2, 1, 0]`,
/// `" 3.4 "` → `[3, 4]`. Returns an empty list when nothing numeric is found.
List<int> parseVersion(String? version) {
  if (version == null) return const [];
  // Drop build metadata (+...) and pre-release (-...) suffixes.
  final core = version.trim().split(RegExp(r'[+\-\s]')).first;
  if (core.isEmpty) return const [];
  final parts = <int>[];
  for (final segment in core.split('.')) {
    final match = RegExp(r'^\d+').firstMatch(segment);
    if (match == null) break;
    parts.add(int.parse(match.group(0)!));
  }
  return parts;
}

/// Compares two versions segment by segment, treating missing segments as 0.
///
/// Returns a negative number when [a] < [b], zero when equal and a positive
/// number when [a] > [b].
int compareVersions(String? a, String? b) {
  final pa = parseVersion(a);
  final pb = parseVersion(b);
  final length = pa.length > pb.length ? pa.length : pb.length;
  for (var i = 0; i < length; i++) {
    final x = i < pa.length ? pa[i] : 0;
    final y = i < pb.length ? pb[i] : 0;
    if (x != y) return x.compareTo(y);
  }
  return 0;
}

/// Whether [version] holds at least one numeric segment.
bool isValidVersion(String? version) => parseVersion(version).isNotEmpty;

/// Whether [latest] is strictly newer than [current].
///
/// An invalid [latest] is never newer, so a failed store lookup can't trigger
/// an update prompt.
bool isNewerVersion(String? latest, String? current) =>
    isValidVersion(latest) && compareVersions(latest, current) > 0;

/// Whether [latest] differs from [current] in its major or minor segment
/// (`2.0.x` → `2.1.0` or `3.0.0`), as opposed to a patch-only bump.
bool isMajorOrMinorBump(String? latest, String? current) {
  final pl = parseVersion(latest);
  final pc = parseVersion(current);
  int at(List<int> p, int i) => i < p.length ? p[i] : 0;
  if (at(pl, 0) != at(pc, 0)) return at(pl, 0) > at(pc, 0);
  return at(pl, 1) > at(pc, 1);
}
