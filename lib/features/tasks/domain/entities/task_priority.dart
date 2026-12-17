/// Ordered from least to most important, so `index` can be used for sorting.
enum TaskPriority {
  low,
  medium,
  high;

  static TaskPriority fromName(String? name) => TaskPriority.values.firstWhere(
        (p) => p.name == name,
        orElse: () => TaskPriority.medium,
      );
}
