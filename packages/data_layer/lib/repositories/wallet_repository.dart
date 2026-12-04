import 'package:shared_core/shared_core.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/wallet_transaction_model.dart';
import '../supabase/supabase_config.dart';

/// Wallet, Transactions, and Financial Operations Repository
class WalletRepository {
  final SupabaseClient? _explicitClient;

  WalletRepository({SupabaseClient? client}) : _explicitClient = client;

  SupabaseClient? get _client => _explicitClient ?? SupabaseConfig.clientSafe;

  /// Fetch User Transaction Ledger with Pagination
  Future<Result<List<WalletTransactionModel>>> getTransactions({
    required String userId,
    int limit = 20,
    int offset = 0,
  }) async {
    final client = _client;
    if (client == null) {
      return const Success([]);
    }
    try {
      final authId = client.auth.currentUser?.id;
      final targetUserId = (authId != null && authId.isNotEmpty) ? authId : userId;

      final data = await client
          .from('wallet_transactions')
          .select()
          .or('user_id.eq.$targetUserId,user_id.eq.$userId')
          .order('created_at', ascending: false)
          .range(offset, offset + limit - 1);

      final list = (data as List).map((m) => WalletTransactionModel.fromMap(m)).toList();
      return Success(list);
    } catch (e) {
      return Failure('Error fetching transactions: $e', e);
    }
  }

  /// Get current user coins from profiles table
  Future<Result<int>> getProfileCoins(String userId) async {
    final client = _client;
    if (client == null) return const Failure('Database not connected');
    try {
      final authId = client.auth.currentUser?.id;
      final targetUserId = (authId != null && authId.isNotEmpty) ? authId : userId;

      final data = await client
          .from('profiles')
          .select('coins')
          .eq('id', targetUserId)
          .maybeSingle();

      if (data != null && data['coins'] != null) {
        return Success((data['coins'] as num).toInt());
      }
      return const Success(0);
    } catch (e) {
      return Failure('Error fetching coins: $e', e);
    }
  }

  /// Submit Manual UPI Top-up Request
  Future<Result<bool>> submitTopUpRequest({
    required String userId,
    required double amount,
    required int coinsAwarded,
    required String utr,
    required String userName,
    required String userEmail,
    String? userPhone,
  }) async {
    final client = _client;
    if (client == null) {
      return const Failure('Database not connected');
    }
    try {
      final cleanUtr = utr.trim().toUpperCase();
      final authUserId = client.auth.currentUser?.id;
      final isUuid = RegExp(r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$').hasMatch(userId);

      // Prefer authenticated Supabase auth UUID if available; otherwise use userId
      final effectiveUserId = (authUserId != null && authUserId.isNotEmpty)
          ? authUserId
          : (isUuid ? userId : userId);

      final payload = <String, dynamic>{
        'id': 'TOPUP_${DateTime.now().millisecondsSinceEpoch}',
        'user_id': effectiveUserId,
        'amount': amount,
        'coins_awarded': coinsAwarded,
        'utr': cleanUtr,
        'status': 'pending',
        'user_name': userName,
        'user_email': userEmail,
        'user_phone': userPhone ?? 'N/A',
        'created_at': DateTime.now().toUtc().toIso8601String(),
      };

      await client.from('topup_requests').insert(payload);
      return const Success(true);
    } catch (e) {
      if (e.toString().contains('duplicate key') || e.toString().contains('topup_requests_utr_key')) {
        return const Failure('This UTR has already been submitted. Please check your transaction reference.');
      }
      return Failure('Failed to submit top-up request: $e', e);
    }
  }

  /// Submit Coin Withdrawal Request
  Future<Result<bool>> submitWithdrawalRequest({
    required String userId,
    required int coinsDeducted,
    required double payoutAmount,
    required String method, // 'upi' | 'bank'
    String? upiId,
    Map<String, dynamic>? bankDetails,
    String? userName,
    String? userEmail,
  }) async {
    final client = _client;
    if (client == null) {
      return const Failure('Database not connected');
    }
    try {
      final authUserId = client.auth.currentUser?.id;
      final effectiveUserId = (authUserId != null && authUserId.isNotEmpty)
          ? authUserId
          : userId;

      final payload = <String, dynamic>{
        'id': 'WITHDRAW_${DateTime.now().millisecondsSinceEpoch}',
        'user_id': effectiveUserId,
        'coins_deducted': coinsDeducted,
        'payout_amount': payoutAmount,
        'method': method.trim().toLowerCase(),
        'upi_id': upiId,
        'bank_details': bankDetails ?? {},
        'status': 'pending',
        'created_at': DateTime.now().toUtc().toIso8601String(),
      };

      if (userName != null && userName.isNotEmpty) {
        payload['user_name'] = userName;
      }
      if (userEmail != null && userEmail.isNotEmpty) {
        payload['user_email'] = userEmail;
      }

      await client.from('withdrawal_requests').insert(payload);
      return const Success(true);
    } catch (e) {
      return Failure('Failed to submit withdrawal request: $e', e);
    }
  }

  /// Spin Lucky Wheel via atomic RPC
  Future<Result<Map<String, dynamic>>> spinLuckyWheel(String userId) async {
    final client = _client;
    if (client == null) {
      return const Failure('Database not connected');
    }
    try {
      final res = await client.rpc('spin_lucky_wheel', params: {
        'p_user_id': userId,
      });

      return Success(Map<String, dynamic>.from(res));
    } catch (e) {
      return Failure('Failed to spin lucky wheel: $e', e);
    }
  }

  /// Fetch Platform App Configuration Document
  Future<Result<Map<String, dynamic>>> getConfig(String key) async {
    final client = _client;
    if (client == null) {
      return const Success({});
    }
    try {
      final data = await client
          .from('app_configs')
          .select('value')
          .eq('key', key)
          .maybeSingle();

      if (data == null) {
        return const Success({});
      }

      return Success(Map<String, dynamic>.from(data['value'] as Map));
    } catch (e) {
      return Failure('Error fetching config $key: $e', e);
    }
  }

  /// Admin: Approve Top-up Request and atomically credit coins to user via RPC
  Future<Result<bool>> approveTopUpRequest({
    required String requestId,
    required String userId,
    required int coinsAwarded,
    required String utr,
    String? userName,
  }) async {
    final client = _client;
    if (client == null) {
      return const Failure('Database not connected');
    }
    try {
      final rpcRes = await client.rpc('admin_approve_topup', params: {
        'p_request_id': requestId,
        'p_coins': coinsAwarded,
      });
      if (rpcRes is Map && rpcRes['success'] == true) {
        return const Success(true);
      }
      final msg = (rpcRes is Map ? rpcRes['message']?.toString() : null) ??
          'Top-up approval RPC did not succeed';
      return Failure(msg);
    } catch (e) {
      return Failure('Failed to approve top-up: $e', e);
    }
  }

  /// Admin: Reject Top-up Request
  Future<Result<bool>> rejectTopUpRequest({
    required String requestId,
    String? reason,
  }) async {
    final client = _client;
    if (client == null) {
      return const Failure('Database not connected');
    }
    try {
      await client
          .from('topup_requests')
          .update({
            'status': 'rejected',
            'rejection_reason': reason ?? 'Payment could not be verified',
            'updated_at': DateTime.now().toUtc().toIso8601String(),
          })
          .eq('id', requestId);

      return const Success(true);
    } catch (e) {
      return Failure('Failed to reject top-up: $e', e);
    }
  }

  /// Admin: Process and mark coin withdrawal payout as completed atomically via RPC
  Future<Result<bool>> processWithdrawalPayout({
    required String requestId,
    required String payoutRef,
    String? adminId,
  }) async {
    final client = _client;
    if (client == null) {
      return const Failure('Database not connected');
    }
    try {
      final rpcRes = await client.rpc('process_withdrawal_request', params: {
        'p_request_id': requestId,
        'p_action': 'complete',
        'p_rejection_reason': null,
      });
      if (rpcRes is Map && rpcRes['success'] == true) {
        return const Success(true);
      }
      return const Failure('Withdrawal payout RPC did not succeed');
    } catch (e) {
      return Failure('Failed to process withdrawal payout: $e', e);
    }
  }

  /// Admin: Reject withdrawal request and atomically refund coins via RPC
  Future<Result<bool>> rejectWithdrawalRequest({
    required String requestId,
    required String userId,
    required int coinsDeducted,
    String? reason,
  }) async {
    final client = _client;
    if (client == null) {
      return const Failure('Database not connected');
    }
    try {
      final rpcRes = await client.rpc('process_withdrawal_request', params: {
        'p_request_id': requestId,
        'p_action': 'reject',
        'p_rejection_reason': reason ?? 'Payout request rejected by admin',
      });
      if (rpcRes is Map && rpcRes['success'] == true) {
        return const Success(true);
      }
      return const Failure('Withdrawal rejection RPC did not succeed');
    } catch (e) {
      return Failure('Failed to reject withdrawal: $e', e);
    }
  }

  /// Admin: Directly Credit or Debit User Coins atomically via RPC
  Future<Result<int>> adjustUserCoins({
    required String userId,
    required int coinsDelta,
    required String reason,
    String? adminEmail,
  }) async {
    final client = _client;
    if (client == null) {
      return const Failure('Database not connected');
    }
    try {
      final effectiveReason = reason.trim().isNotEmpty
          ? '${reason.trim()} (by ${adminEmail ?? "admin"})'
          : (coinsDelta >= 0 ? 'Admin Coin Grant' : 'Admin Coin Deduction');
      final rpcRes = await client.rpc('admin_adjust_balance', params: {
        'p_user_id': userId,
        'p_amount': coinsDelta,
        'p_reason': effectiveReason,
      });
      if (rpcRes is Map && rpcRes['success'] == true) {
        final newBalance = (rpcRes['new_balance'] as num?)?.toInt() ?? 0;
        return Success(newBalance);
      }
      return const Failure('Balance adjustment RPC did not succeed');
    } catch (e) {
      return Failure('Failed to adjust coins: $e', e);
    }
  }
}
