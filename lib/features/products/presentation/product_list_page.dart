import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_flutter_core/features/products/domain/entities/product.dart';
import 'package:mobile_flutter_core/features/products/presentation/product_providers.dart';
import 'package:mobile_flutter_core/features/products/presentation/widgets/product_tile.dart';
import 'package:mobile_flutter_core/l10n/l10n.dart';
import 'package:mobile_flutter_core/shared/design_system/theme_context.dart';
import 'package:mobile_flutter_core/shared/layout/responsive.dart';
import 'package:mobile_flutter_core/shared/widgets/paginated_list_view.dart';
import 'package:mobile_flutter_core/shared/widgets/state_views.dart';

/// Danh sách products: phân trang, pull-to-refresh, infinite scroll, dùng
/// được offline (đọc từ DB).
class ProductListPage extends ConsumerStatefulWidget {
  const new({
    required this.onOpen,
    required this.onCreate,
    required this.onSettings,
    super.key,
  });

  final ValueChanged<Product> onOpen;
  final VoidCallback onCreate;
  final VoidCallback onSettings;

  @override
  ConsumerState<ProductListPage> createState() => _ProductListPageState();
}

class _ProductListPageState extends ConsumerState<ProductListPage> {
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    // Quay lại app sau một lúc: làm mới nếu dữ liệu đã cũ.
    _lifecycle = AppLifecycleListener(
      onResume: () =>
          unawaited(ref.read(productListProvider.notifier).refreshIfStale()),
    );
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final spacing = context.spacing;
    final notifier = ref.read(productListProvider.notifier);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.productsTitle),
        actions: [
          IconButton(
            tooltip: l10n.settingsTitle,
            icon: const Icon(Icons.settings_outlined),
            onPressed: widget.onSettings,
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: widget.onCreate,
        icon: const Icon(Icons.add),
        label: Text(l10n.productsAdd),
      ),
      body: MaxWidthBox(
        child: PaginatedListView<Product, int>(
          state: ref.watch(productListProvider),
          onRefresh: notifier.pullToRefresh,
          onLoadMore: () => unawaited(notifier.loadMore()),
          // Chừa chỗ cho FAB ở cuối danh sách.
          padding: EdgeInsets.only(bottom: spacing.xxxl + spacing.xxl),
          separatorBuilder: (_, _) => const Divider(height: 1),
          empty: EmptyView(
            title: l10n.productsEmptyTitle,
            message: l10n.productsEmptyMessage,
            icon: Icons.inventory_2_outlined,
          ),
          itemBuilder: (context, product, _) => ProductTile(
            product: product,
            onTap: () => widget.onOpen(product),
          ),
        ),
      ),
    );
  }
}
