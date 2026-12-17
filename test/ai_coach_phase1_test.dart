import 'package:fitnessapp/features/ai_coach/services/ai_coach_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AI Coach Phase 1', () {
    test('Push workout prompt creates 10m Push routine receipt', () async {
      final res = await AiCoachService.ask('build 10 minute push workout');
      expect(res.mood, 'celebrating');
      expect(res.receipt, isNotNull);
      expect(res.receipt!.receiptTitle, contains('10m Push'));
    });

    test('Log 1 boiled egg prompt logs exact 1 egg quantity', () async {
      final res = await AiCoachService.ask('log 1 boiled egg');
      expect(res.mood, 'celebrating');
      expect(res.receipt, isNotNull);
      expect(res.receipt!.receiptTitle, contains('1 Boiled Egg'));
    });
  });
}
