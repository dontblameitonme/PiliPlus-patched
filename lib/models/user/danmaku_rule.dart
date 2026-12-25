import 'package:PiliPlus/grpc/bilibili/community/service/dm/v1.pb.dart';
import 'package:PiliPlus/models/user/danmaku_block.dart';

class RuleFilter {
  static final _regExp = RegExp(r'^/(.*)/$');

  List<String> dmFilterString = [];
  List<RegExp> dmRegExp = [];
  Set<String> dmUid = {};

  int count = 0;

  RuleFilter(this.dmFilterString, this.dmRegExp, this.dmUid, [int? count]) {
    this.count =
        count ?? dmFilterString.length + dmRegExp.length + dmUid.length;
  }

  // [PATCH BUG-22] 跳过非法正则表达式，避免单条坏规则导致启动读取 Hive 失败或页面 dispose 崩溃
  static List<RegExp> compileRegExpList(Iterable<String> patterns) {
    final result = <RegExp>[];
    for (final raw in patterns) {
      try {
        final pattern = _regExp.matchAsPrefix(raw)?.group(1) ?? raw;
        result.add(RegExp(pattern, caseSensitive: false));
      } on FormatException {
        // Skip invalid user/server regex rule.
      }
    }
    return result;
  }

  RuleFilter.fromRuleTypeEntries(List<List<SimpleRule>> rules) {
    dmFilterString = rules[0].map((e) => e.filter).toList();

    dmRegExp = compileRegExpList(rules[1].map((e) => e.filter));

    dmUid = rules[2].map((e) => e.filter).toSet();

    count = dmFilterString.length + dmRegExp.length + dmUid.length;
  }

  RuleFilter.empty();

  bool remove(DanmakuElem elem) {
    return dmUid.contains(elem.midHash) ||
        dmFilterString.any((i) => elem.content.contains(i)) ||
        dmRegExp.any((i) => i.hasMatch(elem.content));
  }
}
