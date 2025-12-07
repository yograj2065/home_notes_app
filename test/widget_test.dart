import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:new_app/main.dart';

void main() {
  testWidgets('App loads without crashing', (WidgetTester tester) async {
    // Ensure proper bindings
    WidgetsFlutterBinding.ensureInitialized();

    await tester.pumpWidget(const HomeManagerPro());

    // Wait a few frames for async widgets like Timer
    await tester.pumpAndSettle();

    // Check if the title is found
    expect(find.text("Home Manager Pro"), findsOneWidget);
  });
}
