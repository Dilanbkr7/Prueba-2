import 'package:flutter_test/flutter_test.dart';
import 'package:rescate_andino/controllers/fall_controller.dart';

void main() {
  group('FallController', () {
    late FallController controller;

    setUp(() {
      controller = FallController();
    });

    tearDown(() {
      controller.dispose();
    });

    test('inicia en estado normal y modo simulado', () {
      expect(controller.status, FallStatus.normal);
      expect(controller.isSimulated, isTrue);
      expect(controller.countdown, 20);
      expect(controller.isEmergency, isFalse);
      expect(controller.isCountingDown, isFalse);
    });

    testWidgets('la simulacion activa la cuenta regresiva', (tester) async {
      controller.simulateFall();

      expect(controller.status, FallStatus.normal);

      await tester.pump(const Duration(milliseconds: 500));

      expect(controller.status, FallStatus.countdown);
      expect(controller.isCountingDown, isTrue);
      expect(controller.countdown, 20);
      expect(controller.events.first, contains('POSIBLE CAIDA'));

      // Cancelar la cuenta regresiva para finalizar la prueba.
      controller.confirmSafe();

      expect(controller.status, FallStatus.normal);
    });

    testWidgets('la emergencia se activa al terminar los 20 segundos', (
      tester,
    ) async {
      controller.triggerFall('Prueba', 28.5);

      expect(controller.status, FallStatus.countdown);
      expect(controller.countdown, 20);

      await tester.pump(const Duration(seconds: 20));

      expect(controller.status, FallStatus.emergency);
      expect(controller.isEmergency, isTrue);
      expect(controller.countdown, 0);
      expect(controller.events.first, contains('EMERGENCIA'));
    });

    testWidgets('ESTOY BIEN cancela la cuenta regresiva', (tester) async {
      controller.triggerFall('Prueba', 28.5);

      await tester.pump(const Duration(seconds: 5));

      expect(controller.isCountingDown, isTrue);

      controller.confirmSafe();

      expect(controller.status, FallStatus.normal);
      expect(controller.countdown, 20);
      expect(controller.isEmergency, isFalse);

      await tester.pump(const Duration(seconds: 20));

      expect(controller.status, FallStatus.normal);
    });

    testWidgets('el rescatista puede restablecer una emergencia', (
      tester,
    ) async {
      controller.triggerFall('Prueba', 28.5);

      await tester.pump(const Duration(seconds: 20));

      expect(controller.status, FallStatus.emergency);

      controller.resetEmergency();

      expect(controller.status, FallStatus.normal);
      expect(controller.countdown, 20);
      expect(controller.isEmergency, isFalse);
    });
  });
}
