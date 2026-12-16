import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_flutter_core/core/network/connectivity/network_status.dart';
import 'package:mobile_flutter_core/l10n/l10n.dart';
import 'package:mobile_flutter_core/shared/design_system/theme_context.dart';

/// Banner "đang offline" phía trên nội dung. Được gắn một lần trong
/// `MaterialApp.builder`, nên mọi màn hình đều có mà không cần tự thêm.
class OfflineBanner extends ConsumerWidget {
  const new({required this.child, super.key});

  final Widget child;

  static const _animation = Duration(milliseconds: 250);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final offline = ref.watch(isOfflineProvider);
    final colors = context.appColors;
    final spacing = context.spacing;

    return Column(
      children: [
        AnimatedSize(
          duration: _animation,
          curve: Curves.easeOut,
          child: offline
              ? Material(
                  color: colors.warningContainer,
                  child: SafeArea(
                    bottom: false,
                    child: Semantics(
                      liveRegion: true,
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: spacing.lg,
                          vertical: spacing.sm,
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.cloud_off_outlined,
                              color: colors.warning,
                            ),
                            SizedBox(width: spacing.md),
                            Expanded(
                              child: Text(
                                context.l10n.offlineBanner,
                                style: context.typography.caption,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                )
              : const SizedBox(width: double.infinity),
        ),
        Expanded(
          // Khi có banner, banner đã chiếm phần status bar.
          child: MediaQuery.removePadding(
            context: context,
            removeTop: offline,
            child: child,
          ),
        ),
      ],
    );
  }
}
