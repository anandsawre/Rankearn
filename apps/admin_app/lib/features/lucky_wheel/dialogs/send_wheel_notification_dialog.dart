import 'package:flutter/material.dart';
import 'package:design_system/design_system.dart';
import 'package:data_layer/data_layer.dart';

class SendWheelNotificationDialog extends StatefulWidget {
  const SendWheelNotificationDialog({super.key});

  @override
  State<SendWheelNotificationDialog> createState() => _SendWheelNotificationDialogState();
}

class _SendWheelNotificationDialogState extends State<SendWheelNotificationDialog> {
  final _titleController = TextEditingController(text: '🎡 Free Daily Spin is Ready!');
  final _messageController = TextEditingController(
    text: 'Spin the Lucky Wheel today to win Coins and exclusive rewards. Don’t miss your lucky day!',
  );
  String _target = 'all';
  bool _isSending = false;

  static const List<Map<String, String>> _targetOptions = [
    {'value': 'all', 'label': 'All Registered Users'},
    {'value': 'active', 'label': 'Active Today'},
    {'value': 'inactive', 'label': 'Inactive Users (>3 days)'},
    {'value': 'new', 'label': 'New Users (<7 days)'},
  ];

  @override
  void dispose() {
    _titleController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final title = _titleController.text.trim();
    final body = _messageController.text.trim();
    if (title.isEmpty || body.isEmpty) return;

    setState(() => _isSending = true);
    bool success = false;

    final client = SupabaseConfig.clientSafe;
    if (client != null) {
      try {
        await client.from('notifications').insert({
          'id': 'notif-wheel-${DateTime.now().millisecondsSinceEpoch}',
          'user_id': 'global',
          'title': title,
          'message': body,
          'type': 'lucky_wheel',
          'target_segment': _target,
          'created_at': DateTime.now().toUtc().toIso8601String(),
        });
        success = true;
      } catch (e) {
        debugPrint('Wheel notification insert error: $e');
      }
    }

    if (!mounted) return;
    Navigator.of(context).pop();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          success
              ? 'Push notification broadcasted to $_target!'
              : 'Failed to send notification. Check database connection.',
        ),
        backgroundColor: success ? const Color(0xFF10B981) : const Color(0xFFEF4444),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AppModalDialog(
      title: 'Send Lucky Wheel Notification',
      subtitle: 'Remind users to spin the wheel and boost daily engagement',
      iconData: Icons.campaign_rounded,
      gradientColors: const [Color(0xFFF04483), Color(0xFFFB7185)],
      maxWidth: 520,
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
          onPressed: _isSending ? null : _send,
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF5636F5),
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          ),
          icon: const Icon(Icons.send_rounded, size: 16),
          label: const Text('Broadcast Notification'),
        ),
      ],
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Title
          const Text('Notification Title', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF101A3A))),
          const SizedBox(height: 6),
          TextField(
            controller: _titleController,
            decoration: AppModalDialog.inputDecoration('', focusColor: AppColors.primary),
          ),
          const SizedBox(height: 12),

          // Message
          const Text('Message Body', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF101A3A))),
          const SizedBox(height: 6),
          TextField(
            controller: _messageController,
            maxLines: 3,
            decoration: AppModalDialog.inputDecoration('', focusColor: AppColors.primary),
          ),
          const SizedBox(height: 12),

          // Target audience
          AppDropdown<String>(
            label: 'Target Audience',
            value: _target,
            items: _targetOptions.map((opt) {
              return AppDropdownItem(value: opt['value']!, label: opt['label']!);
            }).toList(),
            onChanged: (val) {
              if (val != null) setState(() => _target = val);
            },
          ),
        ],
      ),
    );
  }
}
