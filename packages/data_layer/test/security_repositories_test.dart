import 'package:data_layer/data_layer.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Security & Fail-Closed Repository Tests', () {
    setUp(() {
      SharedPreferences.setMockInitialValues({});
    });

    test('WalletRepository fails closed when Supabase is uninitialized', () async {
      final repo = WalletRepository();

      final topupRes = await repo.submitTopUpRequest(
        userId: 'not-a-uuid',
        amount: 100,
        coinsAwarded: 100,
        utr: 'UTR1234567890',
        userName: 'Test User',
        userEmail: 'test@example.com',
      );
      expect(topupRes, isA<Failure<bool>>());

      final withdrawRes = await repo.submitWithdrawalRequest(
        userId: 'not-a-uuid',
        coinsDeducted: 500,
        payoutAmount: 50,
        method: 'upi',
        upiId: 'test@upi',
      );
      expect(withdrawRes, isA<Failure<bool>>());

      final approveRes = await repo.approveTopUpRequest(
        requestId: 'TOPUP_1',
        userId: 'user-1',
        coinsAwarded: 100,
        utr: 'UTR1234567890',
      );
      expect(approveRes, isA<Failure<bool>>());

      final payoutRes = await repo.processWithdrawalPayout(
        requestId: 'WD_1',
        payoutRef: 'REF_1',
        adminId: 'admin-1',
      );
      expect(payoutRes, isA<Failure<bool>>());

      final rejectRes = await repo.rejectWithdrawalRequest(
        requestId: 'WD_1',
        userId: 'user-1',
        coinsDeducted: 100,
      );
      expect(rejectRes, isA<Failure<bool>>());

      final adjustRes = await repo.adjustUserCoins(
        userId: 'user-1',
        coinsDelta: 50,
        reason: 'Audit test',
        adminEmail: 'admin@rankearn.in',
      );
      expect(adjustRes, isA<Failure<int>>());
    });

    test('ContestsRepository fails closed on joinTournamentSafe and submitAttempt', () async {
      final repo = ContestsRepository();

      final joinRes = await repo.joinTournamentSafe(
        testId: 'test_1',
        userId: 'user_1',
        entryFee: 50,
      );
      expect(joinRes, isA<Failure<bool>>());

      final submitRes = await repo.submitAttempt(
        testId: 'test_1',
        userId: 'usr_non_uuid',
        answers: {'q1': 0},
        startTime: DateTime.now().subtract(const Duration(minutes: 1)),
        endTime: DateTime.now(),
        timeTakenSeconds: 60,
        score: 10,
        accuracy: 100,
      );
      expect(submitRes, isA<Failure<String>>());
    });

    test('LuckyWheelRepository fails closed without client-side RNG fallback', () async {
      final repo = LuckyWheelRepository();

      final spinRes = await repo.spinWheel(
        campaignId: 'camp_1',
        userId: 'user_1',
        currentSlices: const [],
      );
      expect(spinRes, isA<Failure<WheelSpinResult>>());
    });

    test('AuthRepository.restoreSession fails closed even if local profile cache exists', () async {
      final repo = AuthRepository();
      await repo.saveLocalProfile(
        UserProfile(
          id: 'cached-id',
          name: 'Cached User',
          email: 'cached@rankearn.in',
          coins: 9999,
          subscriptionStatus: 'premium',
          createdAt: DateTime(2026, 1, 1),
        ),
      );

      final restoreRes = await repo.restoreSession();
      expect(restoreRes, isA<Failure<UserProfile>>());
    });
  });
}
