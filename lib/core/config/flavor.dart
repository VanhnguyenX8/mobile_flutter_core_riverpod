/// Môi trường build của app. Tên enum trùng với tên Android productFlavor /
/// iOS scheme (`--flavor <name>`), nhờ đó có thể đối chiếu với `appFlavor`.
enum Flavor {
  dev,
  staging,
  prod;

  bool get isProduction => this == Flavor.prod;
}
