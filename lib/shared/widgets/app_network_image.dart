import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_flutter_core/shared/design_system/theme_context.dart';

/// Ảnh từ mạng, có cache trên đĩa (cached_network_image), placeholder và
/// icon khi lỗi. [url] `null` hoặc rỗng thì hiện icon.
class AppNetworkImage extends StatelessWidget {
  const new({
    required this.url,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.borderRadius,
    super.key,
  });

  final String? url;
  final double? width;
  final double? height;
  final BoxFit fit;
  final BorderRadius? borderRadius;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    final fallback = ColoredBox(
      color: scheme.surfaceContainerHighest,
      child: Center(
        child: Icon(Icons.image_outlined, color: scheme.onSurfaceVariant),
      ),
    );

    final source = url;
    final image = (source == null || source.isEmpty)
        ? fallback
        : CachedNetworkImage(
            imageUrl: source,
            fit: fit,
            // Giải mã ảnh theo kích thước hiển thị để tiết kiệm RAM.
            memCacheWidth: _cacheSize(context, width),
            placeholder: (context, _) =>
                ColoredBox(color: scheme.surfaceContainerHighest),
            errorWidget: (context, _, _) => fallback,
          );

    return SizedBox(
      width: width,
      height: height,
      child: ClipRRect(
        borderRadius: borderRadius ?? BorderRadius.zero,
        child: image,
      ),
    );
  }

  static int? _cacheSize(BuildContext context, double? logical) {
    if (logical == null || !logical.isFinite) return null;
    return (logical * MediaQuery.devicePixelRatioOf(context)).round();
  }
}
