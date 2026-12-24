import 'package:flutter_test/flutter_test.dart';
import 'package:housing_alert/core/review.dart';

void main() {
  test('평가 창은 5번 이상, 3일 이상 쓴 사람에게 한 번만', () {
    bool ask(int opens, int days, bool asked) =>
        shouldAskReview(opens: opens, used: Duration(days: days), asked: asked);
    expect(ask(5, 3, false), true);
    expect(ask(4, 10, false), false);
    expect(ask(20, 2, false), false);
    expect(ask(20, 10, true), false);
  });
}
