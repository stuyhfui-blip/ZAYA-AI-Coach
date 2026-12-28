import 'package:flutter_test/flutter_test.dart';
import 'package:zaya_ai_coach/core/errors/app_failure.dart';
import 'package:zaya_ai_coach/core/result/result.dart';

String describe(Result<int> result) => result.when(
      success: (value) => 'ok $value',
      failure: (failure) => failure.message,
    );

void main() {
  test('Result.when selects the matching branch', () {
    expect(describe(const Success(3)), 'ok 3');
    expect(describe(const Failure(UnexpectedFailure('boom'))), 'boom');
  });
}
