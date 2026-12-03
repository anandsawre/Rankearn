import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:data_layer/data_layer.dart';
import 'package:design_system/design_system.dart';
import '../models/test_series_item.dart';

class ImportTestsDialog extends StatefulWidget {
  final List<TestSeriesItem> existingTests;
  final ValueChanged<List<TestSeriesItem>> onImportTests;

  const ImportTestsDialog({
    super.key,
    required this.existingTests,
    required this.onImportTests,
  });

  @override
  State<ImportTestsDialog> createState() => _ImportTestsDialogState();
}

class _ImportTestsDialogState extends State<ImportTestsDialog> {
  final TextEditingController _rawInputController = TextEditingController();
  String _selectedFormat = 'CSV'; // 'Excel', 'CSV', 'JSON'
  String? _targetExam;
  List<ExamCategoryModel> _examList = [];
  bool _isLoadingExams = true;

  List<TestSeriesItem> _parsedTests = [];
  String? _parseError;
  String? _uploadedFileName;
  bool _isReadingFile = false;

  @override
  void initState() {
    super.initState();
    _loadExams();
  }

  @override
  void dispose() {
    _rawInputController.dispose();
    super.dispose();
  }

  Future<void> _loadExams() async {
    try {
      final res = await TestsRepository().getExamCategoryList();
      if (!mounted) return;
      if (res is Success<List<ExamCategoryModel>>) {
        setState(() {
          _examList = res.data;
          _targetExam = _examList.isNotEmpty ? _examList.first.id : null;
          _isLoadingExams = false;
        });
      } else {
        setState(() => _isLoadingExams = false);
      }
    } catch (_) {
      if (mounted) setState(() => _isLoadingExams = false);
    }
  }

  void _insertFormatExample() {
    if (_selectedFormat == 'CSV') {
      _rawInputController.text =
          'title,subject,topic,duration_minutes,total_questions,price_inr,status\n'
          '"Mock Test Title",General Science,Topic Name,60,50,0,published';
    } else if (_selectedFormat == 'Excel') {
      _rawInputController.text =
          'title\tsubject\ttopic\tduration_minutes\ttotal_questions\tprice_inr\tstatus\n'
          'Mock Test Title\tGeneral Science\tTopic Name\t60\t50\t0\tpublished';
    } else {
      _rawInputController.text = const JsonEncoder.withIndent('  ').convert([
        {
          'title': 'Mock Test Title',
          'subject': 'General Science',
          'topic': 'Topic Name',
          'duration_minutes': 60,
          'total_questions': 50,
          'price_inr': 0,
          'status': 'published',
        }
      ]);
    }
    setState(() {
      _parsedTests.clear();
      _parseError = null;
    });
  }

  void _parseData() {
    setState(() {
      _parseError = null;
      _parsedTests.clear();
    });

    final text = _rawInputController.text.trim();
    if (text.isEmpty) {
      setState(() => _parseError = 'Please paste CSV, TSV, or JSON import data first.');
      return;
    }

    try {
      final List<TestSeriesItem> results = [];
      final baseMicros = DateTime.now().microsecondsSinceEpoch;
      if (_selectedFormat == 'JSON') {
        final dynamic decoded = jsonDecode(text);
        if (decoded is List) {
          for (int i = 0; i < decoded.length; i++) {
            final item = decoded[i];
            if (item is Map<String, dynamic>) {
              results.add(_mapToTestItem(item, baseMicros, i));
            }
          }
        } else {
          setState(() => _parseError = 'JSON root must be an array of test objects.');
          return;
        }
      } else {
        final isTab = _selectedFormat == 'Excel';
        final lines = text.split('\n').where((l) => l.trim().isNotEmpty).toList();
        if (lines.length <= 1) {
          setState(() => _parseError = 'Include a header row plus at least one data row.');
          return;
        }
        for (int i = 1; i < lines.length; i++) {
          final row = _parseDelimitedLine(lines[i], isTab ? '\t' : ',');
          if (row.isEmpty || row[0].trim().isEmpty) continue;
          results.add(TestSeriesItem(
            id: 'imp_${baseMicros}_$i',
            title: row[0].trim(),
            description: _targetExam != null
                ? 'Imported test paper for $_targetExam'
                : 'Imported test paper',
            examCategoryId: _targetExam,
            totalTests: 1,
            totalQuestions: int.tryParse(row.length > 4 ? row[4] : '0') ?? 0,
            durationMinutes: int.tryParse(row.length > 3 ? row[3] : '60') ?? 60,
            negativeMarking: 0.25,
            priceInr: int.tryParse(row.length > 5 ? row[5] : '0') ?? 0,
            entryFeeCoins: 0,
            enrollments: 0,
            status: (row.length > 6 && row[6].toLowerCase().contains('draft'))
                ? TestSeriesStatus.draft
                : TestSeriesStatus.published,
            testMode: 'mock',
            subject: (row.length > 1 && row[1].trim().isNotEmpty) ? row[1].trim() : 'General',
            topic: (row.length > 2 && row[2].trim().isNotEmpty) ? row[2].trim() : null,
            createdAt: DateTime.now(),
            icon: Icons.description_outlined,
            iconColor: const Color(0xFFFF9500),
          ));
        }
      }

      if (results.isEmpty) {
        setState(() => _parseError = 'No valid test records could be parsed.');
      } else {
        setState(() => _parsedTests = results);
      }
    } catch (e) {
      setState(() => _parseError = 'Parsing error: $e');
    }
  }

  TestSeriesItem _mapToTestItem(Map<String, dynamic> m, int baseMicros, int idx) {
    final title = m['title']?.toString().trim() ?? '';
    return TestSeriesItem(
      id: 'imp_${baseMicros}_$idx',
      title: title.isNotEmpty ? title : 'Imported Test ${idx + 1}',
      description: m['description']?.toString() ?? '',
      examCategoryId: _targetExam,
      totalTests: 1,
      totalQuestions: (m['total_questions'] as num?)?.toInt() ?? 0,
      durationMinutes: (m['duration_minutes'] as num?)?.toInt() ?? 60,
      negativeMarking: (m['negative_marking'] as num?)?.toDouble() ?? 0.25,
      priceInr: (m['price_inr'] as num?)?.toInt() ?? 0,
      entryFeeCoins: 0,
      enrollments: 0,
      status: (m['status']?.toString().toLowerCase() == 'draft')
          ? TestSeriesStatus.draft
          : TestSeriesStatus.published,
      testMode: m['test_mode']?.toString() ?? 'mock',
      subject: (m['subject']?.toString().trim().isNotEmpty == true)
          ? m['subject'].toString().trim()
          : 'General',
      topic: m['topic']?.toString().trim(),
      createdAt: DateTime.now(),
      icon: Icons.description_outlined,
      iconColor: const Color(0xFFFF9500),
    );
  }

  List<String> _parseDelimitedLine(String line, String sep) {
    final values = <String>[];
    final sb = StringBuffer();
    bool inQuote = false;
    for (int i = 0; i < line.length; i++) {
      final ch = line[i];
      if (ch == '"') {
        inQuote = !inQuote;
      } else if (ch == sep && !inQuote) {
        values.add(sb.toString().trim());
        sb.clear();
      } else {
        sb.write(ch);
      }
    }
    values.add(sb.toString().trim());
    return values;
  }

  void _submit() {
    if (_parsedTests.isEmpty) return;
    widget.onImportTests(_parsedTests);
    Navigator.of(context).pop();
  }

  Future<void> _pickLocalFile() async {
    setState(() {
      _isReadingFile = true;
      _parseError = null;
    });

    try {
      final files = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: const ['csv', 'tsv', 'txt', 'json'],
      );

      if (files.isEmpty) {
        if (mounted) setState(() => _isReadingFile = false);
        return;
      }

      final file = files.first;
      final bytes = await file.xFile.readAsBytes();
      if (bytes.isEmpty) {
        if (mounted) {
          setState(() {
            _isReadingFile = false;
            _parseError = 'Selected file is empty or could not be read.';
          });
        }
        return;
      }

      final content = utf8.decode(bytes, allowMalformed: true);
      final lowerName = file.name.toLowerCase();
      String detectedFormat = _selectedFormat;
      if (lowerName.endsWith('.json')) {
        detectedFormat = 'JSON';
      } else if (lowerName.endsWith('.tsv') || lowerName.endsWith('.txt')) {
        detectedFormat = 'Excel';
      } else if (lowerName.endsWith('.csv')) {
        detectedFormat = 'CSV';
      }

      if (!mounted) return;
      setState(() {
        _uploadedFileName = file.name;
        _selectedFormat = detectedFormat;
        _rawInputController.text = content;
        _isReadingFile = false;
      });
      _parseData();
    } catch (e) {
      if (mounted) {
        setState(() {
          _isReadingFile = false;
          _parseError = 'Failed to read local file: $e';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppModalDialog(
      title: 'Import Tests & Papers',
      subtitle: 'Bulk import test papers from Excel, CSV or JSON datasets',
      iconData: Icons.cloud_upload_outlined,
      gradientColors: const [Color(0xFFFF9500), Color(0xFFF59E0B)],
      maxWidth: 680,
      scrollable: true,
      actions: [
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerRight,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              OutlinedButton(
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: Color(0xFFCBD5E1)),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                ),
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancel', style: TextStyle(color: Color(0xFF64748B), fontWeight: FontWeight.w600, fontSize: 12)),
              ),
              const SizedBox(width: 8),
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1E293B),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  elevation: 0,
                ),
                onPressed: _parseData,
                icon: const Icon(Icons.bolt_rounded, size: 15),
                label: const Text('Parse & Preview Data', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
              ),
              const SizedBox(width: 8),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFFF9500),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  elevation: 0,
                ),
                onPressed: _parsedTests.isNotEmpty ? _submit : null,
                child: Text(
                  _parsedTests.isNotEmpty ? 'Import ${_parsedTests.length} Tests' : 'Import Tests',
                  style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12),
                ),
              ),
            ],
          ),
        ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Row 1: Target Exam & Format Selector
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Target Exam', style: _labelStyle),
                    const SizedBox(height: 6),
                    AppDropdown<String>(
                      value: _examList.any((e) => e.id == _targetExam) ? _targetExam : null,
                      hint: _isLoadingExams ? 'Loading exams...' : 'Select Target Exam...',
                      focusedBorderColor: const Color(0xFFFF9500),
                      selectedItemColor: const Color(0xFFFF9500),
                      selectedItemBackgroundColor: const Color(0xFFFFF7ED),
                      items: _examList
                          .map((e) => AppDropdownItem(
                                value: e.id,
                                label: e.name,
                              ))
                          .toList(),
                      onChanged: (val) => setState(() => _targetExam = val),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Data Format *', style: _labelStyle),
                    const SizedBox(height: 6),
                    AppDropdown<String>(
                      value: _selectedFormat,
                      focusedBorderColor: const Color(0xFFFF9500),
                      selectedItemColor: const Color(0xFFFF9500),
                      selectedItemBackgroundColor: const Color(0xFFFFF7ED),
                      items: const [
                        AppDropdownItem(
                          value: 'CSV',
                          label: 'CSV (Comma Separated)',
                          icon: Icons.description_outlined,
                        ),
                        AppDropdownItem(
                          value: 'Excel',
                          label: 'Excel / TSV (Tab Separated)',
                          icon: Icons.table_chart_outlined,
                        ),
                        AppDropdownItem(
                          value: 'JSON',
                          label: 'Structured JSON',
                          icon: Icons.data_object_rounded,
                        ),
                      ],
                      onChanged: (val) {
                        if (val != null) {
                          setState(() {
                            _selectedFormat = val;
                            _parsedTests.clear();
                            _parseError = null;
                          });
                        }
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Local File Upload Box
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: const Color(0xFFFFFBEB),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: const Color(0xFFFDE68A),
                width: 1.2,
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: const Color(0xFFFF9500).withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(9),
                  ),
                  alignment: Alignment.center,
                  child: const Icon(
                    Icons.upload_file_rounded,
                    color: Color(0xFFD97706),
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _uploadedFileName ?? 'Upload Dataset from Computer',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF0F172A),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        _uploadedFileName != null
                            ? 'Loaded into editor & parsed ($_selectedFormat)'
                            : 'Supports .csv, .tsv, .txt, or .json files',
                        style: const TextStyle(
                          fontSize: 11,
                          color: Color(0xFF64748B),
                        ),
                      ),
                    ],
                  ),
                ),
                if (_uploadedFileName != null) ...[
                  IconButton(
                    tooltip: 'Clear file',
                    icon: const Icon(Icons.close_rounded, size: 17, color: Color(0xFF64748B)),
                    onPressed: () {
                      setState(() {
                        _uploadedFileName = null;
                        _rawInputController.clear();
                        _parsedTests.clear();
                        _parseError = null;
                      });
                    },
                  ),
                ],
                const SizedBox(width: 6),
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFFF9500),
                    foregroundColor: Colors.white,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  onPressed: _isReadingFile ? null : _pickLocalFile,
                  icon: _isReadingFile
                      ? const SizedBox(
                          width: 14,
                          height: 14,
                          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                        )
                      : const Icon(Icons.folder_open_rounded, size: 15),
                  label: Text(
                    _uploadedFileName != null ? 'Change File' : 'Browse File',
                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Raw Input Area
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Raw Dataset / Paste Content', style: _labelStyle),
              TextButton.icon(
                icon: const Icon(Icons.code_rounded, size: 14),
                label: const Text('Insert Format Example', style: TextStyle(fontSize: 11)),
                onPressed: _insertFormatExample,
              ),
            ],
          ),
          const SizedBox(height: 4),
          TextField(
            controller: _rawInputController,
            minLines: 7,
            maxLines: 14,
            style: const TextStyle(fontFamily: 'monospace', fontSize: 11.5, height: 1.4, color: Color(0xFF1E293B)),
            decoration: AppModalDialog.inputDecoration(
              'Paste CSV, Excel tab-separated, or JSON data here...\nRequired header columns (CSV/TSV): title,subject,topic,duration_minutes,total_questions,price_inr,status',
              focusColor: const Color(0xFFFF9500),
              isMultiline: true,
              contentPadding: const EdgeInsets.all(12),
            ),
          ),

          if (_parseError != null) ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFFFEF2F2),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: const Color(0xFFFECACA)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.error_outline_rounded, color: Color(0xFFEF4444), size: 16),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(_parseError!, style: const TextStyle(fontSize: 12, color: Color(0xFFB91C1C))),
                  ),
                ],
              ),
            ),
          ],

          // Preview table
          if (_parsedTests.isNotEmpty) ...[
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: const Color(0xFFCBD5E1)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Parsed Test Papers Preview (${_parsedTests.length})',
                        style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12.5, color: Color(0xFF334155)),
                      ),
                      const Text(
                        'Ready to import',
                        style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Color(0xFF10B981)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: _parsedTests.length,
                    separatorBuilder: (_, index) => const SizedBox(height: 6),
                    itemBuilder: (ctx, idx) {
                      final item = _parsedTests[idx];
                      return Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(color: const Color(0xFFE2E8F0)),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.check_circle_rounded, size: 16, color: Color(0xFF10B981)),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                item.title,
                                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF1E293B)),
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF1F5F9),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                '${item.durationMinutes}m • ${item.totalQuestions} MCQs',
                                style: const TextStyle(fontSize: 10, color: Color(0xFF64748B), fontWeight: FontWeight.w500),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  static const TextStyle _labelStyle = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w600,
    color: Color(0xFF334155),
  );
}
