import 'dart:math';

import 'package:PiliPlus/common/widgets/flutter/refresh_indicator.dart';
import 'package:PiliPlus/common/widgets/loading_widget/http_error.dart';
import 'package:PiliPlus/common/widgets/scaffold/simple_scaffold.dart';
import 'package:PiliPlus/common/widgets/scroll_physics.dart'
    show ReloadScrollPhysics;
import 'package:PiliPlus/common/widgets/sliver/sliver_floating_header.dart';
import 'package:PiliPlus/common/widgets/video_card/video_card_h.dart';
import 'package:PiliPlus/common/widgets/view_safe_area.dart';
import 'package:PiliPlus/common/widgets/view_sliver_safe_area.dart';
import 'package:PiliPlus/http/loading_state.dart';
import 'package:PiliPlus/models/common/video/source_type.dart';
import 'package:PiliPlus/models/model_hot_video_item.dart';
import 'package:PiliPlus/models_new/popular/popular_series_list/list.dart';
import 'package:PiliPlus/models_new/popular/popular_series_one/config.dart';
import 'package:PiliPlus/pages/common/play_all_btn_mixin.dart';
import 'package:PiliPlus/pages/popular_series/controller.dart';
import 'package:PiliPlus/utils/device_utils.dart';
import 'package:PiliPlus/utils/grid.dart';
import 'package:PiliPlus/utils/page_utils.dart';
import 'package:PiliPlus/utils/scroll_offset_helper.dart'
    show calcItemCenteredOffset;
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

class PopularSeriesPage extends StatefulWidget {
  const PopularSeriesPage({super.key});

  @override
  State<PopularSeriesPage> createState() => _PopularSeriesPageState();
}

class _PopularSeriesPageState extends State<PopularSeriesPage>
    with GridMixin, PlayAllBtnMixin {
  final _controller = Get.put(PopularSeriesController());

  late ColorScheme colorScheme;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    colorScheme = ColorScheme.of(context);
  }

  @override
  Widget build(BuildContext context) {
    return SimpleScaffold(
      appBar: AppBar(
        title: Obx(() {
          final config = _controller.config.value;
          if (config != null) {
            return Text(config.name!);
          }
          return const Text('每周必看');
        }),
      ),
      body: refreshIndicator(
        onRefresh: _controller.onRefresh,
        child: CustomScrollView(
          physics: ReloadScrollPhysics(controller: _controller),
          slivers: [
            ViewSliverSafeArea.all(
              sliver: Obx(() => _buildBody(_controller.loadingState.value)),
            ),
          ],
        ),
      ),
      fab: ViewSafeArea.fab(
        minRight: kFloatingActionButtonMargin,
        minBottom: kFloatingActionButtonMargin,
        child: Obx(() {
          if (_controller.loadingState.value case Success(:final response?)
              when response.isNotEmpty) {
            return playAllBtn(() => toVideoPage(response.first));
          }
          return const SizedBox.shrink();
        }),
      ),
    );
  }

  void toVideoPage(
    HotVideoItemModel item, {
    int index = 0,
    bool isPlayAll = true,
  }) {
    final config = _controller.config.value;
    PageUtils.toVideoPage(
      bvid: item.bvid,
      cid: item.cid!,
      dimension: item.dimension,
      title: item.title,
      cover: item.cover,
      extraArguments: isPlayAll
          ? {
              'sourceType': SourceType.playlist,
              'favTitle': '每周必看 ${config?.label ?? ''}',
              'mediaId': config?.mediaId,
              'desc': true,
              'oid': item.aid,
              'isContinuePlaying': index != 0,
            }
          : null,
    );
  }

  Widget _buildBody(LoadingState<List<HotVideoItemModel>?> value) {
    switch (value) {
      case Loading _:
        return gridSkeleton;
      case Success<List<HotVideoItemModel>?>(:final response):
        Widget sliver;
        if (response != null && response.isNotEmpty) {
          sliver = SliverGrid.builder(
            gridDelegate: gridDelegate,
            itemCount: response.length,
            itemBuilder: (context, index) {
              final item = response[index];
              return VideoCardH(
                videoItem: item,
                onTap: () =>
                    toVideoPage(item, index: index, isPlayAll: isPlayAll.value),
              );
            },
          );
        } else {
          sliver = HttpError(onReload: _controller.onReload);
        }
        if (_controller.config.value case final config?) {
          sliver = SliverMainAxisGroup(
            slivers: [
              _buildSeriesList(config),
              sliver,
            ],
          );
        }
        return sliver;
      case Error(:final errMsg):
        return HttpError(
          errMsg: errMsg,
          onReload: _controller.onReload,
        );
    }
  }

  Widget _buildSeriesList(PopularSeriesConfig config) {
    Widget child = GestureDetector(
      behavior: .opaque,
      onTap: _showSeriesList,
      child: Text.rich(
        style: TextStyle(
          height: 1,
          fontSize: 14,
          color: colorScheme.onSurfaceVariant,
        ),
        strutStyle: const StrutStyle(height: 1, leading: 0, fontSize: 14),
        TextSpan(
          children: [
            TextSpan(text: config.label!),
            WidgetSpan(
              alignment: .middle,
              child: Icon(
                size: 18,
                Icons.keyboard_arrow_down,
                color: colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
    if (_controller.reminder case final reminder?) {
      child = Row(
        spacing: 16,
        children: [
          child,
          Text(
            reminder,
            style: TextStyle(color: colorScheme.outline),
          ),
        ],
      );
    }
    return SliverFloatingHeaderWidget(
      backgroundColor: colorScheme.surface,
      child: Padding(
        padding: const .only(left: 14, bottom: 7),
        child: child,
      ),
    );
  }

  void _showSeriesList() {
    const kItemExtent = 44.0;
    const kPadding = 12.0;
    final number = _controller.number;
    final seriesList = _controller.seriesList!;
    final size = DeviceUtils.size;
    final padding = MediaQuery.viewPaddingOf(context);
    final width = min(
      min(
        size.width - padding.horizontal - 80,
        size.height - padding.vertical - 48,
      ),
      525.0,
    );
    final currIndex = seriesList.indexWhere((e) => e.number == number);
    final initialOffset = currIndex >= 0
        ? calcItemCenteredOffset(
            index: currIndex,
            itemCount: seriesList.length,
            extent: kItemExtent,
            viewportDimension: width,
            padding: kPadding,
          )
        : 0.0;
    showDialog(
      context: context,
      builder: (context) => Dialog(
        clipBehavior: .hardEdge,
        child: SizedBox.square(
          dimension: width,
          child: _SeriesListView(
            seriesList: seriesList,
            currIndex: currIndex,
            initialScrollOffset: initialOffset,
            onSelect: (item) {
              Get.back();
              _controller
                ..number = item.number!
                ..onReload();
            },
          ),
        ),
      ),
    );
  }
}

// [PATCH BUG-22] 将 ScrollController 生命周期绑定到弹窗自身 State，避免退场期提前 dispose 或 hasClients 竞态
class _SeriesListView extends StatefulWidget {
  const _SeriesListView({
    required this.seriesList,
    required this.currIndex,
    required this.initialScrollOffset,
    required this.onSelect,
  });

  final List<PopularSeriesListItem> seriesList;
  final int currIndex;
  final double initialScrollOffset;
  final ValueChanged<PopularSeriesListItem> onSelect;

  @override
  State<_SeriesListView> createState() => _SeriesListViewState();
}

class _SeriesListViewState extends State<_SeriesListView> {
  static const double kItemExtent = 44.0;
  static const double kPadding = 12.0;
  late final ScrollController _controller = ScrollController(
    initialScrollOffset: widget.initialScrollOffset,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      controller: _controller,
      padding: const .symmetric(vertical: kPadding),
      itemCount: widget.seriesList.length,
      itemExtent: kItemExtent,
      itemBuilder: (context, index) {
        final item = widget.seriesList[index];
        final isCurr = index == widget.currIndex;
        return ListTile(
          dense: true,
          minTileHeight: kItemExtent,
          enabled: !isCurr,
          onTap: () => widget.onSelect(item),
          title: Text(
            item.name!,
            style: const TextStyle(fontSize: 14),
          ),
          trailing: isCurr ? const Icon(Icons.check, size: 20) : null,
          contentPadding: const .symmetric(horizontal: 16),
        );
      },
    );
  }
}
