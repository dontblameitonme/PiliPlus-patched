import 'package:PiliPlus/common/style.dart';
import 'package:PiliPlus/models/common/image_type.dart';
import 'package:PiliPlus/utils/extension/num_ext.dart';
import 'package:PiliPlus/utils/image_utils.dart';
import 'package:PiliPlus/utils/storage_pref.dart';
import 'package:cached_network_image_ce/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';

class NetworkImgLayer extends StatelessWidget {
  const NetworkImgLayer({
    super.key,
    required this.src,
    required double this.width,
    required double this.height,
    this.type = .def,
    // [PATCH PERF-24] 默认关闭淡入动画，减少快速滑动时多图并发透明度合成
    this.fadeInDuration = Duration.zero,
    this.quality = 10,
    this.borderRadius = Style.mdRadius,
    this.placeHolder,
    this.fit = .cover,
    this.alignment = .center,
    this.isCacheWidth = true,
  });

  const NetworkImgLayer.adaptive({
    super.key,
    required this.src,
    this.type = .def,
    // [PATCH PERF-24] 默认关闭淡入动画，减少快速滑动时多图并发透明度合成
    this.fadeInDuration = Duration.zero,
    this.quality = 10,
    this.borderRadius = Style.mdRadius,
    this.placeHolder,
    this.fit = .cover,
    this.alignment = .center,
    this.isCacheWidth = true,
  }) : width = null,
       height = null;

  final String? src;
  final double? width;
  final double? height;
  final ImageType type;
  final Duration fadeInDuration;
  final int quality;
  final BorderRadius borderRadius;
  final ValueGetter<Widget?>? placeHolder;
  final BoxFit fit;
  final Alignment alignment;
  final bool isCacheWidth;

  static Color? reduceLuxColor = Pref.reduceLuxColor;
  static bool reduce = false;

  @override
  Widget build(BuildContext context) {
    final isEmote = type == .emote;
    final isAvatar = type == .avatar;
    if (src?.isNotEmpty == true) {
      Widget child = _buildImage(context, isEmote: isEmote, isAvatar: isAvatar);
      if (isEmote) {
        return child;
      } else if (isAvatar) {
        return ClipOval(child: child);
      } else {
        return ClipRRect(borderRadius: borderRadius, child: child);
      }
    } else {
      return placeHolder?.call() ??
          _placeholder(
            context,
            isEmote: isEmote,
            isAvatar: isAvatar,
            clip: !isEmote,
          );
    }
  }

  Widget _buildImage(
    BuildContext context, {
    required bool isEmote,
    required bool isAvatar,
  }) {
    final memCacheWidth = isCacheWidth ? width?.cacheSize(context) : null;
    final memCacheHeight = isCacheWidth ? null : height?.cacheSize(context);
    return CachedNetworkImage(
      gaplessPlayback: true,
      isCacheWidth: isCacheWidth,
      // [PATCH PERF-15] 把解码尺寸同时作为 CDN 缩略图尺寸
      imageUrl: ImageUtils.thumbnailUrl(
        src,
        quality: quality,
        width: memCacheWidth,
        height: memCacheHeight,
      ),
      width: width,
      height: height,
      fit: fit,
      alignment: alignment,
      fadeInDuration: fadeInDuration,
      filterQuality: .low,
      placeholder: (_, _) => placeHolder != null
          ? placeHolder!()
          : _placeholder(context, isEmote: isEmote, isAvatar: isAvatar),
      errorBuilder: (_, _, _) =>
          _placeholder(context, isEmote: isEmote, isAvatar: isAvatar),
      colorBlendMode: reduce ? .modulate : null,
      color: reduce ? reduceLuxColor : null,
    );
  }

  Widget _placeholder(
    BuildContext context, {
    required bool isEmote,
    required bool isAvatar,
    bool clip = false,
  }) {
    // [PATCH PERF-24] 占位改用轻量纯色块（去除了每次新建时的 Image.asset 解码，
    // 外层已有 ClipOval/ClipRRect 时不再内部重复 Clip.antiAlias 裁剪）
    final color = ColorScheme.of(context).onInverseSurface.withValues(alpha: 0.4);
    final box = SizedBox(
      width: width,
      height: height,
      child: ColoredBox(color: color),
    );
    if (!clip) {
      return box;
    }
    if (isAvatar) {
      return ClipOval(child: box);
    }
    return ClipRRect(borderRadius: borderRadius, child: box);
  }
}
