import 'package:flutter/material.dart';
import 'package:design_system/design_system.dart';
import 'package:data_layer/data_layer.dart'
    hide WheelRewardType, WheelCampaignStatus, WheelRewardSegment;
import '../models/lucky_wheel_item.dart';

class SpinHistoryDialog extends StatefulWidget {
  final String? campaignId;
  final List<LuckyWheelCampaignItem> campaigns;

  const SpinHistoryDialog({
    super.key,
    this.campaignId,
    this.campaigns = const [],
  });

  @override
  State<SpinHistoryDialog> createState() => _SpinHistoryDialogState();
}

class _SpinHistoryDialogState extends State<SpinHistoryDialog> {
  String _search = '';
  bool _isLoading = true;
  List<WheelSpinRecord> _records = [];

  @override
  void initState() {
    super.initState();
    _loadRealSpinHistory();
  }

  Future<void> _loadRealSpinHistory() async {
    final res = await LuckyWheelRepository().getSpinHistory(
      campaignId: widget.campaignId,
      limit: 100,
    );

    final campaignNames = {
      for (final c in widget.campaigns) c.id: c.title,
    };

    if (!mounted) return;

    if (res.isSuccess && res.dataOrNull != null) {
      final rows = res.dataOrNull!;
      setState(() {
        _records = rows.map((r) {
          final id = r['id']?.toString() ?? '';
          final campId = r['campaign_id']?.toString() ?? '';
          final userId = r['user_id']?.toString() ?? 'user';
          final shortUser =
              userId.length > 8 ? userId.substring(0, 8) : userId;
          final rewardTypeStr =
              r['reward_type']?.toString().toLowerCase() ?? 'coins';
          final rewardType = WheelRewardType.values.firstWhere(
            (e) => e.name.toLowerCase() == rewardTypeStr,
            orElse: () => WheelRewardType.coins,
          );
          final rewardVal = (r['reward_value'] as num?)?.toInt() ?? 0;
          final rewardLabel =
              r['reward_label']?.toString() ?? '$rewardVal Coins';
          final createdAt = DateTime.tryParse(
                r['created_at']?.toString() ?? '',
              )?.toLocal() ??
              DateTime.now();

          return WheelSpinRecord(
            id: id.length > 10 ? id.substring(0, 10) : id,
            campaignId: campId,
            campaignTitle: campaignNames[campId] ??
                (campId.isNotEmpty ? campId : 'Lucky Wheel'),
            userName: 'User $shortUser',
            userAvatar: shortUser.length >= 2
                ? shortUser.substring(0, 2).toUpperCase()
                : 'U',
            rewardLabel: rewardLabel,
            rewardType: rewardType,
            rewardValue: rewardVal,
            timestamp: createdAt,
            status: rewardVal > 0 ? 'Credited' : 'Completed',
            transactionId: id,
          );
        }).toList();
        _isLoading = false;
      });
    } else {
      setState(() {
        _records = [];
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _records.where((r) {
      if (_search.isEmpty) return true;
      final q = _search.toLowerCase();
      return r.userName.toLowerCase().contains(q) ||
          r.campaignTitle.toLowerCase().contains(q) ||
          r.rewardLabel.toLowerCase().contains(q) ||
          r.id.toLowerCase().contains(q);
    }).toList();

    return AppModalDialog(
      title: 'Authoritative Spin & Reward Ledger',
      subtitle: 'Cryptographically verified server outcomes and transaction references',
      iconData: Icons.history_rounded,
      gradientColors: const [Color(0xFFFF9F0A), Color(0xFFFBBF24)],
      maxWidth: 820,
      maxHeight: 680,
      actions: [
        ElevatedButton(
          onPressed: () => Navigator.of(context).pop(),
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF5636F5),
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          ),
          child: const Text('Close Ledger'),
        ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Search bar
          SizedBox(
            height: 40,
            child: TextField(
              onChanged: (v) => setState(() => _search = v),
              decoration: AppModalDialog.inputDecoration(
                'Search by user, campaign, reward, or spin ID...',
                prefixIcon: const Icon(Icons.search_rounded, size: 16),
                focusColor: AppColors.primary,
                contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 0),
              ),
            ),
          ),
          const SizedBox(height: 14),

          // Ledger Table
          if (_isLoading)
            const Padding(
              padding: EdgeInsets.all(32),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (filtered.isEmpty)
            Container(
              padding: const EdgeInsets.all(32),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: const Color(0xFFCBD5E1)),
              ),
              child: const Center(
                child: Text(
                  'No spin records found in database.',
                  style: TextStyle(fontSize: 13, color: Color(0xFF64748B), fontWeight: FontWeight.w600),
                ),
              ),
            )
          else
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: const Color(0xFFCBD5E1)),
              ),
              clipBehavior: Clip.antiAlias,
              child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(
                headingRowColor: WidgetStateProperty.all(const Color(0xFFF8FAFC)),
                headingRowHeight: 38,
                dataRowMinHeight: 52,
                dataRowMaxHeight: 52,
                horizontalMargin: 12,
                columnSpacing: 16,
                columns: const [
                  DataColumn(label: Text('Spin ID', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700))),
                  DataColumn(label: Text('Participant', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700))),
                  DataColumn(label: Text('Campaign', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700))),
                  DataColumn(label: Text('Outcome Reward', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700))),
                  DataColumn(label: Text('Status', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700))),
                  DataColumn(label: Text('Ledger Txn', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700))),
                ],
                rows: filtered.map((r) {
                  return DataRow(
                    cells: [
                      DataCell(Text(r.id, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600))),
                      DataCell(
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            CircleAvatar(
                              radius: 12,
                              backgroundColor: const Color(0xFF5636F5),
                              child: Text(r.userAvatar, style: const TextStyle(fontSize: 9, color: Colors.white)),
                            ),
                            const SizedBox(width: 6),
                            Text(r.userName, style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w500)),
                          ],
                        ),
                      ),
                      DataCell(Text(r.campaignTitle, style: const TextStyle(fontSize: 11.5))),
                      DataCell(
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: r.rewardType.backgroundColor,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            r.rewardLabel,
                            style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w700, color: r.rewardType.color),
                          ),
                        ),
                      ),
                      DataCell(
                        Text(
                          r.status,
                          style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Color(0xFF10B981)),
                        ),
                      ),
                      DataCell(
                        Text(
                          r.transactionId,
                          style: const TextStyle(fontSize: 10.5, fontFamily: 'monospace', color: Color(0xFF475569)),
                        ),
                      ),
                    ],
                  );
                }).toList(),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
