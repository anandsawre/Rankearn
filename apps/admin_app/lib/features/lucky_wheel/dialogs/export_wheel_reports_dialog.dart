import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:design_system/design_system.dart';
import '../models/lucky_wheel_item.dart';

class ExportWheelReportsDialog extends StatefulWidget {
  final List<LuckyWheelCampaignItem> campaigns;
  final List<Map<String, dynamic>> spinHistory;

  const ExportWheelReportsDialog({
    super.key,
    this.campaigns = const [],
    this.spinHistory = const [],
  });

  @override
  State<ExportWheelReportsDialog> createState() => _ExportWheelReportsDialogState();
}

class _ExportWheelReportsDialogState extends State<ExportWheelReportsDialog> {
  String _reportType = 'Campaign Performance Summary';
  String _format = 'CSV (.csv)';
  String _dateScope = 'Last 30 Days';

  static const List<String> _reportTypeOptions = [
    'Campaign Performance Summary',
    'Spin Audit & Reward Ledger',
    'Participant Engagement Report',
    'Coin Balance & Cost Distribution',
  ];

  static const List<String> _dateScopeOptions = [
    'Last 7 Days',
    'Last 30 Days',
    'This Month',
    'All Time',
  ];

  static const List<String> _formatOptions = [
    'CSV (.csv)',
  ];

  Future<void> _export() async {
    final buffer = StringBuffer();
    if (_reportType == 'Spin Audit & Reward Ledger') {
      buffer.writeln('Spin ID,Campaign ID,User ID,Reward Label,Reward Type,Reward Value,Created At');
      for (final s in widget.spinHistory) {
        buffer.writeln(
          '"${s['id']}","${s['campaign_id']}","${s['user_id']}","${s['reward_label']}","${s['reward_type']}",${s['reward_value'] ?? 0},"${s['created_at']}"',
        );
      }
    } else {
      buffer.writeln('Campaign ID,Title,Reward Type,Status,Total Spins,Participants,Start Date,End Date');
      for (final c in widget.campaigns) {
        buffer.writeln(
          '"${c.id}","${c.title}","${c.rewardType.label}","${c.status.label}",${c.totalSpins},${c.participants},"${c.startDate.toIso8601String()}","${c.endDate.toIso8601String()}"',
        );
      }
    }

    await Clipboard.setData(ClipboardData(text: buffer.toString()));
    if (!mounted) return;
    Navigator.of(context).pop();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          '$_reportType ($_dateScope) CSV copied to clipboard (${widget.campaigns.length} campaigns, ${widget.spinHistory.length} spins).',
        ),
        backgroundColor: const Color(0xFF10B981),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AppModalDialog(
      title: 'Export Lucky Wheel Reports',
      subtitle: 'Download spin logs, reward disbursement, and user metrics',
      iconData: Icons.description_outlined,
      gradientColors: const [Color(0xFFE11D48), Color(0xFFFB7185)],
      maxWidth: 500,
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          style: TextButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
              side: const BorderSide(color: Color(0xFFCBD5E1)),
            ),
          ),
          child: const Text('Cancel', style: TextStyle(color: AppColors.textSecondary)),
        ),
        const SizedBox(width: 8),
        ElevatedButton.icon(
          onPressed: _export,
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF5636F5),
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          ),
          icon: const Icon(Icons.file_download_outlined, size: 16),
          label: const Text('Download Report'),
        ),
      ],
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Report Type
          AppDropdown<String>(
            label: 'Report Type',
            value: _reportType,
            items: _reportTypeOptions.map((opt) => AppDropdownItem(value: opt, label: opt)).toList(),
            onChanged: (val) {
              if (val != null) setState(() => _reportType = val);
            },
          ),
          const SizedBox(height: 14),

          // Date Scope
          AppDropdown<String>(
            label: 'Time Period',
            value: _dateScope,
            items: _dateScopeOptions.map((opt) => AppDropdownItem(value: opt, label: opt)).toList(),
            onChanged: (val) {
              if (val != null) setState(() => _dateScope = val);
            },
          ),
          const SizedBox(height: 14),

          // Format
          AppDropdown<String>(
            label: 'File Format',
            value: _format,
            items: _formatOptions.map((opt) => AppDropdownItem(value: opt, label: opt)).toList(),
            onChanged: (val) {
              if (val != null) setState(() => _format = val);
            },
          ),
        ],
      ),
    );
  }
}
