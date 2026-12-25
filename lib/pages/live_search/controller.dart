import 'package:PiliPlus/models/common/live/live_search_type.dart';
import 'package:PiliPlus/pages/live_search/child/controller.dart';
import 'package:PiliPlus/utils/extension/scroll_controller_ext.dart';
import 'package:PiliPlus/utils/id_utils.dart';
import 'package:PiliPlus/utils/page_utils.dart';
import 'package:PiliPlus/utils/utils.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

class LiveSearchController extends GetxController
    with GetSingleTickerProviderStateMixin {
  late final TabController tabController;
  final editingController = TextEditingController();
  final focusNode = FocusNode();

  final mid = Get.parameters['mid'];
  final uname = Get.parameters['uname'];

  final RxBool hasData = false.obs;
  final RxList<int> counts = <int>[-1, -1].obs;

  // [PATCH BUG-22] 记录子控制器随机 tag 并在 onClose 显式 delete；submit 时按当前 Tab 触发加载避免双并发
  late final String _roomTag = Utils.generateRandomString(8);
  late final String _userTag = Utils.generateRandomString(8);
  late final roomCtr = Get.put(
    LiveSearchChildController(this, LiveSearchType.room),
    tag: _roomTag,
  );
  late final userCtr = Get.put(
    LiveSearchChildController(this, LiveSearchType.user),
    tag: _userTag,
  );

  bool _roomDirty = false;
  bool _userDirty = false;

  @override
  void onInit() {
    super.onInit();
    tabController = TabController(vsync: this, length: 2)
      ..addListener(_onTabChanged);
  }

  void _onTabChanged() {
    if (!hasData.value) return;
    if (tabController.index == 0 && _roomDirty) {
      _roomDirty = false;
      roomCtr
        ..scrollController.jumpToTop()
        ..onReload();
    } else if (tabController.index == 1 && _userDirty) {
      _userDirty = false;
      userCtr
        ..scrollController.jumpToTop()
        ..onReload();
    }
  }

  void onClear() {
    if (editingController.value.text.isNotEmpty) {
      editingController.clear();
      counts.value = <int>[-1, -1];
      hasData.value = false;
      focusNode.requestFocus();
    } else {
      Get.back();
    }
  }

  void submit() {
    if (editingController.text.isNotEmpty) {
      if (IdUtils.digitOnlyRegExp.hasMatch(editingController.text)) {
        PageUtils.toLiveRoom(int.parse(editingController.text));
      } else {
        hasData.value = true;
        if (tabController.index == 0) {
          _roomDirty = false;
          _userDirty = true;
          roomCtr
            ..scrollController.jumpToTop()
            ..onReload();
        } else {
          _userDirty = false;
          _roomDirty = true;
          userCtr
            ..scrollController.jumpToTop()
            ..onReload();
        }
      }
    }
  }

  @override
  void onClose() {
    Get.delete<LiveSearchChildController>(tag: _roomTag);
    Get.delete<LiveSearchChildController>(tag: _userTag);
    editingController.dispose();
    focusNode.dispose();
    tabController
      ..removeListener(_onTabChanged)
      ..dispose();
    super.onClose();
  }
}
