# PiliPlus-patched 改动说明

本仓库基于上游 [bggRGjQaUbCoE/PiliPlus](https://github.com/bggRGjQaUbCoE/PiliPlus)，在提交 `cb1773944`（upgrade deps）之上做了下面这些修改。

已合并上游到 `26b27fcbf`（`2.2.2-pre`，在 `217fb54f5..26b27fcbf` 共 55 个提交基础上合并：Flutter `3.50.4` / Dart `>=3.14.0` / Java 21 / AGP `9.3.1` / Kotlin `2.4.20` 升级、大规模 UI 重构 `cc14046fe`（`custom_icon.dart` → `icon/custom_icons.dart`、`NetworkImgLayer.adaptive`、`ImageUtils.thumbnailUrl` 命名参数 `quality:`、`ModalBottomSheetLayout.width`、`toolbarAnimCtr` 外置、`SimpleVideo` 移除 `fill`、`PlDanmaku` 移除 `size`）、双指双击开关弹幕、token 自动刷新、仅缓存音频与缓存全部 UGC 分 P、通知栏上/下一集控制、直播弹幕/SC 纯文本复制 `#3729`、`DynamicSliverAppBar` 与 `sliver_list.patch` 重构、视频页 `verticalLayout` 与 `Dimension` 布局等）。合并时 27 个冲突文件与 CI 工作流均已解决并核对全库 `[PATCH` 标注全部保留：

- `.github/workflows/android_arm64.yml`：`java-version` 由 `"17"` 升至 `"21"`，与上游 Gradle/Kotlin 配置保持一致。
- `lib/common/widgets/image/network_img_layer.dart` & `lib/utils/image_utils.dart`：采用上游 `.adaptive`、`isCacheWidth`、`placeHolder` 与 `{int quality = 1}` 命名参数签名；保留 `[PATCH PERF-15]`（可选 `width`/`height` 按 40px 分桶拼 `@w_`/`@h_`）与 `[PATCH PERF-24]`（`fadeInDuration = Duration.zero`、纯色 `ColoredBox` 占位）。
- `lib/plugin/pl_player/view/view.dart` & `widgets/app_bar_ani.dart`：接入上游 `toolbarAnimCtr`、`DesktopHeader`、`TwoFingerDoubleTapGestureRecognizer`、`_seekLevel`、`simpleVideo`（移除 `fill`）与 `ViewSafeArea.only`；完整保留 `[PATCH 自定义画幅]`、`BUG-09`、`BUG-18`、`UI-02`（`noSideInset`）、`PERF-13` 与 `PERF-21`（保留 `AppBarAni` 的 `_hasShown` 状态）。
- `lib/pages/video/view.dart`、`controller.dart`、`lib/utils/page_utils.dart`、`lib/common/widgets/video_card/video_card_v.dart` & `lib/pages/member_home/widgets/video_card_v_member_home.dart`：兼容上游 `Dimension? dimension` 参数与 `AnimatedOpacity` 弹幕显隐动画；保留 `[PATCH PERF-24]` 非阻塞跳转、`cid ?? resolvedBvid` 的 `heroTag` 及 `cid <= 0` 占位。
- `lib/common/widgets/video_card/video_card_h.dart`、`lib/pages/fav_detail/widget/fav_video_card.dart`、`lib/pages/history/widgets/item.dart`、`lib/pages/dynamics/widgets/{live_panel_sub,live_rcmd_panel,video_panel}.dart` & `lib/pages/rcmd/view.dart`：保留 `[PATCH PERF-24]` 免 `LayoutBuilder` 精确宽高传参（动态卡二级/未知宽回退至 `AspectRatio + NetworkImgLayer.adaptive`）与 `[PATCH PERF-07]` 提前 4 项加载，合入上游 `progress` 提取与 `controller.showRefresh()`。
- `lib/pages/video/reply/widgets/reply_item_grpc.dart` & `lib/pages/video/reply_reply/view.dart`：弹窗改用 `ModalBottomSheetLayout.width` 并保留 `[PATCH BUG-14]` `outerCtx`；`needDivider` 随上游改为 `needsDivider`；主评论内联分支恢复调用 `_cachedMessage` 以保留 `[PATCH PERF-23]`，移除上游已内联的死方法 `_buildMessageWidget` / `_buildPictures`。
- `lib/common/widgets/flutter/live_list_view.dart`、`lib/pages/live_room/superchat/superchat_card.dart`、`lib/pages/common/slide/common_slide_page.dart`、`lib/pages/common/dyn/common_dyn_page.dart`、`lib/pages/dynamics_detail/view.dart`、`lib/pages/dynamics_select_topic/view.dart`、`lib/pages/download/detail/widgets/item.dart`、`lib/pages/video/introduction/local/view.dart` & `lib/pages/member/view.dart`：分别融合上游新结构（`sliver_list.patch`、`didUpdateWidget`/`_init`、`DynLayout`、`ViewSliverSafeArea.bottom`、`dismissOnChanged` 等）并保留 `BUG-06`、`BUG-21`、`PERF-02`、`PERF-07`、`PERF-17`、`PERF-22`。
- `test/perf/perf_24_test.dart`：随上游移除 `NetworkImgLayer.fadeOutDuration` 断言，保留 `fadeInDuration` 与纯色占位测试。

此前已合并上游到 `217fb54f5`（Release 2.2.1，在 `d0e03529b..217fb54f5` 共 42 个提交基础上合并：树状嵌套楼中楼评论 `#3351`、直播间控制器拆分与粉丝勋章管理/直播追踪、离线字幕/看点/音量均衡/合集更新、推荐来源选择描述 `#3517`、专栏 `ArticleType` 枚举重构、删除 `context_ext.dart` 并新增 `media_query.patch`、移除 `seekTo` 的 `isSeek` 参数等）。合并时 4 处冲突均已解决并核对全库 127 个文件 `[PATCH` 标注全部保留：

- `lib/pages/article/controller.dart`：采用上游 `ArticleType` 枚举与 `args`，保留 `[PATCH BUG-10]` 的 `_aliasTag` 记录与 `onClose` 清理（`type.name + id`）。
- `lib/pages/live_room/controller.dart` & `controller_mixin/dm.dart`：采用上游 11 个 mixin 拆分结构，并将 `[PATCH PERF-14]` 的 200ms 尾缘 `_scrollTimer` 滚底调度及 `onClose` 取消逻辑迁移至 `controller_mixin/dm.dart`。
- `lib/pages/video/reply/widgets/reply_item_grpc.dart`：基于上游 2.2.1 树状布局重构重新植入 `[PATCH BUG-12]`（`_translating` 防重）、`[PATCH BUG-14]`（`outerCtx` 透传）、`[PATCH PERF-06]`（正则缓存 + `_videoTag` 零异常检查）与 `[PATCH PERF-23]`（`_messageCache` 缓存）。
- `lib/pages/video/reply_reply/view.dart`：保留上游 `showReplyTree` 树状分支，并保留 `[PATCH PERF-22]` 预构建缓存区与 `[PATCH BUG-14]` `heroTag` / `getTag` 透传（同步覆盖树节点与嵌套对话弹窗）。

此前已合并上游到 `d0e03529b`（`265f879fa..d0e03529b` 共 33 个提交：桌面端推荐来源选择、直播 PiP 刷新/弹幕快捷键、桌面端推荐页刷新 FAB、PGC 视频详情页新增缓存按钮、视频简介展示 aid、Linux MPRIS 支持、窗口最小尺寸修复、音频超 100% 防削波、依赖升级等）。合并时两处冲突均已平滑解决：

- `lib/pages/video/introduction/pgc/controller.dart`：上游 PR #3454 修复了 `seasons` 空指针异常（采用 `?? 0` 兜底），合并时采用上游修复方案。
- `lib/pages/video/reply/widgets/reply_item_grpc.dart`：上游新增了评论时间有效性判定（`DurationUtils.parseDuration <= timeLength`），合并时保留了本仓库的零异常开销 `Get.isRegistered` 结构，兼顾功能完整与渲染性能。
- 撤销了先前试验性质的 `9ea786c6b` (UI-03)，收藏夹卡片完全恢复上游原始样式。

其余涉及本仓库补丁的文件（`lib/pages/episode_panel/view.dart`、`lib/pages/video/introduction/ugc/widgets/page.dart`、`lib/pages/video/view.dart`、`lib/plugin/pl_player/controller.dart`、`lib/plugin/pl_player/view/view.dart`）上游改动与现有 `[PATCH]` 补丁不在同一处代码，`git merge` 自动合并、未见冲突；已逐文件核对 `[PATCH` 标注数量与改动前一致。

代码里每处改动都加了 `[PATCH <编号>]` 注释，用下面的命令就能找到全部改动：

```bash
grep -rn "\[PATCH" lib            # 全部改动
grep -rn "\[PATCH BUG-09\]" lib   # 某一项
git diff cb1773944 -- lib         # 和上游基线对比
```

## 合并上游更新的建议

1. `git remote add upstream https://github.com/bggRGjQaUbCoE/PiliPlus.git && git fetch upstream`
2. `git merge upstream/main`（或者 rebase）。遇到冲突时，先 grep 冲突文件里的 `[PATCH`，确认每一处补丁都还在。
3. 冲突比较多的文件：`lib/plugin/pl_player/view/view.dart`、`lib/plugin/pl_player/controller.dart`、`lib/plugin/pl_player/view/widgets.dart`、`lib/pages/video/reply/widgets/reply_item_grpc.dart`、`lib/pages/video/view.dart`、`lib/pages/subscription_detail/view.dart`。
4. 如果上游已经修掉同一个问题，删掉对应的 PATCH，以上游为准。
5. 合并后先跑 `flutter analyze`，再手动测一下：画面比例菜单、评论区加载更多、直播间公屏、侧滑返回。

## 一、自定义画幅（定框消黑边）

| 文件 | 说明 |
| --- | --- |
| `lib/plugin/pl_player/models/video_fit_type.dart` | `ratio_16x9` 标记为 `isCustomFramed`，作为“自定义画框”入口 |
| `lib/utils/storage_key.dart` / `storage_pref.dart` | 新增 `customAspectRatioValue / customAspectRatioLabel / framedPinchScale` 三个存储键，读取时校验 |
| `lib/plugin/pl_player/controller.dart` | 画框比例、标签、捏合缩放倍数（0.5~3.0，1.0=铺满画框，停止变化 400ms 后全局保存）的状态；`updateCustomAspectRatio` / `resetCustomAspectRatio` / `videoFitDesc` |
| `lib/plugin/pl_player/widgets/custom_aspect_ratio_dialog.dart` | **新文件**：比例菜单项构建、设置弹窗（只设比例，缩放靠捏合） |
| `lib/plugin/pl_player/view/view.dart` | 画框渲染（视频 `BoxFit.cover` 铺满画框、画框外纯黑）、双指捏合缩放（始终居中）、双击/还原按钮恢复铺满 |
| `lib/common/widgets/gesture/mouse_interactive_viewer.dart` | 新增 `onExternalScale` / `externalScale` 外部缩放钩子 |
| `lib/pages/live_room/widgets/bottom_control.dart` | 直播间比例菜单接入同一套逻辑 |

## 二、Bug 修复（BUG-xx 对应审计报告编号）

| 编号 | 文件 | 说明 |
| --- | --- | --- |
| BUG-01 | `pages/video/introduction/pgc/controller.dart`, `pages/save_panel/view.dart` | 番剧 episodes/sections 可能为空；`findEpisode` 改为可空 |
| BUG-02 | `pages/episode_panel/view.dart` | 合集 `seasonId!` 空断言 |
| BUG-03 | — | 核对后不是 bug，**没改** |
| BUG-04 | `pages/danmaku/controller.dart` | 合并弹幕改为 5 秒窗口去重 |
| BUG-05 | `pages/common/slide/common_slide_page.dart` | 侧滑 onCancel 和退页阈值 |
| BUG-06 | `common/widgets/flutter/live_list_view.dart` | 补齐 `updateRenderObject` |
| BUG-07 | `pages/video/view.dart` | 旧的 TabController 改到帧结束后再 dispose |
| BUG-08 | `tcp/live.dart` | 包头长度校验 16 字节，递归改为有边界的循环 |
| BUG-09 | `plugin/pl_player/controller.dart`, `view/view.dart` | `isAnim` 改为 getter，监听器遍历快照，Timer 清理，音量监听归属 |
| BUG-10 | `pages/whisper_detail/controller.dart`, `pages/dynamics_detail/controller.dart`, `pages/article/controller.dart` | 私信发送卡死、`late int oid`、别名 Tag 泄漏 |
| BUG-11 | `utils/push_guard.dart`（新）, `video_card_v/h.dart` | 视频卡片连点防重入 |
| BUG-12 | `zan_grpc.dart`, `reply_item_grpc.dart` | 点赞、翻译防重失效 |
| BUG-13 | `pages/common/reply/reply_controller.dart` | 置顶后同步 hasUpTop，加越界保护 |
| BUG-14 | `reply_item_grpc.dart`, `reply_reply/view.dart`, `video/reply/controller.dart` | 楼中楼 heroTag 透传，菜单关闭后用外部 context 弹窗 |
| BUG-15 | `pages/video/introduction/ugc/widgets/page.dart` | 监听器重复注册 |
| BUG-16 | `common/widgets/route_aware_mixin.dart`, `utils/utils.dart` | 订阅真实的 ModalRoute；`makeHeroTag` 改用自增序号（格式 `<v>_<n>`） |
| BUG-17 | `image_viewer/viewer.dart`, `pl_player/view/widgets.dart` | `_downPos` 空安全，进度条预览雪碧图行列计算，ui.Image 释放 |
| BUG-18 | `animated_height.dart`, `pl_player/view/view.dart`, `search/member/whisper_detail` 页面 | reverseDuration 生效，mounted 检查，dispose 时显式 Get.delete |
| BUG-19 | `services/audio_handler.dart` | `_lastPos` 去重失效 |
| BUG-20 | `text_more/paragraph_more.dart` | 列表复用后短文本误触“查看更多” |
| BUG-21 | `text_ellipsis/paragraph_ellipsis.dart`, `superchat_card.dart` | `.last` 越界；延迟移除 Timer |
| BUG-22 | `popular_precious/view.dart`, `popular_series/view.dart`, `my_reply/view.dart`, `reply_item_grpc.dart`, `reply_threaded_indent_box.dart`, `fav_create/view.dart`, `color_select.dart`, `danmaku_rule*.dart`, `danmaku_block/*`, `setting/models/model.dart`, `webdav.dart`, `play_settings.dart`, `member_profile/view.dart`, `login/controller.dart`, `video_card_h_member_video.dart`, `waterfall.dart`, `team_info_layout.dart`, `wbi_sign.dart`, `live_search/*`, `member_search/*`, `emote/controller.dart`, `live_emote/controller.dart`, `live_area*/controller.dart`, `common_list_controller.dart`, `common_data_controller.dart`, `common/multi_select/base.dart`, `common/dyn/{like_list,repost_list}/*`, `live_room/widgets/chat_panel.dart`, `msg_feed_top/sys_msg/view.dart`, `refresh.dart`, `account.dart`, `retry_interceptor.dart`, `webview/view.dart`, `geetest_webview_dialog.dart`, `sponsor_block/block_mixin.dart`, `opus_grid.dart`, `audio_normalization.dart`, `models/home/rcmd/result.dart`, `style_settings.dart`, `history_search/controller.dart`, `fan/controller.dart`, `main_reply/view.dart`, `dynamics_create_{reserve,vote}/view.dart`, `live_area_detail/child/view.dart`, `lib/scripts/scroll_position.patch` | 全量深度审查 Batch 1-3 Bug 修复：`popular_precious/series` 空响应与控制器生命周期、`my_reply` `type` 判定、`reply_item_grpc` 恢复行数上限、`reply_threaded_indent_box` 循环取色、弹幕正则安全编译与先加后删、WebDAV `.tmp` 原子覆盖、对话框 `dialogContext`/`Navigator.pop`、登录刷新重入/Cookie 解析/定时器清理、`CommonListController`/`CommonDataController` `try/finally` 与刷新重入保护、`DynLikePage`/`DynRepostPage` 移出 `build` 首拉、回收多处 `NoDeadlineTapGestureRecognizer`、WebView 注入转义与防重复 pop、`SponsorBlock` epoch/除零/节流 key 修复、`OpusGrid` 间距修正、`scroll_position.patch` 修复 `oldPixels != pixels`、显式 `Get.delete` 及空安全/颜色格式化/索引越界修复 |
| BUG-23 | `plugin/pl_player/view/view.dart`, `pages/main/controller.dart`, `pages/video/widgets/player_overlay_layout.dart`, `http/init.dart` | **修复视频/直播播放器首次 build 灰白屏（Release `RenderErrorBox`）**：移除合并 `8d0669dbc` 时在 `_videoWidget` 误留的 `width: maxWidth / height: maxHeight`（上游 `6ebb99e6a` 已改为 `(context.findRenderObject() as RenderBox).size`，首次 build 必然抛空/未布局异常）；仅在自定义画幅分支保留黑色 `ColoredBox` 遮幅。顺手修复 `MainController.setIndex` 跨 Tab 判断先覆盖 `selectedIndex.value`、`PlayerOverlayLayout` 非 repaintBoundary 改用 `LayerHandle<OpacityLayer>`、以及 `_decodeAndParseIsolate` 非 JSON 响应兜底解码 |

## 三、性能优化（PERF-xx）

| 编号 | 说明 | 状态 |
| --- | --- | --- |
| PERF-02 | MiniScaffold / 侧滑页改用 ClipRect + FractionalTranslation + RepaintBoundary | ✅ |
| PERF-03 | 视频页 didPopNext 等返回动画结束后再初始化播放器 | ✅ |
| PERF-04 | VideoHeader maxExtent 短路 | ⛔ 没改：上游作者特意注释掉了，展开/收起动画依赖它 |
| PERF-05 | 首页顶栏 RepaintBoundary，缩短动画时长 | ✅（只做了保守部分） |
| PERF-06 | 评论分词正则缓存，build 中不再 try-catch | ✅ |
| PERF-07 | 加载更多失败重试，提前 4 项预加载（62 个列表页） | ✅ |
| PERF-08 | 弹幕 AnimatedOpacity | ⛔ 没改：canvas_danmaku 的 DanmakuOption 没有 opacity |
| PERF-09 | 评论列表 gRPC 后台解析（阈值 64KB），离线弹幕 compute 解析 | ✅ 部分（没有全局默认 isolate，HTTP 压缩方式未改） |
| PERF-10 | CustomHeightWidget minHeight=0；PublishRoute 时长和曲线 | ✅ |
| PERF-11 | GalleryViewer GlobalKey / Hero tag | ⛔ 没改：GlobalKey 是 Hero 动画需要的；按 url 生成 tag 会导致重复 Hero 崩溃 |
| PERF-12 | 主评论区 SuperSliverList | ✅（动态卡片 ValueKey 没加） |
| PERF-13 | AppBarAni 隐藏时 Offstage；迷你进度条隐藏时不构建 | ✅ |
| PERF-14 | 直播公屏表情正则缓存；滚到底改为尾缘触发 | ✅ |
| PERF-15 | 内存不足时清空图片缓存；**按显示尺寸请求 CDN 缩略图**（`ImageUtils.thumbnailUrl` / `NetworkImgLayer`，尺寸按 40px 向上取整，gif 除外，设置 → 外观 →“按显示尺寸加载图片”，默认开） | ✅（推荐页圆角裁剪保留） |
| PERF-16 | 弹幕 100ms 分桶补齐 | ✅ |
| PERF-17 | 下载/离线页不再在 build 里调用 existsSync | ✅ |
| PERF-18 | Android Impeller 开关（设置 → 外观 →“启用 Impeller 渲染（实验性）”，默认关，重启生效）。Dart 端写入标记文件 `<filesDir>/enable_impeller`，`MainActivity.onCreate` 在引擎创建前带 `--enable-impeller=true` 初始化 FlutterLoader | ✅ |
| PERF-19 | 在线人数只在播放时轮询 | ✅ |
| PERF-20 | `_round` 数值化；挂件尺寸取整 | ✅ |
| PERF-21 | 新增 `DeferUntilRouteSettled`：页面进场动画结束后再构建视频页的相关推荐网格、动态/专栏/音乐等详情页的评论列表；播放器底部控制栏（`AppBarAni(lazy: true)`）首次显示时才构建 | ✅ |
| PERF-22 | 视频评论区、楼中楼、推荐流、动态流、动态详情的 `scrollCacheExtent` 设为 0.5 屏 | ✅ |
| PERF-23 | 评论正文 InlineSpan 按 (Content, Element, ColorScheme) 缓存，加载更多刷新列表时不再重新排版可见评论 | ✅ |
| PERF-24 | 全链路流畅度与防回归优化：① `Skeleton` 去 120Hz `AnimationController` 与 `ShaderMask` `saveLayer`，并精简初始骨架数；② `NetworkImgLayer` 默认关闭 `120ms` 淡入/淡出、占位去 `Image.asset` 与内层双裁剪，推荐页去除整屏圆角裁剪，首页联动顶/底栏补 `RepaintBoundary` 且底栏动画减至 `250ms`；③ 新增 `PushTransitionGate`（450ms 兜底），视频页/直播间网络请求先发、MPV 原生播放器与弹幕延后至首次转场完成创建；`toVideoPage` 支持空 `cid` 秒进后在 `VideoDetailController.ensureCid()` 并发解析，卡片点击不再阻塞等待 `ab2cWithDimension`；④ 评论区/个人空间/搜索面板/收藏详情/历史页接入 `DeferUntilRouteSettled`（450ms 兜底），热门/搜索/收藏/历史/相关推荐容器补齐 `ScrollCacheExtent.viewport(0.5)`；⑤ 新增 `MemoizedScrollItem` + `listRevision` 隔离分页 `loadingState.refresh()` 导致的可视项全量重建，补齐主评论/楼中楼/动态评论提前 4 项预加载，拓展 `_cachedMessage` 至楼中楼预览，新增动态正文 `richNode` 弱引用缓存，并将多条目 `DynamicsDataModel.fromJson` 迁入隔离配置的 `compute()`；⑥ 高频网格卡片将列宽/定高下传替代卡内 `LayoutBuilder`（保 `memCacheWidth` 精确），静态化 `ZanButtonGrpc`/`ActionPanel` `ButtonStyle`、`StatWidget` `ColorScheme.of` 及 `RenderParagraphMore` 同宽重排版缓存 | ✅ |
| PERF-25 | 全量深度审查 Batch 1-3 性能优化（不含 Batch 4）：① 启动与解码：`main.dart` 并行初始化动态取色与日志、`imageCache` 提至 150MB，`http/init.dart` 新增 `_OffloadTransformer` 将 `>=32KB` 解压+UTF-8+JSON 合并入单次 `compute()`，`http/dynamics.dart` 合并为单次字节级 Isolate 解析，`grpc_req.dart` 压缩包独立阈值，`logs.dart`/字幕 VTT/下载弹幕序列化移入后台 Isolate；② 路由/键盘/首帧：`DeferUntilRouteSettled` 释放订阅与退场跳过，`PushTransitionGate` 延后搜索/收藏创建/音频原生播放器/WebView 挂载，`my_reply` 延后反序列化，`article` HTML 解析缓存至控制器，`live_search` 懒加载非活跃 Tab，`ugc/controller` 直接读取方向、`ugc/view` 首次展开前不构建 `_infos`，`live_room`/`history`/`member`/`later`/`fav_detail`/`live_area*`/`font_setting`/`fullscreen_sc` 收窄 `Obx` 或以 `ValueNotifier`+`RepaintBoundary` 隔离重绘；③ 合成层与列表：`bottom_control` 隐藏改 `SizedBox.shrink` 并包裹弹幕图、`player_overlay_layout` 补 `pushOpacity`、`mini_scaffold` 改 `FadeTransition`、`up_panel`/`search_trending`/`live_room` 去大面积 `Opacity`、`select_mask` 改 `AnimatedSwitcher` 懒挂载、`live/view` 移除整屏圆角裁剪并补半屏预建、`main/view` 底栏补 `RepaintBoundary`、`music_video_card_h` 去常驻跑马灯、`image_grid_builder` 恢复字段级与约束短路；④ 图片与缓存：恢复 18 处高频 `NetworkImgLayer.adaptive` 与 6 处直连 `CachedNetworkImage` 缩略图尺寸（`safeThumbnailUrl` 支持 `width`/`height`，`thumbnailUrl` 改 `firstMatch` 与零分配 `.gif` 检测），`opus_content`/`article`/`html_render`/`image_grid_view` 移除 `Assets.loading` 与淡入、`http2https` 快速路径、`Expando` 缓存聊天/弹幕/私信会话/正则、`account_mgr` 仅变更写 Hive、`audio_handler` PiP 状态去重与异步封面检测、`tcp/live` 融合解码与监听器快照、`dm_stream` 120ms 批处理刷新、下载模块改异步文件 IO | ✅ |

## 四、界面调整

| 编号 | 文件 | 说明 |
| --- | --- | --- |
| UI-01 | `pages/video/introduction/ugc/view.dart` | 移除视频下方操作栏的“缓存”按钮（右上角菜单仍有“缓存视频”） |
| UI-02 | `plugin/pl_player/view/view.dart`、`plugin/pl_player/controller.dart`、`utils/storage_*.dart`、`pages/setting/models/style_settings.dart` | 新增设置“全屏时避让挖孔/屏下摄像头”（默认关）：全屏播放时控件不再按挖孔区域内缩，铺满左右边缘 |

## 五、新视频默认画面比例 + “保持上次使用的画面比例”开关（R1）

| 文件 | 说明 |
| --- | --- |
| `utils/storage_key.dart` | `VideoBoxKey` 新增 `rememberVideoFit` 存储键 |
| `utils/storage_pref.dart` | `Pref.rememberVideoFit`，默认 `false` |
| `plugin/pl_player/controller.dart` | `rememberVideoFit`（Rx）、`setRememberVideoFit()`；`setDataSource` 中按 `aid/bvid+cid+epid`（或 `FileSource.dir`）识别“新视频”（含分 P/分集切换，不含清晰度切换等同一视频重新初始化），关闭开关时新视频强制使用「默认」（`contain`）比例，不读取也不覆盖已保存的 `_prefFit`；直播不参与该判断，行为不变 |
| `plugin/pl_player/widgets/custom_aspect_ratio_dialog.dart` | 弹窗内新增“保持上次使用的画面比例”开关（切换立即生效并持久化）；“恢复默认 16:9”同时关闭该开关，提示语改为“已恢复默认设置” |

行为：开关默认关闭，每个新打开的视频（无论从哪个入口进入、含分 P/分集切换）都以「默认」比例呈现，不继承上一次播放设置的比例；同一次播放内手动切换比例仍立即生效且不受影响；开关打开后恢复为开启前的原始“全局记忆上一次比例”行为。升级后已保存的比例记录不会被删除，打开开关即可继续沿用。

## 六、构建

`.github/workflows/android_arm64.yml`：手动触发，只编译 arm64-v8a 的 APK。如果填了 tag，会同时发布到 GitHub Release。
没有配置签名 Secrets（`SIGN_KEYSTORE_BASE64` / `KEYSTORE_PASSWORD` / `KEY_ALIAS` / `KEY_PASSWORD`）时，用 runner 自动生成的 debug 签名，每次构建的签名都不一样。
