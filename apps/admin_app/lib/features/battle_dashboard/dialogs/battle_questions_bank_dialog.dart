import 'package:flutter/material.dart';
import 'package:design_system/design_system.dart';
import '../services/battle_dashboard_service.dart';

class BattleQuestionsBankDialog extends StatefulWidget {
  const BattleQuestionsBankDialog({super.key});

  @override
  State<BattleQuestionsBankDialog> createState() =>
      _BattleQuestionsBankDialogState();
}

class _BattleQuestionsBankDialogState extends State<BattleQuestionsBankDialog> {
  final TextEditingController _searchController = TextEditingController();
  List<Map<String, dynamic>> _questions = [];
  bool _isLoading = true;
  String _statusFilter = 'All'; // 'All', 'Active', 'Archived'

  @override
  void initState() {
    super.initState();
    _loadQuestions();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadQuestions() async {
    setState(() => _isLoading = true);
    final bool? archivedFlag = _statusFilter == 'Active'
        ? false
        : (_statusFilter == 'Archived' ? true : null);
    final list = await BattleDashboardService().fetchAllBattleQuestions(
      search: _searchController.text,
      isArchived: archivedFlag,
    );
    if (!mounted) return;
    setState(() {
      _questions = list;
      _isLoading = false;
    });
  }

  Future<void> _toggleArchive(Map<String, dynamic> q) async {
    final id = q['id']?.toString() ?? '';
    final currentlyArchived = q['is_archived'] == true;
    try {
      await BattleDashboardService().toggleArchiveBattleQuestion(
        id: id,
        isArchived: !currentlyArchived,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            !currentlyArchived
                ? 'Question archived (hidden from live battles).'
                : 'Question restored to active pool.',
          ),
          backgroundColor: const Color(0xFF10B981),
        ),
      );
      _loadQuestions();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed: $e'),
          backgroundColor: const Color(0xFFDC2626),
        ),
      );
    }
  }

  Future<void> _confirmDelete(Map<String, dynamic> q) async {
    final id = q['id']?.toString() ?? '';
    final confirm = await AppModalDialog.show<bool>(
      context: context,
      builder: (ctx) => AppModalDialog(
        iconData: Icons.delete_outline_rounded,
        title: 'Delete Question?',
        subtitle: 'This action cannot be undone',
        gradientColors: const [Color(0xFFEF4444), Color(0xFFDC2626)],
        maxWidth: 440,
        fullScreenOnMobile: false,
        actions: [
          AppButton(
            label: 'Cancel',
            variant: AppButtonVariant.outlined,
            onPressed: () => Navigator.pop(ctx, false),
          ),
          AppButton(
            label: 'Delete',
            variant: AppButtonVariant.primary,
            backgroundColor: AppColors.error,
            onPressed: () => Navigator.pop(ctx, true),
          ),
        ],
        child: const Text(
          'This will permanently delete this battle question from the database. Consider archiving instead if you only want to hide it.',
          style: AppTypography.bodyMedium,
        ),
      ),
    );
    if (confirm != true) return;
    try {
      await BattleDashboardService().deleteBattleQuestion(id);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Battle question deleted.'),
          backgroundColor: Color(0xFF10B981),
        ),
      );
      _loadQuestions();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Delete failed: $e'),
          backgroundColor: const Color(0xFFDC2626),
        ),
      );
    }
  }

  Future<void> _openEditDialog(Map<String, dynamic> q) async {
    final saved = await AppModalDialog.show<bool>(
      context: context,
      builder: (_) => _EditBattleQuestionDialog(question: q),
    );
    if (saved == true) {
      _loadQuestions();
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppModalDialog(
      iconData: Icons.quiz_outlined,
      title: 'Battle Question Bank',
      subtitle: 'View, edit, archive, or delete bilingual battle MCQs',
      gradientColors: const [Color(0xFF059669), Color(0xFF047857)],
      maxWidth: 820,
      scrollable: false,
      actions: [
        AppButton(
          label: 'Close',
          variant: AppButtonVariant.outlined,
          onPressed: () => Navigator.of(context).pop(),
        ),
      ],
      child: Builder(
        builder: (context) {
          final mq = MediaQuery.of(context);
          final isMobile = mq.size.width < 640;
          final listHeight = isMobile
              ? (mq.size.height - mq.padding.vertical - 175).clamp(320.0, 950.0)
              : 520.0;
          return SizedBox(
            height: listHeight,
            child: Column(
          children: [
            // Search & Filter Bar (stacked on mobile so search isn't squished)
            if (isMobile) ...[
              AppTextField(
                controller: _searchController,
                hintText: 'Search question, subject, or chapter...',
                prefixIcon: const Icon(
                  Icons.search_rounded,
                  size: 18,
                  color: AppColors.textSecondary,
                ),
                onChanged: (_) => _loadQuestions(),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  for (int i = 0; i < 3; i++) ...[
                    if (i > 0) const SizedBox(width: 8),
                    Expanded(
                      child: _buildStatusFilterPill(
                        ['All', 'Active', 'Archived'][i],
                      ),
                    ),
                  ],
                ],
              ),
            ] else
              Row(
                children: [
                  Expanded(
                    child: AppTextField(
                      controller: _searchController,
                      hintText: 'Search question, subject, or chapter...',
                      prefixIcon: const Icon(
                        Icons.search_rounded,
                        size: 18,
                        color: AppColors.textSecondary,
                      ),
                      onChanged: (_) => _loadQuestions(),
                    ),
                  ),
                  const SizedBox(width: 10),
                  for (final status in ['All', 'Active', 'Archived']) ...[
                    Padding(
                      padding: const EdgeInsets.only(left: 6),
                      child: _buildStatusFilterPill(status),
                    ),
                  ],
                ],
              ),
            const SizedBox(height: 12),

            // List
            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : _questions.isEmpty
                      ? const Center(
                          child: Text(
                            'No battle questions match the selected filter.',
                            style: TextStyle(color: AppColors.textSecondary),
                          ),
                        )
                      : ListView.separated(
                          itemCount: _questions.length,
                          separatorBuilder: (_, _) => const SizedBox(height: 10),
                          itemBuilder: (context, index) {
                            final q = _questions[index];
                            final isArchived = q['is_archived'] == true;
                            final subject =
                                (q['subject'] ?? q['topic'] ?? 'General')
                                    .toString();
                            final chapter = (q['chapter'] ?? '').toString();
                            final diff =
                                (q['difficulty'] ?? 'medium').toString();
                            final correctIdx =
                                ((q['correct_answer'] as num?)?.toInt() ?? 0)
                                    .clamp(0, 3);
                            final opts = (q['options_english'] is List)
                                ? (q['options_english'] as List)
                                    .map((e) => e.toString())
                                    .toList()
                                : <String>[];
                            final labels = ['A', 'B', 'C', 'D'];

                            return Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: isArchived
                                    ? const Color(0xFFF8FAFC)
                                    : Colors.white,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: isArchived
                                      ? const Color(0xFFCBD5E1)
                                      : const Color(0xFFE2E8F0),
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 3,
                                        ),
                                        decoration: BoxDecoration(
                                          color: const Color(0xFFEFF6FF),
                                          borderRadius: BorderRadius.circular(6),
                                        ),
                                        child: Text(
                                          chapter.isNotEmpty
                                              ? '$subject • $chapter'
                                              : subject,
                                          style: const TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w700,
                                            color: Color(0xFF1D4ED8),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 6),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 3,
                                        ),
                                        decoration: BoxDecoration(
                                          color: const Color(0xFFFEF3C7),
                                          borderRadius: BorderRadius.circular(6),
                                        ),
                                        child: Text(
                                          diff.toUpperCase(),
                                          style: const TextStyle(
                                            fontSize: 10,
                                            fontWeight: FontWeight.w800,
                                            color: Color(0xFFB45309),
                                          ),
                                        ),
                                      ),
                                      if (isArchived) ...[
                                        const SizedBox(width: 6),
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 8,
                                            vertical: 3,
                                          ),
                                          decoration: BoxDecoration(
                                            color: const Color(0xFFE2E8F0),
                                            borderRadius:
                                                BorderRadius.circular(6),
                                          ),
                                          child: const Text(
                                            'ARCHIVED',
                                            style: TextStyle(
                                              fontSize: 10,
                                              fontWeight: FontWeight.w800,
                                              color: Color(0xFF475569),
                                            ),
                                          ),
                                        ),
                                      ],
                                      const Spacer(),
                                      IconButton(
                                        icon: const Icon(
                                          Icons.edit_outlined,
                                          size: 18,
                                          color: Color(0xFF2563EB),
                                        ),
                                        tooltip: 'Edit',
                                        onPressed: () => _openEditDialog(q),
                                      ),
                                      IconButton(
                                        icon: Icon(
                                          isArchived
                                              ? Icons.unarchive_outlined
                                              : Icons.archive_outlined,
                                          size: 18,
                                          color: const Color(0xFFD97706),
                                        ),
                                        tooltip: isArchived
                                            ? 'Restore from Archive'
                                            : 'Archive',
                                        onPressed: () => _toggleArchive(q),
                                      ),
                                      IconButton(
                                        icon: const Icon(
                                          Icons.delete_outline_rounded,
                                          size: 18,
                                          color: Color(0xFFDC2626),
                                        ),
                                        tooltip: 'Delete',
                                        onPressed: () => _confirmDelete(q),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    (q['text_english'] ?? '').toString(),
                                    style: const TextStyle(
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w700,
                                      color: Color(0xFF0F172A),
                                    ),
                                  ),
                                  if ((q['text_hindi'] ?? '')
                                      .toString()
                                      .trim()
                                      .isNotEmpty) ...[
                                    const SizedBox(height: 2),
                                    Text(
                                      q['text_hindi'].toString(),
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: Color(0xFF64748B),
                                      ),
                                    ),
                                  ],
                                  if (opts.isNotEmpty) ...[
                                    const SizedBox(height: 8),
                                    for (int rowStart = 0;
                                        rowStart < opts.length.clamp(0, 4);
                                        rowStart += 2) ...[
                                      if (rowStart > 0) const SizedBox(height: 6),
                                      Row(
                                        children: [
                                          for (int col = 0; col < 2; col++) ...[
                                            if (col > 0) const SizedBox(width: 8),
                                            if (rowStart + col <
                                                opts.length.clamp(0, 4))
                                              Expanded(
                                                child: _buildOptionChip(
                                                  label: labels[rowStart + col],
                                                  text: opts[rowStart + col],
                                                  isCorrect:
                                                      (rowStart + col) ==
                                                          correctIdx,
                                                ),
                                              )
                                            else
                                              const Spacer(),
                                          ],
                                        ],
                                      ),
                                    ],
                                  ],
                                ],
                              ),
                            );
                          },
                        ),
            ),
          ],
        ),
      );
        },
      ),
    );
  }

  Widget _buildStatusFilterPill(String status) {
    final isSelected = _statusFilter == status;
    return InkWell(
      onTap: () {
        setState(() => _statusFilter = status);
        _loadQuestions();
      },
      borderRadius: AppRadii.borderMd,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        height: 44,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: isSelected ? AppColors.brandGreen : AppColors.surfaceSubtle,
          borderRadius: AppRadii.borderMd,
          border: Border.all(
            color: isSelected ? AppColors.brandGreen : AppColors.borderSubtle,
          ),
        ),
        child: Text(
          status,
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w700,
            color: isSelected ? Colors.white : AppColors.textPrimary,
          ),
        ),
      ),
    );
  }

  Widget _buildOptionChip({
    required String label,
    required String text,
    required bool isCorrect,
  }) {
    final cleaned = text
        .replaceFirst(RegExp(r'^[A-Da-d][\)\.\:]\s*'), '')
        .trim();
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
      decoration: BoxDecoration(
        color: isCorrect ? const Color(0xFFECFDF5) : const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: isCorrect ? const Color(0xFF10B981) : const Color(0xFFE2E8F0),
        ),
      ),
      child: Text(
        '$label. $cleaned',
        style: TextStyle(
          fontSize: 11.5,
          fontWeight: isCorrect ? FontWeight.w800 : FontWeight.w500,
          color: isCorrect ? const Color(0xFF047857) : const Color(0xFF334155),
        ),
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
      ),
    );
  }
}

class _EditBattleQuestionDialog extends StatefulWidget {
  final Map<String, dynamic> question;

  const _EditBattleQuestionDialog({required this.question});

  @override
  State<_EditBattleQuestionDialog> createState() =>
      _EditBattleQuestionDialogState();
}

class _EditBattleQuestionDialogState extends State<_EditBattleQuestionDialog> {
  late TextEditingController _subjectCtrl;
  late TextEditingController _chapterCtrl;
  late TextEditingController _engCtrl;
  late TextEditingController _hiCtrl;
  late List<TextEditingController> _optCtrls;
  late int _correctIndex;
  late String _difficulty;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final q = widget.question;
    _subjectCtrl = TextEditingController(
      text: (q['subject'] ?? q['topic'] ?? '').toString(),
    );
    _chapterCtrl = TextEditingController(
      text: (q['chapter'] ?? '').toString(),
    );
    _engCtrl = TextEditingController(
      text: (q['text_english'] ?? '').toString(),
    );
    _hiCtrl = TextEditingController(
      text: (q['text_hindi'] ?? '').toString(),
    );
    final rawOpts = (q['options_english'] is List)
        ? (q['options_english'] as List).map((e) => e.toString()).toList()
        : <String>[];
    _optCtrls = List.generate(
      4,
      (i) => TextEditingController(text: i < rawOpts.length ? rawOpts[i] : ''),
    );
    _correctIndex =
        ((q['correct_answer'] as num?)?.toInt() ?? 0).clamp(0, 3);
    final diff = (q['difficulty'] ?? 'medium').toString().toLowerCase();
    _difficulty =
        (diff == 'easy' || diff == 'medium' || diff == 'hard') ? diff : 'medium';
  }

  @override
  void dispose() {
    _subjectCtrl.dispose();
    _chapterCtrl.dispose();
    _engCtrl.dispose();
    _hiCtrl.dispose();
    for (final c in _optCtrls) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    if (_isSaving) return;
    if (_engCtrl.text.trim().isEmpty ||
        _optCtrls.any((c) => c.text.trim().isEmpty)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Question text and all 4 options are required.'),
          backgroundColor: Color(0xFFD97706),
        ),
      );
      return;
    }
    setState(() => _isSaving = true);
    try {
      await BattleDashboardService().updateBattleQuestion(
        id: widget.question['id'].toString(),
        textEnglish: _engCtrl.text,
        textHindi: _hiCtrl.text,
        optionsEnglish: _optCtrls.map((c) => c.text).toList(),
        correctAnswer: _correctIndex,
        subject: _subjectCtrl.text,
        chapter: _chapterCtrl.text,
        difficulty: _difficulty,
      );
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } catch (e) {
      if (!mounted) return;
      setState(() => _isSaving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Update failed: $e'),
          backgroundColor: const Color(0xFFDC2626),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final labels = ['A', 'B', 'C', 'D'];
    return AppModalDialog(
      iconData: Icons.edit_rounded,
      title: 'Edit Battle Question',
      gradientColors: const [Color(0xFF2563EB), Color(0xFF1D4ED8)],
      maxWidth: 620,
      scrollable: true,
      actions: [
        AppButton(
          label: 'Cancel',
          variant: AppButtonVariant.outlined,
          onPressed: _isSaving ? null : () => Navigator.of(context).pop(false),
        ),
        AppButton(
          label: 'Save Changes',
          variant: AppButtonVariant.primary,
          isLoading: _isSaving,
          onPressed: _save,
        ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: AppTextField(
                  label: 'Subject',
                  hintText: 'e.g. Science',
                  controller: _subjectCtrl,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: AppTextField(
                  label: 'Chapter / Topic',
                  hintText: 'e.g. Motion',
                  controller: _chapterCtrl,
                ),
              ),
              const SizedBox(width: 10),
              SizedBox(
                width: 140,
                child: AppDropdown<String>.simple(
                  label: 'Difficulty',
                  value: _difficulty,
                  items: const ['easy', 'medium', 'hard'],
                  itemLabel: (s) => s[0].toUpperCase() + s.substring(1),
                  onChanged: (v) {
                    if (v != null) setState(() => _difficulty = v);
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          AppTextField(
            label: 'Question (English)',
            hintText: 'Enter question in English...',
            controller: _engCtrl,
            maxLines: 2,
          ),
          const SizedBox(height: 12),
          AppTextField(
            label: 'Question (Hindi - Optional)',
            hintText: 'Enter question in Hindi...',
            controller: _hiCtrl,
            maxLines: 2,
          ),
          const SizedBox(height: 14),
          const Text(
            'Options (Tap A/B/C/D to mark correct answer)',
            style: AppTypography.labelMedium,
          ),
          const SizedBox(height: 8),
          for (int i = 0; i < 4; i++) ...[
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  GestureDetector(
                    onTap: () => setState(() => _correctIndex = i),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 150),
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: _correctIndex == i
                            ? AppColors.brandGreen
                            : AppColors.surfaceSubtle,
                        border: Border.all(
                          color: _correctIndex == i
                              ? AppColors.brandGreen
                              : AppColors.borderSubtle,
                        ),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        labels[i],
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 13.5,
                          color: _correctIndex == i
                              ? Colors.white
                              : AppColors.textPrimary,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: AppTextField(
                      hintText: 'Option ${labels[i]}',
                      controller: _optCtrls[i],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
