import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_gravity_ball/data/high_score_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('loads and monotonically persists the best score', () async {
    SharedPreferences.setMockInitialValues({
      'gravity_ball_high_score': 30,
    });
    final store = HighScoreStore();

    expect(await store.load(), 30);
    await Future.wait([
      store.saveIfHigher(40),
      store.saveIfHigher(50),
      store.saveIfHigher(45),
    ]);

    expect(await store.load(), 50);
  });

  test('rejects negative scores rather than persisting invalid records', () {
    final store = HighScoreStore();
    expect(() => store.saveIfHigher(-1), throwsArgumentError);
  });
}
