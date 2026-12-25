import 'package:PiliPlus/common/skeleton/msg_feed_sys_msg_.dart';
import 'package:PiliPlus/common/sliver_single_child_delegate.dart';
import 'package:PiliPlus/common/widgets/dialog/dialog.dart';
import 'package:PiliPlus/common/widgets/flutter/list_tile.dart';
import 'package:PiliPlus/common/widgets/flutter/refresh_indicator.dart';
import 'package:PiliPlus/common/widgets/gesture/tap_gesture_recognizer.dart';
import 'package:PiliPlus/common/widgets/loading_widget/http_error.dart';
import 'package:PiliPlus/common/widgets/scaffold/simple_scaffold.dart';
import 'package:PiliPlus/common/widgets/view_sliver_safe_area.dart';
import 'package:PiliPlus/http/loading_state.dart';
import 'package:PiliPlus/models_new/msg/msg_sys/data.dart';
import 'package:PiliPlus/pages/msg_feed_top/sys_msg/controller.dart';
import 'package:PiliPlus/utils/app_scheme.dart';
import 'package:PiliPlus/utils/id_utils.dart';
import 'package:PiliPlus/utils/page_utils.dart';
import 'package:PiliPlus/utils/platform_utils.dart';
import 'package:flutter_smart_dialog/flutter_smart_dialog.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart' hide ListTile;

class SysMsgPage extends StatefulWidget {
  const SysMsgPage({super.key});

  @override
  State<SysMsgPage> createState() => _SysMsgPageState();
}

class _SysMsgPageState extends State<SysMsgPage> {
  final _sysMsgController = Get.put(SysMsgController());

  static final RegExp _urlRegExp = RegExp(
    r'#\{([^}]*)\}\{([^}]*)\}|https?:\/\/[^\s/\$.?#].[^\s]*|www\.[^\s/\$.?#].[^\s]*|【(.*?)】|（(\d+)）',
  );

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SimpleScaffold(
      appBar: AppBar(title: const Text('系统通知')),
      body: refreshIndicator(
        onRefresh: _sysMsgController.onRefresh,
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            ViewSliverSafeArea.bottom(
              sliver: Obx(
                () => _buildBody(theme, _sysMsgController.loadingState.value),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBody(
    ThemeData theme,
    LoadingState<List<MsgSysItem>?> loadingState,
  ) {
    switch (loadingState) {
      case Loading():
        return const SliverSafeArea(
          top: false,
          bottom: false,
          sliver: SliverPrototypeExtentList(
            prototypeItem: MsgFeedSysMsgSkeleton(),
            delegate: SliverSingleChildDelegate(
              count: 12,
              child: MsgFeedSysMsgSkeleton(),
            ),
          ),
        );
      case Success(:final response):
        if (response != null && response.isNotEmpty) {
          final divider = Divider(
            indent: 72,
            endIndent: 20,
            height: 6,
            color: Colors.grey.withValues(alpha: 0.1),
          );
          return SliverList.separated(
            itemCount: response.length,
            itemBuilder: (context, int index) {
              // [PATCH PERF-07] 提前 4 项预加载下一页（上游为 index == length - 1）
              if (index >= response.length - 4) {
                _sysMsgController.onLoadMore();
              }
              final item = response[index];
              void onLongPress() => showConfirmDialog(
                context: context,
                title: const Text('确定删除该通知?'),
                onConfirm: () => _sysMsgController.onRemove(item.id, index),
              );
              return ListTile(
                safeArea: true,
                onLongPress: onLongPress,
                onSecondaryTap: PlatformUtils.isMobile ? null : onLongPress,
                title: Text(
                  "${item.title}",
                  style: theme.textTheme.titleMedium,
                ),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 4),
                    _SysMsgContent(
                      theme: theme,
                      content: item.content ?? '',
                    ),
                    const SizedBox(height: 5),
                    Align(
                      alignment: Alignment.centerRight,
                      child: Text(
                        "${item.timeAt}",
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodyMedium!.copyWith(
                          fontSize: 13,
                          color: theme.colorScheme.outline,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
            separatorBuilder: (context, index) => divider,
          );
        }
        return HttpError(onReload: _sysMsgController.onReload);
      case Error(:final errMsg):
        return HttpError(
          errMsg: errMsg,
          onReload: _sysMsgController.onReload,
        );
    }
  }
}

// [PATCH BUG-22] 独立 StatefulWidget 管理并销毁 NoDeadlineTapGestureRecognizer，避免滚动泄漏
class _SysMsgContent extends StatefulWidget {
  const _SysMsgContent({
    required this.theme,
    required this.content,
  });

  final ThemeData theme;
  final String content;

  @override
  State<_SysMsgContent> createState() => _SysMsgContentState();
}

class _SysMsgContentState extends State<_SysMsgContent> {
  final List<NoDeadlineTapGestureRecognizer> _recognizers = [];
  late InlineSpan _span;

  void _disposeRecognizers() {
    for (final r in _recognizers) {
      r.dispose();
    }
    _recognizers.clear();
  }

  NoDeadlineTapGestureRecognizer _track(NoDeadlineTapGestureRecognizer r) {
    _recognizers.add(r);
    return r;
  }

  @override
  void initState() {
    super.initState();
    _span = _buildSpan();
  }

  @override
  void didUpdateWidget(covariant _SysMsgContent oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.content != widget.content ||
        oldWidget.theme.colorScheme.primary !=
            widget.theme.colorScheme.primary) {
      _disposeRecognizers();
      _span = _buildSpan();
    }
  }

  @override
  void dispose() {
    _disposeRecognizers();
    super.dispose();
  }

  InlineSpan _buildSpan() {
    final theme = widget.theme;
    final List<InlineSpan> spanChildren = <InlineSpan>[];
    widget.content.splitMapJoin(
      _SysMsgPageState._urlRegExp,
      onMatch: (Match match) {
        final matchStr = match[0]!;
        if (matchStr.startsWith('#')) {
          try {
            final url = match[2]!.replaceAll('"', '');
            spanChildren.add(
              TextSpan(
                text: match[1],
                style: TextStyle(color: theme.colorScheme.primary),
                recognizer: _track(
                  NoDeadlineTapGestureRecognizer()
                    ..onTap = () {
                      try {
                        PiliScheme.routePushFromUrl(url);
                      } catch (err) {
                        SmartDialog.showToast(err.toString());
                      }
                    },
                ),
              ),
            );
          } catch (e) {
            spanChildren.add(TextSpan(text: matchStr));
          }
        } else if (matchStr.startsWith('【')) {
          try {
            final isBV = match[3]!.startsWith('BV');
            final int validAv;
            final String validBv;
            if (isBV) {
              validBv = match[3]!;
              validAv = IdUtils.bv2av(validBv);
            } else {
              validAv = int.parse(match[3]!);
              validBv = IdUtils.av2bv(validAv);
            }
            spanChildren
              ..add(const TextSpan(text: '【'))
              ..add(
                TextSpan(
                  text: match[3],
                  style: TextStyle(color: theme.colorScheme.primary),
                  recognizer: _track(
                    NoDeadlineTapGestureRecognizer()
                      ..onTap = () {
                        PiliScheme.videoPush(validAv, validBv);
                      },
                  ),
                ),
              )
              ..add(const TextSpan(text: '】'));
          } catch (e) {
            spanChildren.add(TextSpan(text: matchStr));
          }
        } else if (matchStr.startsWith('（')) {
          try {
            final dynId = match[4]!;
            spanChildren
              ..add(const TextSpan(text: '（'))
              ..add(
                TextSpan(
                  text: '查看动态',
                  style: TextStyle(color: theme.colorScheme.primary),
                  recognizer: _track(
                    NoDeadlineTapGestureRecognizer()
                      ..onTap = () {
                        PageUtils.pushDynFromId(id: dynId).catchError(
                          (err) => SmartDialog.showToast(err.toString()),
                        );
                      },
                  ),
                ),
              )
              ..add(const TextSpan(text: '）'));
          } catch (e) {
            spanChildren.add(TextSpan(text: matchStr));
          }
        } else {
          spanChildren.add(
            TextSpan(
              text: '\u{1F517}网页链接',
              style: TextStyle(color: theme.colorScheme.primary),
              recognizer: _track(
                NoDeadlineTapGestureRecognizer()
                  ..onTap = () {
                    PiliScheme.routePushFromUrl(matchStr);
                  },
              ),
            ),
          );
        }
        return '';
      },
      onNonMatch: (String nonMatchStr) {
        spanChildren.add(TextSpan(text: nonMatchStr));
        return '';
      },
    );
    return TextSpan(children: spanChildren);
  }

  @override
  Widget build(BuildContext context) {
    return Text.rich(
      _span,
      style: TextStyle(
        fontSize: 14,
        color: widget.theme.colorScheme.onSurface.withValues(alpha: 0.85),
      ),
    );
  }
}
