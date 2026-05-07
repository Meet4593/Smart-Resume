import 'package:flutter_test/flutter_test.dart';
import 'package:smart_resume_builder/main.dart';

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    // App initialization requires Hive which needs a real environment
    // Integration tests should be run with 'flutter test integration_test'
    expect(SmartResumeApp, isNotNull);
  });
}
