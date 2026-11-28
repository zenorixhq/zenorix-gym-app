/// Standard Unit 45 gym branches in Kochi.
class GymBranches {
  static const String vyttila = 'Unit 45 • Vyttila, Kochi';
  static const String mgRoad = 'Unit 45 • M.G. Road, Kochi';

  static const List<String> all = [
    vyttila,
    mgRoad,
  ];

  static const List<String> shortNames = [
    'Vyttila',
    'M.G. Road',
  ];

  /// Short branch name for badges, tags and filter pills (e.g. "Vyttila" or "M.G. Road")
  static String shortName(String? branch) {
    if (branch == null || branch.trim().isEmpty) return 'Vyttila';
    final lower = branch.toLowerCase();
    if (lower.contains('m.g') ||
        lower.contains('mg road') ||
        lower.contains('mgroad') ||
        lower.contains('m g road')) {
      return 'M.G. Road';
    }
    return 'Vyttila';
  }

  /// Normalizes any legacy string to one of the 2 official branch names
  static String normalize(String? branch) {
    if (branch == null || branch.trim().isEmpty) return vyttila;
    final lower = branch.toLowerCase();
    if (lower.contains('m.g') ||
        lower.contains('mg road') ||
        lower.contains('mgroad') ||
        lower.contains('m g road')) {
      return mgRoad;
    }
    return vyttila;
  }
}
