import 'package:fitnessapp/features/admin/models/admin_models.dart';
import 'package:fitnessapp/features/membership/services/membership_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Enrollment & Profile Connection', () {
    test('maps Unit 45 package strings to accurate tiers and billing periods', () {
      expect(MembershipService.inferTierFromPackage('12 M GYM + 3M ELITE PT'), 'elite');
      expect(MembershipService.inferTierFromPackage('3m Elite'), 'elite');
      expect(MembershipService.inferTierFromPackage('1 M ELITE PT (XMAS OFFER)'), 'elite');
      expect(MembershipService.inferTierFromPackage('12 M GYM + 3M STANDARD PT'), 'pro');
      expect(MembershipService.inferTierFromPackage('3 M GYM + PT'), 'pro');
      expect(MembershipService.inferTierFromPackage('12 M GYM'), 'basic');
      expect(MembershipService.inferTierFromPackage('9m GYM'), 'basic');
      expect(MembershipService.inferTierFromPackage('6m GYM'), 'basic');
      expect(MembershipService.inferTierFromPackage('3 M GYM'), 'basic');
      expect(MembershipService.inferTierFromPackage('1 M GYM'), 'basic');

      expect(MembershipService.inferBillingPeriodFromPackage('12 M GYM'), 'yearly');
      expect(MembershipService.inferBillingPeriodFromPackage('13 M GYM EACH'), 'yearly');
      expect(MembershipService.inferBillingPeriodFromPackage('9m GYM'), 'quarterly');
      expect(MembershipService.inferBillingPeriodFromPackage('6 M GYM+3M ELITE PT'), 'quarterly');
      expect(MembershipService.inferBillingPeriodFromPackage('3 M GYM'), 'quarterly');
      expect(MembershipService.inferBillingPeriodFromPackage('1 M GYM'), 'monthly');
    });

    test('keeps current enrollment rows Active while marking Pending Assignment as Pending start', () {
      final sheetMember = AdminMemberRecord(
        id: '1',
        name: 'MANU SASIDHARAN',
        plan: '12 M GYM + 3M ELITE PT',
        expiryDate: 'Active',
        status: 'Active',
        assignedTrainer: 'PRABHUL',
        admissionDate: DateTime(2026, 12, 1),
        joiningDate: null,
      );
      expect(sheetMember.isPendingStart, isFalse);
      expect(sheetMember.computedStatus, 'Active');

      final autoSignupPending = AdminMemberRecord(
        id: '2',
        name: 'New Signup',
        plan: 'Pending Assignment',
        expiryDate: 'Pending start',
        status: 'Pending start',
        assignedTrainer: '',
        admissionDate: DateTime(2026, 12, 24),
        joiningDate: null,
      );
      expect(autoSignupPending.isPendingStart, isTrue);
      expect(autoSignupPending.computedStatus, 'Pending start');
    });
  });
}
