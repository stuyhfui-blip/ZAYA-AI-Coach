const Map<String, String> _corrections = {
  'shallow_depth': 'انزل أكتر',
  'body_line': 'خلي جسمك مستقيم',
  'trunk_lean': 'ارفع صدرك',
  'fast_descent': 'انزل ببطء',
  'short_curl': 'ارفع أكتر',
  'low_raise': 'ارفع دراعك أعلى',
  'fast_lift': 'ارفع ببطء',
  'trunk_swing': 'متمرجحش ضهرك',
  'elbow_drift': 'ثبت كوعك جنبك',
};

const String lostPhrase = 'مش شايفك كويس، العدة ما اتحسبتش';

/// One short sentence per repetition: the count, then the top correction.
String repPhrase(
    {required bool complete, required int count, String? issueId}) {
  final correction = _corrections[issueId];
  if (!complete) return correction ?? 'العدة ناقصة';
  return correction == null ? '$count' : '$count. $correction';
}
