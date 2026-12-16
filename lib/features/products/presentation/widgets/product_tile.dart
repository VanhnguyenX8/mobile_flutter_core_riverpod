import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_flutter_core/features/products/domain/entities/product.dart';
import 'package:mobile_flutter_core/l10n/l10n.dart';
import 'package:mobile_flutter_core/shared/design_system/theme_context.dart';
import 'package:mobile_flutter_core/shared/widgets/app_network_image.dart';

/// Giá theo locale đang dùng. Backend mẫu trả giá USD.
String formatPrice(BuildContext context, double price) =>
    NumberFormat.simpleCurrency(
      locale: Localizations.localeOf(context).toLanguageTag(),
      name: 'USD',
    ).format(price);

class ProductTile extends StatelessWidget {
  const new({required this.product, required this.onTap, super.key});

  static const _thumbnailSize = 56.0;

  final Product product;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return ListTile(
      onTap: onTap,
      leading: AppNetworkImage(
        url: product.thumbnailUrl,
        width: _thumbnailSize,
        height: _thumbnailSize,
        borderRadius: BorderRadius.circular(context.radii.md),
      ),
      title: Text(product.title, maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitle: Text(
        '${product.category} · ${l10n.productStock(product.stock)}',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      trailing: Text(
        formatPrice(context, product.price),
        style: context.typography.bodyStrong,
      ),
    );
  }
}
