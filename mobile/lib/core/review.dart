import 'package:in_app_review/in_app_review.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

const storeUrl =
    'https://play.google.com/store/apps/details?id=kr.taskcore.housing_alert';
const shareText =
    '분양레이더 - LH·SH·청약홈 분양·무순위·임대 공고를 한곳에서 보고 알림 받는 앱이에요.\n$storeUrl';

/// 몇 번, 며칠 써 본 뒤에 평가 창을 한 번만 요청한다.
bool shouldAskReview({
  required int opens,
  required Duration used,
  required bool asked,
}) => !asked && opens >= 5 && used.inDays >= 3;

/// 앱을 켤 때 한 번 부른다. 창을 실제로 띄울지는 Google Play 가 정한다.
Future<void> countOpenAndMaybeAskReview(SharedPreferences prefs) async {
  final now = DateTime.now().millisecondsSinceEpoch;
  final first = prefs.getInt('review_first_open') ?? now;
  final opens = (prefs.getInt('review_opens') ?? 0) + 1;
  await prefs.setInt('review_first_open', first);
  await prefs.setInt('review_opens', opens);
  if (!shouldAskReview(
    opens: opens,
    used: Duration(milliseconds: now - first),
    asked: prefs.getBool('review_asked') ?? false,
  )) {
    return;
  }
  try {
    final review = InAppReview.instance;
    if (!await review.isAvailable()) return;
    await prefs.setBool('review_asked', true);
    await review.requestReview();
  } catch (_) {} // Play 가 없는 기기에서는 조용히 넘어간다.
}

Future<void> openStorePage() => InAppReview.instance.openStoreListing();

Future<void> shareApp() =>
    SharePlus.instance.share(ShareParams(text: shareText));
