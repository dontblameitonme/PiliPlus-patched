import 'package:PiliPlus/common/widgets/flutter/refresh_indicator.dart';
import 'package:PiliPlus/common/widgets/loading_widget/http_error.dart';
import 'package:PiliPlus/common/widgets/loading_widget/loading_widget.dart';
import 'package:PiliPlus/common/widgets/scroll_physics.dart'
    show platformAlwaysClampingPhysics;
import 'package:PiliPlus/common/widgets/view_sliver_safe_area.dart';
import 'package:PiliPlus/grpc/bilibili/app/dynamic/v2.pb.dart' show DynamicItem;
import 'package:PiliPlus/http/loading_state.dart';
import 'package:PiliPlus/pages/common/dyn/common_dyn_page.dart';
import 'package:PiliPlus/pages/common/dyn/repost_list/controller.dart';
import 'package:PiliPlus/pages/common/dyn/repost_list/widgets/item.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart' hide ListTile;

// [PATCH BUG-22] 改为 StatefulWidget 在 initState 触发首拉，避免 build 副作用与失败后死循环加载
class DynRepostPage extends StatefulWidget {
  const DynRepostPage({
    super.key,
    required this.id,
    this.isPortrait = true,
    required this.controller,
  });

  final Object id;
  final bool isPortrait;
  final DynRepostController controller;

  @override
  State<DynRepostPage> createState() => _DynRepostPageState();
}

class _DynRepostPageState extends State<DynRepostPage> {
  DynRepostController get controller => widget.controller;

  @override
  void initState() {
    super.initState();
    if (controller.loadingState.value == .loading()) {
      controller.queryData();
    }
  }

  @override
  Widget build(BuildContext context) {
    Widget buildBody(LoadingState<List<DynamicItem>?> state) {
      return switch (state) {
        Loading() => const SliverFillRemaining(child: m3eLoading),
        Success(:final response) =>
          response != null && response.isNotEmpty
              ? SliverList.builder(
                  itemCount: response.length,
                  itemBuilder: (context, index) {
                    // [PATCH PERF-07] 提前 4 项预加载下一页（上游为 index == length - 1）
                    if (index >= response.length - 4 &&
                        !controller.loadMoreFailed &&
                        !controller.isEnd) {
                      controller.onLoadMore();
                    }

                    return DynRepostItem(item: response[index]);
                  },
                )
              : HttpError(onReload: controller.onReload),
        Error(:final errMsg) => HttpError(
          errMsg: errMsg,
          onReload: controller.onReload,
        ),
      };
    }

    final child = CustomScrollView(
      primary: true,
      key: const PageStorageKey(DynType.repost),
      physics: widget.isPortrait
          ? platformAlwaysClampingPhysics
          : const AlwaysScrollableScrollPhysics(),
      slivers: [
        ViewSliverSafeArea.bottom(
          sliver: Obx(() => buildBody(controller.loadingState.value)),
        ),
      ],
    );
    if (widget.isPortrait) return child;
    return refreshIndicator(onRefresh: controller.onRefresh, child: child);
  }
}
