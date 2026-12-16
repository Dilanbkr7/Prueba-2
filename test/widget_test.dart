import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:rescate_andino/controllers/fall_controller.dart';
import 'package:rescate_andino/screens/home_screen.dart';

void main() {
  testWidgets('Rescate Andino muestra los dos roles', (tester) async {
    final controller = FallController();
    addTearDown(controller.dispose);

    await tester.pumpWidget(
      MaterialApp(home: HomeScreen(controller: controller)),
    );

    expect(find.text('RESCATE'), findsOneWidget);
    expect(find.text('ANDINO'), findsOneWidget);
    expect(find.text('ANDINISTA'), findsOneWidget);
    expect(find.text('RESCATISTA'), findsOneWidget);
    expect(find.text('SELECCIONA TU ROL'), findsOneWidget);
  });
}
