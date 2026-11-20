import 'package:fitnessapp/features/profile/services/wearables_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await WearablesService.initialize();
    await WearablesService.disconnectAll();
  });

  group('WearablesService Tests', () {
    test('Default states are disconnected and 0 telemetry', () {
      expect(WearablesService.isGoogleFitConnectedNotifier.value, isFalse);
      expect(WearablesService.isWearOSConnectedNotifier.value, isFalse);
      expect(WearablesService.isSamsungHealthConnectedNotifier.value, isFalse);
      expect(WearablesService.syncedStepsNotifier.value, 0);
      expect(WearablesService.hasAnyConnectedDevice, isFalse);
      expect(WearablesService.primaryConnectedDeviceName, 'Not Connected');
    });

    test('Connecting Google Fit updates connection and device name', () async {
      await WearablesService.connectGoogleFit(initialSteps: 4200, initialCal: 280);
      expect(WearablesService.isGoogleFitConnectedNotifier.value, isTrue);
      expect(WearablesService.hasAnyConnectedDevice, isTrue);
      expect(WearablesService.primaryConnectedDeviceName, 'Google Fit');
      expect(WearablesService.syncedStepsNotifier.value, 4200);
      expect(WearablesService.syncedActiveCaloriesNotifier.value, 280);
    });

    test('Calibrating telemetry updates steps and calories', () async {
      await WearablesService.calibrateTelemetry(steps: 6500, activeCalories: 450);
      expect(WearablesService.syncedStepsNotifier.value, 6500);
      expect(WearablesService.syncedActiveCaloriesNotifier.value, 450);
    });

    test('Disconnecting Google Fit resets connection flag', () async {
      await WearablesService.connectGoogleFit(initialSteps: 1000);
      expect(WearablesService.isGoogleFitConnectedNotifier.value, isTrue);
      await WearablesService.disconnectGoogleFit();
      expect(WearablesService.isGoogleFitConnectedNotifier.value, isFalse);
      expect(WearablesService.hasAnyConnectedDevice, isFalse);
    });
  });
}
