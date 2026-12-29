import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zaya_ai_coach/data/local_storage/session_store.dart';

void main() {
  test('keeps the newest session first', () async {
    SharedPreferences.setMockInitialValues({});
    await SessionStore.add('first', DateTime(2026, 1, 1, 9));
    await SessionStore.add('second', DateTime(2026, 1, 2, 9));
    final all = await SessionStore.all();
    expect(all.first, '2026-01-02 09:00\nsecond');
    expect(all.length, 2);
  });
}
