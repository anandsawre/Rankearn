import 'package:flutter/material.dart';
import 'package:design_system/design_system.dart';
import 'package:data_layer/data_layer.dart';

/// Dedicated Screen displaying the full list of test papers for a chosen mode
/// (e.g. Mock Tests, Sectional Tests, Previous Year Papers) where the user can attempt them.
class TestPapersListScreen extends StatefulWidget {
  final ExamCategoryModel exam;
  final String modeKey; // 'mock' | 'sectional' | 'previous-year' | 'daily' | 'my-tests' | 'all'
  final String modeTitle;
  final String modeSubtitle;
  final IconData modeIcon;
  final Color accentColor;
  final List<TestModel> tests;
  final List<CategoryModel> allCategories;
  final int userCoins;
  final void Function(TestModel test) onStartTest;

  const TestPapersListScreen({
    super.key,
    required this.exam,
    required this.modeKey,
    required this.modeTitle,
    required this.modeSubtitle,
    required this.modeIcon,
    required this.accentColor,
    required this.tests,
    required this.allCategories,
    required this.userCoins,
    required this.onStartTest,
  });

  @override
  State<TestPapersListScreen> createState() => _TestPapersListScreenState();
}

class _TestPapersListScreenState extends State<TestPapersListScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  String? _selectedSubject;
  CategoryModel? _selectedCategory;
  String? _selectedTopic;

  List<
    ({String title, String questionCount, IconData icon, Color color, Color bg})
  > _subjects = [];

  @override
  void initState() {
    super.initState();
    if (widget.modeKey == 'sectional' || widget.modeKey == 'all') {
      _loadExamSubjects();
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _loadExamSubjects() {
    final examId = widget.exam.id.toLowerCase();
    final filtered = widget.allCategories.where((c) {
      if (examId == 'all') return true;
      return c.examCategoryId != null &&
          c.examCategoryId!.toLowerCase() == examId;
    }).toList();

    _subjects = filtered.map((c) {
      final accent = _resolveCategoryColor(c.iconColor);
      final countText = c.totalQuestions > 0
          ? '${c.totalQuestions}+ Qs'
          : (c.topics.isNotEmpty
                ? '${c.topics.length} Chapters'
                : 'Practice Qs');
      return (
        title: c.name,
        questionCount: countText,
        icon: _resolveCategoryIcon(c.iconName),
        color: accent,
        bg: accent.withAlpha(25),
      );
    }).toList();
  }

  IconData _resolveCategoryIcon(String iconName) {
    switch (iconName.toLowerCase()) {
      case 'science':
        return Icons.science_rounded;
      case 'calculate':
        return Icons.calculate_rounded;
      case 'psychology':
        return Icons.psychology_rounded;
      case 'menu_book':
        return Icons.menu_book_rounded;
      case 'newspaper':
        return Icons.newspaper_rounded;
      case 'biotech':
        return Icons.biotech_rounded;
      case 'eco':
        return Icons.eco_rounded;
      case 'school':
        return Icons.school_rounded;
      default:
        return Icons.folder_rounded;
    }
  }

  Color _resolveCategoryColor(
    String hex, [
    Color fallback = const Color(0xFF2587F8),
  ]) {
    try {
      final clean = hex.replaceAll('#', '').trim();
      if (clean.length == 6) {
        return Color(int.parse('FF$clean', radix: 16));
      }
      return fallback;
    } catch (_) {
      return fallback;
    }
  }

  List<TestModel> get _filteredTests {
    return widget.tests.where((test) {
      // 1. Search Query
      if (_searchQuery.isNotEmpty &&
          !test.title.toLowerCase().contains(_searchQuery.toLowerCase())) {
        return false;
      }

      // 2. Subject filter (if sectional mode)
      if (_selectedCategory != null) {
        final catName = _selectedCategory!.name.toLowerCase();
        final catId = _selectedCategory!.id.toLowerCase();
        final matchesCat =
            (test.categoryId != null &&
                (test.categoryId!.toLowerCase() == catId ||
                    test.categoryId!.toLowerCase() == catName ||
                    test.categoryId!.toLowerCase().contains(catName) ||
                    catName.contains(test.categoryId!.toLowerCase()))) ||
            test.title.toLowerCase().contains(catName);
        if (!matchesCat) return false;
      } else if (_selectedSubject != null && _selectedSubject != 'All') {
        final subName = _selectedSubject!.replaceAll('\n', ' ').toLowerCase();
        if (!test.title.toLowerCase().contains(subName) &&
            (test.categoryId == null ||
                (!test.categoryId!.toLowerCase().contains(subName) &&
                    !subName.contains(test.categoryId!.toLowerCase())))) {
          return false;
        }
      }

      // 3. Topic filter
      if (_selectedTopic != null && _selectedTopic != 'All') {
        final topicQuery = _selectedTopic!.toLowerCase();
        if (!test.title.toLowerCase().contains(topicQuery) &&
            (test.categoryId == null ||
                !test.categoryId!.toLowerCase().contains(topicQuery))) {
          return false;
        }
      }

      return true;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final list = _filteredTests;

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        titleSpacing: 0,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_rounded,
            color: Color(0xFF1E293B),
            size: 22,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              widget.exam.name,
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w900,
                color: Color(0xFF0F172A),
                letterSpacing: 0.2,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 1),
            Text(
              '${widget.modeTitle} • ${list.length} Tests',
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
                color: widget.accentColor,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
        actions: [
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Container(
              margin: const EdgeInsets.only(right: 14),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFFFFFBEB), Color(0xFFFEF3C7)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: const Color(0xFFFDE68A), width: 1.2),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x10F59E0B),
                    blurRadius: 6,
                    offset: Offset(0, 2),
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 17,
                    height: 17,
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Color(0xFFFBBF24), Color(0xFFF59E0B)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      shape: BoxShape.circle,
                    ),
                    child: const Center(
                      child: Text(
                        '₹',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 10.5,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 5),
                  Text(
                    '${widget.userCoins}',
                    style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w900,
                      color: Color(0xFFD97706),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1.2),
          child: Container(color: const Color(0xFFF1F5F9), height: 1.2),
        ),
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isMobile = constraints.maxWidth < 600;

          return SizedBox(
            width: double.infinity,
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(
                parent: BouncingScrollPhysics(),
              ),
              padding: EdgeInsets.symmetric(
                horizontal: isMobile ? 14 : 24,
                vertical: 16,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Glossy Search Bar + Subject Filter Dropdown (side by side)
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final showSubjectFilter =
                          (widget.modeKey == 'sectional' ||
                              widget.modeKey == 'all') &&
                          _subjects.isNotEmpty;
                      final isNarrow = constraints.maxWidth < 460;

                      final searchBox = Container(
                        height: 48,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              Color(0xFFFFFFFF),
                              Color(0xFFF8FAFF),
                              Color(0xFFEEF4FF),
                            ],
                          ),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: _searchQuery.isNotEmpty
                                ? widget.accentColor.withValues(alpha: 0.72)
                                : Colors.white,
                            width: 1.6,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: _searchQuery.isNotEmpty
                                  ? widget.accentColor.withValues(alpha: 0.18)
                                  : const Color(0x181E293B),
                              blurRadius: 12,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Row(
                          children: [
                            // 3D Glossy Search Icon Pod
                            Padding(
                              padding: const EdgeInsets.only(left: 8, right: 8),
                              child: GlossyIconPod(
                                icon: Icons.search_rounded,
                                gradient: AppGlossyGradients.glossyFromColor(
                                  widget.accentColor,
                                ),
                                color: widget.accentColor,
                                size: 32,
                                iconSize: 17,
                                radius: 10,
                              ),
                            ),

                            // Search Text Input
                            Expanded(
                              child: TextField(
                                controller: _searchController,
                                onChanged: (val) =>
                                    setState(() => _searchQuery = val.trim()),
                                style: const TextStyle(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w600,
                                  color: AppGlossyColors.navyHeading,
                                ),
                                decoration: InputDecoration(
                                  isDense: true,
                                  hintText: isNarrow
                                      ? 'Search papers...'
                                      : 'Search test papers by title, topic...',
                                  hintStyle: const TextStyle(
                                    fontSize: 13,
                                    color: Color(0xFF94A3B8),
                                    fontWeight: FontWeight.w500,
                                  ),
                                  border: InputBorder.none,
                                  enabledBorder: InputBorder.none,
                                  focusedBorder: InputBorder.none,
                                  contentPadding: const EdgeInsets.symmetric(
                                    vertical: 12,
                                  ),
                                ),
                              ),
                            ),

                            // Clear Button
                            if (_searchQuery.isNotEmpty)
                              IconButton(
                                splashRadius: 18,
                                icon: const Icon(
                                  Icons.cancel_rounded,
                                  color: Color(0xFF94A3B8),
                                  size: 18,
                                ),
                                onPressed: () {
                                  _searchController.clear();
                                  setState(() => _searchQuery = '');
                                },
                              ),
                          ],
                        ),
                      );

                      if (!showSubjectFilter) return searchBox;

                      return Row(
                        children: [
                          Expanded(child: searchBox),
                          const SizedBox(width: 10),
                          _buildSubjectDropdown(isNarrow: isNarrow),
                        ],
                      );
                    },
                  ),
                  const SizedBox(height: 18),

                  // Header Row with count
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Available Papers (${list.length})',
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w900,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      if (_searchQuery.isNotEmpty || _selectedSubject != null)
                        TextButton.icon(
                          onPressed: () {
                            _searchController.clear();
                            setState(() {
                              _searchQuery = '';
                              _selectedSubject = null;
                              _selectedCategory = null;
                              _selectedTopic = null;
                            });
                          },
                          icon: const Icon(Icons.clear_rounded, size: 14),
                          label: const Text('Reset Filter', style: TextStyle(fontSize: 12)),
                        ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  // Test Cards List
                  if (list.isEmpty)
                    Center(
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(32),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: const Color(0xFFE2E8F0)),
                        ),
                        child: Column(
                          children: [
                            Icon(
                              Icons.menu_book_outlined,
                              size: 44,
                              color: Colors.grey.shade400,
                            ),
                            const SizedBox(height: 12),
                            Text(
                              'No tests available in ${widget.modeTitle} yet',
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w800,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 6),
                            const Text(
                              'New papers will be uploaded soon. Please check back later!',
                              style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
                            ),
                          ],
                        ),
                      ),
                    )
                  else
                    for (final test in list)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 14),
                        child: _buildAttemptTestCard(test, isMobile: isMobile),
                      ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  IconData _subjectIcon(String? title) {
    final s = (title ?? '').toLowerCase();
    if (s.contains('math')) return Icons.calculate_rounded;
    if (s.contains('phys')) return Icons.bolt_rounded;
    if (s.contains('chem')) return Icons.biotech_rounded;
    if (s.contains('bio')) return Icons.eco_rounded;
    if (s.contains('sci')) return Icons.science_rounded;
    if (s.contains('reason')) return Icons.psychology_rounded;
    if (s.contains('eng') || s.contains('hind')) return Icons.menu_book_rounded;
    if (s.contains('gk') || s.contains('affair') || s.contains('hist')) {
      return Icons.public_rounded;
    }
    return Icons.tune_rounded;
  }

  Widget _buildSubjectDropdown({required bool isNarrow}) {
    const allKey = '__all_subjects__';
    final dropdownItems = <AppDropdownItem<String>>[
      const AppDropdownItem<String>(
        value: allKey,
        label: 'All Subjects',
        icon: Icons.apps_rounded,
      ),
      for (final sub in _subjects)
        AppDropdownItem<String>(
          value: sub.title,
          label: sub.title,
          icon: _subjectIcon(sub.title),
        ),
    ];

    final effectiveValue =
        (_selectedSubject != null &&
                dropdownItems.any((i) => i.value == _selectedSubject))
            ? _selectedSubject!
            : allKey;

    return SizedBox(
      width: isNarrow ? 148 : 210,
      child: AppDropdown<String>(
        value: effectiveValue,
        hint: isNarrow ? 'Subject' : 'All Subjects',
        height: 48,
        borderRadius: BorderRadius.circular(16),
        fillColor: Colors.white,
        borderColor: _selectedSubject != null
            ? widget.accentColor.withValues(alpha: 0.72)
            : const Color(0xFFDCE5F5),
        focusedBorderColor: widget.accentColor,
        selectedItemColor: widget.accentColor,
        selectedItemBackgroundColor: widget.accentColor.withValues(alpha: 0.10),
        items: dropdownItems,
        onChanged: (value) {
          if (value == null) return;
          setState(() {
            if (value == allKey) {
              _selectedSubject = null;
              _selectedCategory = null;
              _selectedTopic = null;
            } else {
              _selectedSubject = value;
              _selectedCategory = widget.allCategories
                  .cast<CategoryModel?>()
                  .firstWhere(
                    (c) =>
                        c != null &&
                        c.name.toLowerCase() == value.toLowerCase(),
                    orElse: () => null,
                  );
              _selectedTopic = null;
            }
          });
        },
      ),
    );
  }

  Widget _buildAttemptTestCard(TestModel test, {required bool isMobile}) {
    final isFree = !test.isPremium && test.unlockPriceCoins <= 0;

    return TestPaperCard(
      title: test.title,
      testMode: test.testMode,
      categoryLabel: test.categoryId ?? widget.exam.name,
      totalQuestions: test.totalQuestions,
      durationMinutes: test.durationMinutes,
      negativeMarking: test.negativeMarking,
      isFree: isFree,
      unlockPriceCoins: test.unlockPriceCoins,
      onTap: () {
        if (!isFree) {
          _showPurchaseDialog(test);
        } else {
          widget.onStartTest(test);
        }
      },
    );
  }

  void _showPurchaseDialog(TestModel test) {
    AppBottomSheet.show(
      context: context,
      builder: (ctx) => AppBottomSheet(
        title: 'Unlock Test Series',
        subtitle: test.title,
        leadingIcon: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: const Color(0xFFFFFBEB),
            borderRadius: AppRadii.borderMd,
            border: Border.all(
              color: const Color(0xFFF59E0B).withValues(alpha: 0.25),
            ),
          ),
          child: const Icon(
            Icons.lock_open_rounded,
            color: Color(0xFFF59E0B),
            size: 20,
          ),
        ),
        showCloseButton: false,
        bottomAction: Row(
          children: [
            Expanded(
              child: AppButton(
                label: 'Cancel',
                variant: AppButtonVariant.outlined,
                fullWidth: true,
                foregroundColor: const Color(0xFF475569),
                borderColor: const Color(0xFFCBD5E1),
                borderRadius: AppRadii.borderMd,
                onPressed: () => Navigator.pop(ctx),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              flex: 2,
              child: AppButton(
                label: 'Unlock & Start',
                variant: AppButtonVariant.primary,
                fullWidth: true,
                backgroundColor: const Color(0xFFF59E0B),
                gradient: const LinearGradient(
                  colors: [Color(0xFFFBBF24), Color(0xFFD97706)],
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                ),
                foregroundColor: Colors.white,
                borderRadius: AppRadii.borderMd,
                onPressed: () {
                  Navigator.pop(ctx);
                  widget.onStartTest(test);
                },
              ),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: const Color(0xFFFFFBEB),
                borderRadius: AppRadii.borderMd,
                border: Border.all(color: const Color(0xFFFDE68A)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Price to Unlock:',
                    style: AppTypography.bodyMedium.copyWith(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    '${test.unlockPriceCoins} Coins',
                    style: AppTypography.titleMedium.copyWith(
                      fontWeight: FontWeight.w900,
                      color: const Color(0xFFD97706),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            Text(
              'Your current balance: ${widget.userCoins} Coins',
              style: AppTypography.bodySmall.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}



