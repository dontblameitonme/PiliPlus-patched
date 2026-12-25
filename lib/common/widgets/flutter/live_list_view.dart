// Copyright 2014 The Flutter Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

// ignore_for_file: prefer_initializing_formals

import 'package:flutter/rendering.dart' show RenderSliverList;
import 'package:flutter/widgets.dart';

class LiveListView extends ListView {
  LiveListView.separated({
    super.key,
    super.scrollDirection,
    super.controller,
    super.primary,
    super.physics,
    super.padding,
    required super.itemBuilder,
    super.findItemIndexCallback,
    required super.separatorBuilder,
    required super.itemCount,
    super.addAutomaticKeepAlives,
    super.addRepaintBoundaries,
    super.addSemanticIndexes,
    super.scrollCacheExtent,
    super.dragStartBehavior,
    super.keyboardDismissBehavior,
    super.restorationId,
    super.clipBehavior,
    super.hitTestBehavior,
    this.initialIndex = 0,
  }) : super.separated();

  final int initialIndex;

  @override
  Widget buildChildLayout(BuildContext context) {
    return LiveSliverList(
      delegate: childrenDelegate,
      initialIndex: initialIndex,
    );
  }
}

class LiveSliverList extends SliverList {
  const LiveSliverList({
    super.key,
    required super.delegate,
    this.initialIndex = 0,
  });

  final int initialIndex;

  @override
  RenderLiveSliverList createRenderObject(BuildContext context) {
    final element = context as SliverMultiBoxAdaptorElement;
    return RenderLiveSliverList(
      childManager: element,
      initialIndex: initialIndex,
    );
  }

  @override
  // [PATCH BUG-06] 补齐 updateRenderObject，initialIndex 变化时同步到 RenderObject（上游缺失导致公屏空白）
  void updateRenderObject(
    BuildContext context,
    RenderLiveSliverList renderObject,
  ) {
    renderObject.initialIndex = initialIndex;
  }
}

class RenderLiveSliverList extends RenderSliverList {
  RenderLiveSliverList({
    required super.childManager,
    int initialIndex = 0,
  }) : _initialIndex = initialIndex;

  // [PATCH BUG-06] initialIndex 改为可变并在变化时重新布局
  int _initialIndex;
  @override
  int get initialIndex => _initialIndex;
  set initialIndex(int value) {
    if (_initialIndex == value) return;
    _initialIndex = value;
    markNeedsLayout();
  }
}
