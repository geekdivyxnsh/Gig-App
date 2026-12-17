/// The delivery / quick-commerce platform a job comes from.
enum GigPlatform {
  blinkit,
  zepto,
  swiggy,
  zomato,
  other;

  static GigPlatform fromName(String? name) => GigPlatform.values.firstWhere(
        (p) => p.name == name,
        orElse: () => GigPlatform.other,
      );
}
