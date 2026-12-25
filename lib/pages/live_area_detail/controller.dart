import 'dart:math';

import 'package:PiliPlus/http/live.dart';
import 'package:PiliPlus/http/loading_state.dart';
import 'package:PiliPlus/models_new/live/live_area_list/area_item.dart';
import 'package:PiliPlus/pages/common/common_list_controller.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart' show TabController;

class LiveAreaDetailController
    extends CommonListController<List<AreaItem>?, AreaItem>
    with GetSingleTickerProviderStateMixin {
  LiveAreaDetailController(this.areaId, this.parentAreaId);
  final dynamic areaId;
  final dynamic parentAreaId;

  TabController? tabController;

  // [PATCH PERF-25] 使用 RxBool 下沉首帧封面切换，避免 setState 重建所有保活 Tab 网格
  final RxBool showFirstFrame = false.obs;

  @override
  void onInit() {
    super.onInit();
    queryData();
  }

  @override
  List<AreaItem>? getDataList(List<AreaItem>? response) {
    if (response != null && response.isNotEmpty) {
      final initialIndex = max(0, response.indexWhere((e) => e.id == areaId));
      // [PATCH BUG-22] 重载时安全复用或替换旧 TabController，避免 assert 崩溃与泄漏
      if (tabController?.length != response.length) {
        tabController?.dispose();
        tabController = TabController(
          length: response.length,
          initialIndex: initialIndex,
          vsync: this,
        );
      }
    }
    return response;
  }

  @override
  Future<LoadingState<List<AreaItem>?>> customGetData() =>
      LiveHttp.liveRoomAreaList(parentid: parentAreaId);

  @override
  void onClose() {
    tabController?.dispose();
    tabController = null;
    super.onClose();
  }
}
