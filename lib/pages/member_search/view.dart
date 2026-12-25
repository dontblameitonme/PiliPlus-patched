import 'package:PiliPlus/common/widgets/defer_until_route_settled.dart';
import 'package:PiliPlus/common/widgets/scaffold/simple_scaffold.dart';
import 'package:PiliPlus/common/widgets/scroll_physics.dart' show tabBarView;
import 'package:PiliPlus/common/widgets/view_safe_area.dart';
import 'package:PiliPlus/pages/member_search/child/view.dart';
import 'package:PiliPlus/pages/member_search/controller.dart';
import 'package:PiliPlus/utils/utils.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

class MemberSearchPage extends StatefulWidget {
  const MemberSearchPage({super.key});

  @override
  State<MemberSearchPage> createState() => _MemberSearchPageState();
}

class _MemberSearchPageState extends State<MemberSearchPage> {
  // [PATCH BUG-22/PERF-25] 保存随机 tag 并在 dispose 显式 delete；推页动画结束后再聚焦；用 Offstage/条件构建替代 Opacity(0)
  final String _tag = Utils.generateRandomString(8);
  late final _controller = Get.put(MemberSearchController(), tag: _tag);
  final PushTransitionGate _pushGate = PushTransitionGate();

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_pushGate.isSettled) {
      _pushGate.attachRoute(context);
      _pushGate.waitSettled().then((_) {
        if (mounted) _controller.focusNode.requestFocus();
      });
    }
  }

  @override
  void dispose() {
    _pushGate.dispose();
    Get.delete<MemberSearchController>(tag: _tag);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SimpleScaffold(
      appBar: AppBar(
        actions: [
          IconButton(
            tooltip: '搜索',
            onPressed: _controller.submit,
            icon: const Icon(Icons.search, size: 22),
          ),
          const SizedBox(width: 10),
        ],
        title: TextField(
          focusNode: _controller.focusNode,
          controller: _controller.editingController,
          textInputAction: TextInputAction.search,
          textAlignVertical: TextAlignVertical.center,
          decoration: InputDecoration(
            hintText: '搜索',
            visualDensity: .standard,
            border: InputBorder.none,
            suffixIcon: IconButton(
              tooltip: '清空',
              icon: const Icon(Icons.clear, size: 22),
              onPressed: _controller.onClear,
            ),
          ),
          onSubmitted: (value) => _controller.submit(),
          onChanged: (value) {
            if (value.isEmpty) {
              _controller.hasData.value = false;
            }
          },
        ),
      ),
      body: ViewSafeArea.horizontal(
        child: Obx(
          () => !_controller.hasData.value
              ? Align(
                  alignment: const Alignment(0, -0.5),
                  child: Text(
                    '搜索「${_controller.uname}」的动态、视频',
                    textAlign: TextAlign.center,
                  ),
                )
              : Column(
                  children: [
                    TabBar(
                      controller: _controller.tabController,
                      tabs: [
                        Obx(
                          () => Tab(
                            text:
                                '视频 ${_controller.counts[0] != -1 ? _controller.counts[0] : ''}',
                          ),
                        ),
                        Obx(
                          () => Tab(
                            text:
                                '动态 ${_controller.counts[1] != -1 ? _controller.counts[1] : ''}',
                          ),
                        ),
                      ],
                      onTap: (index) {
                        if (!_controller.tabController.indexIsChanging) {
                          if (index == 0) {
                            _controller.arcCtr.animateToTop();
                          } else {
                            _controller.dynCtr.animateToTop();
                          }
                        }
                      },
                    ),
                    Expanded(
                      child: tabBarView(
                        controller: _controller.tabController,
                        children: [
                          MemberSearchChildPage(
                            controller: _controller.arcCtr,
                            searchType: .archive,
                          ),
                          MemberSearchChildPage(
                            controller: _controller.dynCtr,
                            searchType: .dynamic,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}
