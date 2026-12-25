import 'package:PiliPlus/common/style.dart';
import 'package:material_ui/material_ui.dart';

Widget selectMask(
  ColorScheme colorScheme,
  bool checked, {
  BorderRadiusGeometry borderRadius = Style.mdRadius,
}) {
  // [PATCH PERF-25] 未选中时不挂载遮罩子树，避免多选关闭状态下常驻透明图层与缩放节点
  return AnimatedSwitcher(
    duration: const Duration(milliseconds: 200),
    transitionBuilder: (child, animation) => FadeTransition(
      opacity: animation,
      child: child,
    ),
    child: checked
        ? Container(
            key: const ValueKey(true),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              borderRadius: borderRadius,
              color: Colors.black.withValues(alpha: 0.6),
            ),
            child: Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: colorScheme.surface.withValues(alpha: 0.8),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.done_all_outlined,
                color: colorScheme.primary,
                semanticLabel: '取消选择',
              ),
            ),
          )
        : const SizedBox.shrink(),
  );
}
