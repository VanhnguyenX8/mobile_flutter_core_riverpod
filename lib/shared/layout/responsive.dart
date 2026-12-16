import 'package:material_ui/material_ui.dart';

/// Window size classes theo Material 3
/// (https://m3.material.io/foundations/layout/applying-layout/window-size-classes).
enum WindowSize {
  compact,
  medium,
  expanded;

  static const mediumMinWidth = 600.0;
  static const expandedMinWidth = 840.0;

  static WindowSize fromWidth(double width) {
    if (width >= expandedMinWidth) return WindowSize.expanded;
    if (width >= mediumMinWidth) return WindowSize.medium;
    return WindowSize.compact;
  }
}

/// Dựng layout theo bề rộng **thực tế mà widget nhận được** (LayoutBuilder),
/// không theo kích thước màn hình, nên vẫn đúng khi nằm trong split view.
class ResponsiveBuilder extends StatelessWidget {
  const new({required this.builder, super.key});

  final Widget Function(BuildContext context, WindowSize size) builder;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) =>
          builder(context, WindowSize.fromWidth(constraints.maxWidth)),
    );
  }
}

/// Chọn widget theo [WindowSize]. Thiếu [medium] thì dùng [compact],
/// thiếu [expanded] thì dùng [medium] (hoặc [compact]).
class ResponsiveLayout extends StatelessWidget {
  const new({required this.compact, this.medium, this.expanded, super.key});

  final Widget compact;
  final Widget? medium;
  final Widget? expanded;

  @override
  Widget build(BuildContext context) {
    return ResponsiveBuilder(
      builder: (context, size) => switch (size) {
        WindowSize.compact => compact,
        WindowSize.medium => medium ?? compact,
        WindowSize.expanded => expanded ?? medium ?? compact,
      },
    );
  }
}

/// Giới hạn bề rộng nội dung trên màn lớn (form, bài đọc).
class MaxWidthBox extends StatelessWidget {
  const new({
    required this.child,
    this.maxWidth = WindowSize.expandedMinWidth,
    super.key,
  });

  final Widget child;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: child,
      ),
    );
  }
}
