import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_flutter_core/core/error/failure.dart';
import 'package:mobile_flutter_core/core/error/result.dart';
import 'package:mobile_flutter_core/features/products/domain/entities/product.dart';
import 'package:mobile_flutter_core/features/products/presentation/product_providers.dart';
import 'package:mobile_flutter_core/features/products/presentation/widgets/product_tile.dart';
import 'package:mobile_flutter_core/l10n/l10n.dart';
import 'package:mobile_flutter_core/shared/design_system/theme_context.dart';
import 'package:mobile_flutter_core/shared/extensions/failure_message.dart';
import 'package:mobile_flutter_core/shared/layout/responsive.dart';
import 'package:mobile_flutter_core/shared/widgets/app_dialog.dart';
import 'package:mobile_flutter_core/shared/widgets/app_network_image.dart';
import 'package:mobile_flutter_core/shared/widgets/app_snackbar.dart';
import 'package:mobile_flutter_core/shared/widgets/state_views.dart';

class ProductDetailPage extends ConsumerWidget {
  const new({
    required this.productId,
    required this.onEdit,
    required this.onDeleted,
    super.key,
  });

  final int productId;
  final VoidCallback onEdit;

  /// Gọi sau khi xoá thành công (thường là đóng màn hình).
  final VoidCallback onDeleted;

  Future<void> _delete(
    BuildContext context,
    WidgetRef ref,
    Product product,
  ) async {
    final l10n = context.l10n;
    final confirmed = await AppDialog.confirm(
      context,
      title: l10n.productDeleteConfirmTitle,
      message: l10n.productDeleteConfirmMessage(product.title),
      confirmLabel: l10n.commonDelete,
      destructive: true,
    );
    if (confirmed != true || !context.mounted) return;

    final result = await ref
        .read(productMutationProvider.notifier)
        .delete(product.id);
    if (!context.mounted) return;
    switch (result) {
      case Success():
        AppSnackbar.show(
          context,
          message: l10n.productDeleted,
          type: AppSnackbarType.success,
        );
        onDeleted();
      case Err(:final failure):
        AppSnackbar.show(
          context,
          message: failure.localizedMessage(l10n),
          type: AppSnackbarType.error,
        );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final detail = ref.watch(productDetailProvider(productId));
    final busy = ref.watch(productMutationProvider).isLoading;
    final product = detail.value;

    return Scaffold(
      appBar: AppBar(
        title: Text(product?.title ?? ''),
        actions: [
          if (product != null) ...[
            IconButton(
              tooltip: l10n.commonEdit,
              icon: const Icon(Icons.edit_outlined),
              onPressed: busy ? null : onEdit,
            ),
            IconButton(
              tooltip: l10n.commonDelete,
              icon: const Icon(Icons.delete_outline),
              onPressed: busy ? null : () => _delete(context, ref, product),
            ),
          ],
        ],
      ),
      body: switch (detail) {
        AsyncValue(:final value?) => _ProductDetails(product: value),
        AsyncValue(:final error?) => ErrorView(
          message: error is Failure
              ? error.localizedMessage(l10n)
              : l10n.errorGeneric,
          onRetry: () => ref.invalidate(productDetailProvider(productId)),
        ),
        _ => const LoadingView(),
      },
    );
  }
}

class _ProductDetails extends StatelessWidget {
  const new({required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final spacing = context.spacing;
    final typography = context.typography;
    final rating = product.rating;

    return MaxWidthBox(
      child: ListView(
        padding: EdgeInsets.all(spacing.lg),
        children: [
          AspectRatio(
            aspectRatio: 4 / 3,
            child: AppNetworkImage(
              url: product.thumbnailUrl,
              fit: BoxFit.contain,
              borderRadius: BorderRadius.circular(context.radii.lg),
            ),
          ),
          SizedBox(height: spacing.lg),
          Text(product.title, style: typography.headline),
          SizedBox(height: spacing.xs),
          Text(
            formatPrice(context, product.price),
            style: typography.title.copyWith(
              color: context.colorScheme.primary,
            ),
          ),
          SizedBox(height: spacing.md),
          Wrap(
            spacing: spacing.sm,
            runSpacing: spacing.sm,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Chip(
                avatar: const Icon(Icons.category_outlined),
                label: Text(product.category),
              ),
              Chip(
                avatar: const Icon(Icons.inventory_2_outlined),
                label: Text(l10n.productStock(product.stock)),
              ),
              if (rating != null)
                Chip(
                  avatar: const Icon(Icons.star_outline),
                  label: Text(
                    '${l10n.productRating}: ${rating.toStringAsFixed(1)}',
                  ),
                ),
            ],
          ),
          if (product.description.isNotEmpty) ...[
            SizedBox(height: spacing.lg),
            Text(l10n.productDescription, style: typography.bodyStrong),
            SizedBox(height: spacing.xs),
            Text(product.description, style: typography.body),
          ],
        ],
      ),
    );
  }
}
