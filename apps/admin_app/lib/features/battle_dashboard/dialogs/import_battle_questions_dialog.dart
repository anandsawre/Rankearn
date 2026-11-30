import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:design_system/design_system.dart';
import '../services/battle_dashboard_service.dart';

class ImportBattleQuestionsDialog extends StatefulWidget {
  const ImportBattleQuestionsDialog({super.key});

  @override
  State<ImportBattleQuestionsDialog> createState() =>
      _ImportBattleQuestionsDialogState();
}

class _ImportBattleQuestionsDialogState
    extends State<ImportBattleQuestionsDialog> {
  final TextEditingController _rawInputController = TextEditingController();
  String _selectedFormat = 'CSV'; // 'CSV', 'Excel', or 'JSON'

  List<Map<String, dynamic>> _validRows = [];
  List<String> _errors = [];
  bool _isParsed = false;
  bool _isImporting = false;

  @override
  void dispose() {
    _rawInputController.dispose();
    super.dispose();
  }

  String _sampleForFormat(String format) {
    if (format == 'Excel') {
      return 'subject\tchapter\ttext_english\ttext_hindi\toption_a\toption_b\toption_c\toption_d\tcorrect_answer\tdifficulty\n'
          'Math\tAlgebra\tIf 5x + 3 = 18, find the value of x.\tयदि 5x + 3 = 18 है, तो x का मान ज्ञात करें।\t2\t3\t4\t5\tB\tmedium\n'
          'Science\tMotion\tWhat is the SI unit of velocity?\tवेग की SI इकाई क्या है?\tm/s\tm/s²\tkm/h\tN\tA\teasy\n'
          'Math\tPercentage\tWhat is 25% of 200?\t200 का 25% कितना होता है?\t25\t40\t50\t75\tC\teasy';
    } else if (format == 'CSV') {
      return 'subject,chapter,text_english,text_hindi,option_a,option_b,option_c,option_d,correct_answer,difficulty\n'
          'Math,Algebra,"If 5x + 3 = 18, find the value of x.","यदि 5x + 3 = 18 है, तो x का मान ज्ञात करें।",2,3,4,5,B,medium\n'
          'Science,Motion,"What is the SI unit of velocity?","वेग की SI इकाई क्या है?",m/s,m/s²,km/h,N,A,easy\n'
          'Math,Percentage,"What is 25% of 200?","200 का 25% कितना होता है?",25,40,50,75,C,easy';
    } else {
      return const JsonEncoder.withIndent('  ').convert([
        {
          'subject': 'Math',
          'chapter': 'Algebra',
          'text_english': 'If 5x + 3 = 18, find the value of x.',
          'text_hindi': 'यदि 5x + 3 = 18 है, तो x का मान ज्ञात करें।',
          'options_english': ['2', '3', '4', '5'],
          'correct_answer': 'B',
          'difficulty': 'medium',
        },
        {
          'subject': 'Science',
          'chapter': 'Motion',
          'text_english': 'What is the SI unit of velocity?',
          'text_hindi': 'वेग की SI इकाई क्या है?',
          'options_english': ['m/s', 'm/s²', 'km/h', 'N'],
          'correct_answer': 'A',
          'difficulty': 'easy',
        },
      ]);
    }
  }

  void _loadSampleTemplate() {
    _rawInputController.text = _sampleForFormat(_selectedFormat);
    _parseData();
  }

  void _copySampleTemplate() {
    Clipboard.setData(ClipboardData(text: _sampleForFormat(_selectedFormat)));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$_selectedFormat sample copied to clipboard!'),
        backgroundColor: const Color(0xFF10B981),
      ),
    );
  }

  int _parseCorrectIndex(dynamic raw) {
    if (raw is int) return raw.clamp(0, 3);
    final str = raw?.toString().trim().toUpperCase() ?? '';
    switch (str) {
      case 'A':
      case '0':
        return 0;
      case 'B':
      case '1':
        return 1;
      case 'C':
      case '2':
        return 2;
      case 'D':
      case '3':
        return 3;
      default:
        return -1;
    }
  }

  List<String> _splitCsvLine(String line) {
    final result = <String>[];
    final buf = StringBuffer();
    bool inQuotes = false;
    for (int i = 0; i < line.length; i++) {
      final ch = line[i];
      if (ch == '"') {
        if (inQuotes && i + 1 < line.length && line[i + 1] == '"') {
          buf.write('"');
          i++;
        } else {
          inQuotes = !inQuotes;
        }
      } else if (ch == ',' && !inQuotes) {
        result.add(buf.toString().trim());
        buf.clear();
      } else {
        buf.write(ch);
      }
    }
    result.add(buf.toString().trim());
    return result;
  }

  void _parseData() {
    final raw = _rawInputController.text.trim();
    if (raw.isEmpty) {
      setState(() {
        _validRows = [];
        _errors = ['Please paste $_selectedFormat data or click "Load Sample".'];
        _isParsed = true;
      });
      return;
    }

    final valid = <Map<String, dynamic>>[];
    final errs = <String>[];

    if (_selectedFormat == 'JSON') {
      try {
        final decoded = jsonDecode(raw);
        if (decoded is! List) {
          errs.add('JSON root must be an array [...] of question objects.');
        } else {
          for (int i = 0; i < decoded.length; i++) {
            final item = decoded[i];
            if (item is! Map) {
              errs.add('Item ${i + 1}: must be a JSON object.');
              continue;
            }
            final qText =
                (item['text_english'] ?? item['question_text'] ?? '').toString().trim();
            final subject =
                (item['subject'] ?? item['topic'] ?? 'General').toString().trim();
            final chapter = (item['chapter'] ?? '').toString().trim();
            final textHi = (item['text_hindi'] ?? '').toString().trim();
            final diff = (item['difficulty'] ?? 'medium').toString().trim();
            final rawOpts = item['options_english'] ?? item['options'];
            final opts = <String>[];
            if (rawOpts is List) {
              for (final o in rawOpts) {
                if (o is Map && o['text'] != null) {
                  opts.add(o['text'].toString().trim());
                } else {
                  opts.add(o.toString().trim());
                }
              }
            } else {
              for (final k in ['option_a', 'option_b', 'option_c', 'option_d']) {
                if (item[k] != null) opts.add(item[k].toString().trim());
              }
            }
            final correctIdx = _parseCorrectIndex(item['correct_answer']);
            if (qText.isEmpty) {
              errs.add('Item ${i + 1}: missing text_english.');
              continue;
            }
            if (opts.length < 4 || opts.any((o) => o.isEmpty)) {
              errs.add('Item ${i + 1}: needs 4 non-empty options.');
              continue;
            }
            if (correctIdx < 0) {
              errs.add('Item ${i + 1}: correct_answer must be A/B/C/D or 0..3.');
              continue;
            }
            valid.add({
              'subject': subject.isEmpty ? 'General' : subject,
              'chapter': chapter,
              'text_english': qText,
              if (textHi.isNotEmpty) 'text_hindi': textHi,
              'options_english': opts.take(4).toList(),
              'correct_answer': correctIdx,
              'difficulty': diff,
            });
          }
        }
      } catch (e) {
        errs.add('Invalid JSON: $e');
      }
    } else {
      final lines = raw
          .split(RegExp(r'\r?\n'))
          .where((l) => l.trim().isNotEmpty)
          .toList();
      if (lines.length < 2) {
        errs.add('Include a header row and at least 1 question row.');
      } else {
        final sep = _selectedFormat == 'Excel' ? '\t' : ',';
        final headers = (_selectedFormat == 'Excel'
                ? lines.first.split(sep).map((s) => s.trim().toLowerCase()).toList()
                : _splitCsvLine(lines.first).map((s) => s.toLowerCase()).toList());

        for (int i = 1; i < lines.length; i++) {
          final cols = _selectedFormat == 'Excel'
              ? lines[i].split(sep).map((s) => s.trim()).toList()
              : _splitCsvLine(lines[i]);
          final rowMap = <String, String>{};
          for (int c = 0; c < headers.length && c < cols.length; c++) {
            rowMap[headers[c]] = cols[c];
          }
          final qText =
              (rowMap['text_english'] ?? rowMap['question_text'] ?? '').trim();
          final subject =
              (rowMap['subject'] ?? rowMap['topic'] ?? 'General').trim();
          final chapter = (rowMap['chapter'] ?? '').trim();
          final textHi = (rowMap['text_hindi'] ?? '').trim();
          final diff = (rowMap['difficulty'] ?? 'medium').trim();
          final opts = [
            rowMap['option_a'] ?? '',
            rowMap['option_b'] ?? '',
            rowMap['option_c'] ?? '',
            rowMap['option_d'] ?? '',
          ];
          final correctIdx = _parseCorrectIndex(rowMap['correct_answer']);
          if (qText.isEmpty) {
            errs.add('Row ${i + 1}: missing text_english.');
            continue;
          }
          if (opts.any((o) => o.isEmpty)) {
            errs.add('Row ${i + 1}: needs option_a, option_b, option_c, option_d.');
            continue;
          }
          if (correctIdx < 0) {
            errs.add('Row ${i + 1}: correct_answer must be A/B/C/D or 0..3.');
            continue;
          }
          valid.add({
            'subject': subject.isEmpty ? 'General' : subject,
            'chapter': chapter,
            'text_english': qText,
            if (textHi.isNotEmpty) 'text_hindi': textHi,
            'options_english': opts,
            'correct_answer': correctIdx,
            'difficulty': diff,
          });
        }
      }
    }

    setState(() {
      _validRows = valid;
      _errors = errs;
      _isParsed = true;
    });
  }

  Future<void> _handleImport() async {
    if (_isImporting || _validRows.isEmpty) return;
    setState(() => _isImporting = true);
    try {
      final count =
          await BattleDashboardService().importBattleQuestions(_validRows);
      if (!mounted) return;
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Imported $count battle questions successfully!'),
          backgroundColor: const Color(0xFF10B981),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isImporting = false;
        _errors = ['Import failed: $e'];
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppModalDialog(
      iconData: Icons.upload_file_rounded,
      title: 'Import Battle Questions',
      subtitle: 'Bulk import bilingual MCQs with Subject & Chapter into Live Battle Pool',
      gradientColors: const [Color(0xFFEC4899), Color(0xFFBE185D)],
      maxWidth: 700,
      scrollable: true,
      actions: [
        AppButton(
          label: 'Cancel',
          variant: AppButtonVariant.outlined,
          onPressed: _isImporting ? null : () => Navigator.of(context).pop(),
        ),
        AppButton(
          label: _validRows.isNotEmpty
              ? 'Import ${_validRows.length} Questions'
              : 'Import Questions',
          variant: AppButtonVariant.primary,
          isLoading: _isImporting,
          disabled: _validRows.isEmpty,
          onPressed: _handleImport,
        ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Format Selector + Sample Actions
          Wrap(
            spacing: 8,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              for (final fmt in ['CSV', 'Excel', 'JSON'])
                ChoiceChip(
                  label: Text(fmt),
                  selected: _selectedFormat == fmt,
                  onSelected: (_) {
                    setState(() {
                      _selectedFormat = fmt;
                      _isParsed = false;
                      _validRows = [];
                      _errors = [];
                    });
                  },
                ),
              const SizedBox(width: 8),
              OutlinedButton.icon(
                onPressed: _loadSampleTemplate,
                icon: const Icon(Icons.auto_awesome_rounded, size: 16),
                label: const Text('Load Sample'),
              ),
              OutlinedButton.icon(
                onPressed: _copySampleTemplate,
                icon: const Icon(Icons.copy_rounded, size: 15),
                label: const Text('Copy Sample'),
              ),
            ],
          ),
          const SizedBox(height: 12),

          const Text(
            'Columns: subject, chapter, text_english, text_hindi (optional), option_a..d, correct_answer (A-D / 0-3), difficulty',
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 8),

          TextField(
            controller: _rawInputController,
            maxLines: 8,
            style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
            decoration: InputDecoration(
              hintText: 'Paste $_selectedFormat data here or click "Load Sample"...',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              filled: true,
              fillColor: const Color(0xFFF8FAFC),
            ),
          ),
          const SizedBox(height: 12),

          Row(
            children: [
              ElevatedButton.icon(
                onPressed: _parseData,
                icon: const Icon(Icons.fact_check_outlined, size: 16),
                label: const Text('Parse & Preview'),
              ),
              const SizedBox(width: 12),
              if (_isParsed)
                Text(
                  '${_validRows.length} valid • ${_errors.length} errors',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 12.5,
                    color: _errors.isEmpty
                        ? const Color(0xFF059669)
                        : const Color(0xFFD97706),
                  ),
                ),
            ],
          ),

          if (_errors.isNotEmpty) ...[
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFFFEF2F2),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: const Color(0xFFFECACA)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: _errors
                    .take(5)
                    .map(
                      (e) => Text(
                        '• $e',
                        style: const TextStyle(
                          color: Color(0xFFDC2626),
                          fontSize: 12,
                        ),
                      ),
                    )
                    .toList(),
              ),
            ),
          ],

          if (_validRows.isNotEmpty) ...[
            const SizedBox(height: 12),
            const Text(
              'Preview:',
              style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13),
            ),
            const SizedBox(height: 6),
            ..._validRows.take(3).map(
              (r) {
                final ch = r['chapter']?.toString() ?? '';
                final subj = r['subject']?.toString() ?? '';
                final tag = ch.isNotEmpty ? '$subj • $ch' : subj;
                return Container(
                  margin: const EdgeInsets.only(bottom: 6),
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF0FDF4),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: const Color(0xFFBBF7D0)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        tag,
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF047857),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        r['text_english'].toString(),
                        style: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                );
              },
            ),
          ],
        ],
      ),
    );
  }
}
