import 'package:PiliPlus/common/widgets/emote_tooltip_builder.dart';
import 'package:PiliPlus/common/widgets/gesture/tap_gesture_recognizer.dart';
import 'package:PiliPlus/common/widgets/image/network_img_layer.dart';
import 'package:PiliPlus/common/widgets/image_grid/image_grid_view.dart';
import 'package:PiliPlus/common/widgets/pendant_avatar.dart';
import 'package:PiliPlus/grpc/bilibili/app/dynamic/v2.pb.dart'
    show
        DynamicItem,
        ModuleAuthor,
        ModuleDesc,
        Description,
        ModuleOpusSummary,
        TextNode;
import 'package:PiliPlus/pages/dynamics/widgets/vote.dart';
import 'package:PiliPlus/utils/app_scheme.dart';
import 'package:PiliPlus/utils/bili_utils.dart';
import 'package:PiliPlus/utils/extension/theme_ext.dart';
import 'package:PiliPlus/utils/page_utils.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:get/get_navigation/src/extension_navigation.dart';
import 'package:material_ui/material_ui.dart';

// [PATCH BUG-22] 改为 StatefulWidget 统一回收 NoDeadlineTapGestureRecognizer，避免列表滚动泄漏
class DynRepostItem extends StatefulWidget {
  const DynRepostItem({
    super.key,
    required this.item,
  });

  final DynamicItem item;

  @override
  State<DynRepostItem> createState() => _DynRepostItemState();
}

class _DynRepostItemState extends State<DynRepostItem> {
  final List<NoDeadlineTapGestureRecognizer> _recognizers = [];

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
  void didUpdateWidget(covariant DynRepostItem oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.item, widget.item)) {
      _disposeRecognizers();
    }
  }

  @override
  void dispose() {
    _disposeRecognizers();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    _disposeRecognizers();
    final item = widget.item;
    ModuleAuthor? moduleAuthor;
    ModuleOpusSummary? moduleOpusSummary = item.extend.hasOpusSummary()
        ? item.extend.opusSummary
        : null;
    ModuleDesc? moduleDesc;

    for (final module in item.modules) {
      switch (module.moduleType) {
        case .module_author:
          moduleAuthor = module.moduleAuthor;
        case .module_opus_summary:
          moduleOpusSummary ??= module.moduleOpusSummary;
        case .module_desc:
          moduleDesc = module.moduleDesc;
        default:
      }
    }

    if (moduleAuthor == null) {
      return const SizedBox.shrink();
    }

    final colorScheme = ColorScheme.of(context);

    final author = moduleAuthor.author;

    // print(moduleOpusSummary.runtimeType);

    void pushMember() => Get.toNamed('/member?mid=${author.mid}');

    return Material(
      type: .transparency,
      child: InkWell(
        onTap: () {
          // Utils.copyJson(item.toProto3Json());
          // return;
          PageUtils.pushDynFromId(id: item.extend.dynIdStr);
        },
        child: Column(
          crossAxisAlignment: .start,
          children: [
            Padding(
              padding: const .symmetric(horizontal: 12, vertical: 10),
              child: Row(
                spacing: 12,
                crossAxisAlignment: .start,
                children: [
                  PendantAvatar(
                    author.face,
                    size: 34,
                    badgeSize: 14,
                    pendantImage: author.hasPendant()
                        ? author.pendant.image
                        : null,
                    vipStatus: author.hasVip() ? author.vip.status : null,
                    officialType: author.hasOfficial()
                        ? author.official.type
                        : null,
                    onTap: pushMember,
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: .start,
                      children: [
                        GestureDetector(
                          behavior: .translucent,
                          onTap: pushMember,
                          child: Row(
                            mainAxisSize: .min,
                            spacing: 6,
                            children: [
                              Flexible(
                                child: Text(
                                  author.name,
                                  maxLines: 1,
                                  overflow: .ellipsis,
                                  style: TextStyle(
                                    color:
                                        (author.vip.status > 0 &&
                                            author.vip.type == 2)
                                        ? colorScheme.vipColor
                                        : colorScheme.outline,
                                    fontSize: 13,
                                  ),
                                ),
                              ),
                              BiliUtils.levelPicture(
                                author.level.toInt(),
                                isSeniorMember: author.isSeniorMember == 1,
                                height: 11,
                              ),
                            ],
                          ),
                        ),
                        Text(
                          moduleAuthor.ptimeLabelText,
                          style: TextStyle(
                            fontSize: 11,
                            color: colorScheme.outline,
                          ),
                        ),
                        if (moduleOpusSummary != null) ...[
                          const SizedBox(height: 6),
                          Text.rich(
                            style: const TextStyle(height: 1.75),
                            TextSpan(
                              children: _parseSummary(
                                context,
                                colorScheme,
                                moduleOpusSummary.summary.text.nodes,
                                _track,
                              ),
                            ),
                          ),
                        ] else if (moduleDesc != null) ...[
                          const SizedBox(height: 6),
                          Text.rich(
                            style: const TextStyle(height: 1.75),
                            TextSpan(
                              children: _parseDesc(
                                colorScheme,
                                moduleDesc.desc,
                                _track,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Divider(
              indent: 60,
              endIndent: 15,
              height: 0.3,
              color: colorScheme.outline.withValues(alpha: 0.08),
            ),
          ],
        ),
      ),
    );
  }
}

List<InlineSpan> _parseSummary(
  BuildContext context,
  ColorScheme colorScheme,
  List<TextNode> nodes,
  NoDeadlineTapGestureRecognizer Function(NoDeadlineTapGestureRecognizer) track,
) {
  final children = <InlineSpan>[];
  for (final e in nodes) {
    switch (e.nodeType) {
      case .EMOTE when e.hasEmote():
        final emote = e.emote;
        final emoteSize = emote.emoteWidth;
        final size =
            (emoteSize.hasEmojiSize() ? emoteSize.emojiSize : 1) * 20.0;
        children.add(
          WidgetSpan(
            child: emoteTooltipBuilder(
              triggerMode: .tap,
              url: emote.emoteUrl,
              emote: emote.rawText.words,
              colorScheme: colorScheme,
              child: NetworkImgLayer(
                src: emote.emoteUrl,
                width: size,
                height: size,
                type: .emote,
              ),
            ),
          ),
        );

      default:
        if (e.hasLink()) {
          final link = e.link;
          switch (link.linkTypeEnum) {
            case .REPOST_PIC_DYN_URL || .REPOST_PIC_URL when link.hasLinkPics():
              final pics = link.linkPics;
              children
                ..add(const TextSpan(text: '\n'))
                ..add(
                  WidgetSpan(
                    child: ImageGridView(
                      picArr: pics.items
                          .map(
                            (e) => ImageModel(
                              url: e.src,
                              width: e.width.toInt(),
                              height: e.height.toInt(),
                            ),
                          )
                          .toList(),
                    ),
                  ),
                );

            case .VOTE when link.hasBizId():
              children
                ..add(
                  WidgetSpan(
                    alignment: .middle,
                    child: Icon(
                      size: 20,
                      Icons.bar_chart_rounded,
                      color: colorScheme.primary,
                    ),
                  ),
                )
                ..add(
                  TextSpan(
                    text: '投票：${e.rawText}',
                    style: TextStyle(color: colorScheme.primary),
                    recognizer: track(
                      NoDeadlineTapGestureRecognizer()
                        ..onTap = () => showVoteDialog(
                          context,
                          int.tryParse(link.bizId) ?? -1,
                        ),
                    ),
                  ),
                );

            default:
              switch (link.linkTypeEnum) {
                case .URL:
                  children.add(
                    WidgetSpan(
                      alignment: .middle,
                      child: Icon(
                        Icons.link,
                        size: 20,
                        color: colorScheme.primary,
                      ),
                    ),
                  );

                case .OGV_SS || .OGV_EP:
                  children.add(
                    WidgetSpan(
                      alignment: .middle,
                      child: Icon(
                        Icons.play_circle_outline_outlined,
                        size: 16,
                        color: colorScheme.primary,
                      ),
                    ),
                  );

                default:
              }
              children.add(
                TextSpan(
                  text: link.hasShowText() ? link.showText.words : e.rawText,
                  style: TextStyle(color: colorScheme.primary),
                  recognizer: track(
                    NoDeadlineTapGestureRecognizer()
                      ..onTap = () => PiliScheme.routePushFromUrl(link.link),
                  ),
                ),
              );
          }
        } else {
          children.add(TextSpan(text: e.rawText));
        }
    }
  }
  return children;
}

List<InlineSpan> _parseDesc(
  ColorScheme colorScheme,
  List<Description> desc,
  NoDeadlineTapGestureRecognizer Function(NoDeadlineTapGestureRecognizer) track,
) {
  final children = <InlineSpan>[];
  for (final e in desc) {
    switch (e.type) {
      case .desc_type_emoji:
        final size = (e.hasEmojiSize() ? e.emojiSize : 1) * 20.0;
        children.add(
          WidgetSpan(
            child: emoteTooltipBuilder(
              url: e.uri,
              emote: e.text,
              triggerMode: .tap,
              colorScheme: colorScheme,
              child: NetworkImgLayer(
                src: e.uri,
                width: size,
                height: size,
                type: .emote,
              ),
            ),
          ),
        );
      default:
        final hasUri = e.hasUri();
        children.add(
          TextSpan(
            text: e.text,
            style: hasUri ? TextStyle(color: colorScheme.primary) : null,
            recognizer: hasUri
                ? track(
                    NoDeadlineTapGestureRecognizer()
                      ..onTap = () => PiliScheme.routePushFromUrl(e.uri),
                  )
                : null,
          ),
        );
    }
  }
  return children;
}
