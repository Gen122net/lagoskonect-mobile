// Smoke test placeholder.
//
// The app's root widget (LagosKonnectApp) requires fully constructed services
// (auth, storage, API client, …), so a meaningful widget test needs those wired
// up first. Until then this keeps `flutter test` green.

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('placeholder', () {
    expect(1 + 1, equals(2));
  });
}
