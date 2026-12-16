import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_flutter_core/core/error/failure.dart';
import 'package:mobile_flutter_core/core/pagination/pagination.dart';
import 'package:mobile_flutter_core/l10n/l10n.dart';
import 'package:mobile_flutter_core/shared/design_system/theme_context.dart';
import 'package:mobile_flutter_core/shared/extensions/failure_message.dart';
import 'package:mobile_flutter_core/shared/widgets/app_button.dart';
import 'package:mobile_flutter_core/shared/widgets/app_snackbar.dart';
import 'package:mobile_flutter_core/shared/widgets/state_views.dart';

/// Danh sách phân trang có sẵn:
/// - LoadingView / ErrorView (retry) / EmptyView cho trang đầu.
/// - Pull-to-refresh (RefreshIndicator).
/// - Infinite scroll: gọi [onLoadMore] khi cuộn gần cuối ([loadMoreExtent]).
/// - Footer: spinner khi đang tải thêm, nút thử lại khi tải thêm lỗi.
class PaginatedListView<T, K> extends StatefulWidget {
  const new({
    required this.state,
    required this.itemBuilder,
    required this.onRefresh,
    required this.onLoadMore,
    this.separatorBuilder,
    this.empty,
    this.padding,
    this.loadMoreExtent = 300,
    super.key,
  });

  final AsyncValue<PaginationState<T, K>> state;
  final Widget Function(BuildContext context, T item, int index) itemBuilder;
  final Future<void> Function() onRefresh;
  final VoidCallback onLoadMore;
  final IndexedWidgetBuilder? separatorBuilder;
  final Widget? empty;
  final EdgeInsetsGeometry? padding;

  /// Khoảng cách (px) tới cuối danh sách thì bắt đầu tải trang sau.
  final double loadMoreExtent;

  @override
  State<PaginatedListView<T, K>> createState() =>
      _PaginatedListViewState<T, K>();
}

class _PaginatedListViewState<T, K> extends State<PaginatedListView<T, K>> {
  @override
  void didUpdateWidget(covariant PaginatedListView<T, K> oldWidget) {
    super.didUpdateWidget(oldWidget);
    final error = widget.state.value?.refreshError;
    if (error != null && error != oldWidget.state.value?.refreshError) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        AppSnackbar.show(
          context,
          message: error.localizedMessage(context.l10n),
          type: AppSnackbarType.error,
        );
      });
    }
  }

  bool _onScroll(ScrollNotification notification) {
    final metrics = notification.metrics;
    if (metrics.axis == Axis.vertical &&
        metrics.extentAfter < widget.loadMoreExtent) {
      widget.onLoadMore();
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return switch (widget.state) {
      AsyncValue(:final value?) => _buildList(context, value),
      AsyncValue(:final error?) => ErrorView(
        message: error is Failure
            ? error.localizedMessage(l10n)
            : l10n.errorGeneric,
        onRetry: widget.onRefresh,
      ),
      _ => const LoadingView(),
    };
  }

  Widget _buildList(BuildContext context, PaginationState<T, K> data) {
    if (data.isEmpty) {
      return RefreshIndicator(
        onRefresh: widget.onRefresh,
        child: LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: SizedBox(
              height: constraints.maxHeight,
              child: widget.empty ?? const EmptyView(),
            ),
          ),
        ),
      );
    }

    final showFooter = data.hasMore || data.loadMoreError != null;
    final count = data.items.length + (showFooter ? 1 : 0);

    return RefreshIndicator(
      onRefresh: widget.onRefresh,
      child: NotificationListener<ScrollNotification>(
        onNotification: _onScroll,
        child: ListView.separated(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: widget.padding,
          itemCount: count,
          separatorBuilder: (context, index) =>
              widget.separatorBuilder?.call(context, index) ??
              const SizedBox.shrink(),
          itemBuilder: (context, index) {
            if (index >= data.items.length) {
              return _Footer(
                error: data.loadMoreError,
                onRetry: widget.onLoadMore,
              );
            }
            return widget.itemBuilder(context, data.items[index], index);
          },
        ),
      ),
    );
  }
}

class _Footer extends StatelessWidget {
  const new({required this.error, required this.onRetry});

  final Failure? error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final spacing = context.spacing;
    final l10n = context.l10n;
    return Padding(
      padding: EdgeInsets.all(spacing.lg),
      child: Center(
        child: error == null
            ? const CircularProgressIndicator()
            : Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    error!.localizedMessage(l10n),
                    style: context.typography.caption,
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: spacing.sm),
                  AppButton(
                    label: l10n.commonRetry,
                    variant: AppButtonVariant.text,
                    onPressed: onRetry,
                  ),
                ],
              ),
      ),
    );
  }
}
