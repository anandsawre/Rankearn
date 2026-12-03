import 'package:flutter/material.dart';
import 'package:data_layer/data_layer.dart';
import 'package:design_system/design_system.dart';
import 'exam_tests_screen.dart';

/// Dedicated Screen: Explore All Target Exams
/// Opened when student taps "All Exams" card or "View All Exams" from Test Series Tab.
/// Tapping any Exam Card opens the dedicated ExamTestsScreen (Mock, Sectional, PYQ, Daily Tests).
class AllExamsScreen extends StatefulWidget {
  final List<ExamCategoryModel> examCategories;
  final List<TestModel> allTests;
  final List<CategoryModel> allCategories;
  final int userCoins;
  final void Function(TestModel test) onStartTest;

  const AllExamsScreen({
    super.key,
    required this.examCategories,
    required this.allTests,
    required this.allCategories,
    required this.userCoins,
    required this.onStartTest,
  });

  @override
  State<AllExamsScreen> createState() => _AllExamsScreenState();
}

class _AllExamsScreenState extends State<AllExamsScreen> {
  String _searchQuery = '';
  String _selectedFilter = 'all';
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<ExamCategoryModel> get _filteredExams {
    return widget.examCategories.where((exam) {
      final nameLower = exam.name.toLowerCase();
      final idLower = exam.id.toLowerCase();
      final queryLower = _searchQuery.trim().toLowerCase();

      // Search match
      final matchesSearch = queryLower.isEmpty ||
          nameLower.contains(queryLower) ||
          idLower.contains(queryLower);

      if (!matchesSearch) return false;

      // Filter by exact DB exam category
      if (_selectedFilter == 'all') return true;
      return exam.id == _selectedFilter;
    }).toList();
  }

  void _openExam(ExamCategoryModel exam) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ExamTestsScreen(
          exam: exam,
          userCoins: widget.userCoins,
          onStartTest: widget.onStartTest,
          allTests: widget.allTests,
          allCategories: widget.allCategories,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filteredExams;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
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
          children: [
            const Text(
              'Target Exams',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w900,
                color: Color(0xFF0F172A),
                letterSpacing: 0.2,
              ),
            ),
            Text(
              '${widget.examCategories.length} Categories Available',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w500,
                color: Color(0xFF64748B),
              ),
            ),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerRight,
              child: Container(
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
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1.2),
          child: Container(color: const Color(0xFFF1F5F9), height: 1.2),
        ),
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isDesktop = constraints.maxWidth >= 960;
          final isTablet = constraints.maxWidth >= 600 && constraints.maxWidth < 960;

          return SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(
              parent: BouncingScrollPhysics(),
            ),
            padding: EdgeInsets.symmetric(
              horizontal: isDesktop ? AppSpacing.pagePaddingDesktop : AppSpacing.cardPadding,
              vertical: isDesktop ? AppSpacing.xl : AppSpacing.md,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top Search Bar + DB Exam Filter Dropdown
                _buildSearchAndFilterRow(isDesktop: isDesktop),
                const SizedBox(height: 20),

                // Results Counter & Header
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.explore_rounded,
                          color: AppColors.brandGreen,
                          size: 19,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Available Target Exams (${filtered.length})',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w900,
                            color: Color(0xFF0F172A),
                          ),
                        ),
                      ],
                    ),
                    if (_searchQuery.isNotEmpty || _selectedFilter != 'all')
                      TextButton.icon(
                        onPressed: () {
                          setState(() {
                            _searchQuery = '';
                            _selectedFilter = 'all';
                            _searchController.clear();
                          });
                        },
                        icon: const Icon(Icons.close_rounded, size: 14),
                        label: const Text('Reset'),
                        style: TextButton.styleFrom(
                          foregroundColor: const Color(0xFFEF4444),
                          textStyle: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 14),

                // Grid of Exam Cards
                if (filtered.isEmpty)
                  _buildEmptyState()
                else
                  _buildExamsGrid(
                    exams: filtered,
                    isDesktop: isDesktop,
                    isTablet: isTablet,
                  ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildSearchAndFilterRow({required bool isDesktop}) {
    final dropdownItems = <AppDropdownItem<String>>[
      const AppDropdownItem<String>(
        value: 'all',
        label: 'All Exams',
        icon: Icons.layers_rounded,
      ),
      ...widget.examCategories.map(
        (exam) => AppDropdownItem<String>(
          value: exam.id,
          label: exam.name,
          icon: ExamCategoryCard.resolveIcon(exam.name, exam.id),
        ),
      ),
    ];

    final effectiveSelected = dropdownItems.any((i) => i.value == _selectedFilter)
        ? _selectedFilter
        : 'all';

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(child: _buildSearchBar()),
        const SizedBox(width: 10),
        SizedBox(
          width: isDesktop ? 220 : 148,
          child: AppDropdown<String>(
            value: effectiveSelected,
            hint: 'All Exams',
            items: dropdownItems,
            onChanged: (val) {
              if (val != null) {
                setState(() => _selectedFilter = val);
              }
            },
          ),
        ),
      ],
    );
  }

  Widget _buildSearchBar() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x080F172A),
            blurRadius: 10,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: TextField(
        controller: _searchController,
        onChanged: (val) => setState(() => _searchQuery = val),
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: Color(0xFF0F172A),
        ),
        decoration: InputDecoration(
          hintText: 'Search exams (e.g. Railway, BPSC, SSC, Banking)...',
          hintStyle: const TextStyle(
            fontSize: 13.5,
            fontWeight: FontWeight.w500,
            color: Color(0xFF94A3B8),
          ),
          prefixIcon: const Icon(
            Icons.search_rounded,
            color: Color(0xFF64748B),
            size: 20,
          ),
          suffixIcon: _searchQuery.isNotEmpty
              ? IconButton(
                  icon: const Icon(Icons.cancel_rounded, size: 18, color: Color(0xFF94A3B8)),
                  onPressed: () {
                    setState(() {
                      _searchQuery = '';
                      _searchController.clear();
                    });
                  },
                )
              : null,
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        ),
      ),
    );
  }

  Widget _buildExamsGrid({
    required List<ExamCategoryModel> exams,
    required bool isDesktop,
    required bool isTablet,
  }) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final columns = width >= 1050 ? 4 : (width >= 640 ? 2 : 1);
        final spacing = width >= 600 ? 14.0 : 12.0;
        final cardWidth = (width - spacing * (columns - 1)) / columns;

        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: List.generate(exams.length, (index) {
            final exam = exams[index];
            final examQuery = exam.id.toLowerCase();
            final matchingTests = widget.allTests.where((t) {
              if (examQuery == 'all') return true;
              final matchesExamId = t.examCategoryId != null &&
                  (t.examCategoryId!.toLowerCase() == examQuery ||
                      t.examCategoryId!.toLowerCase().contains(examQuery) ||
                      examQuery.contains(t.examCategoryId!.toLowerCase()));
              final matchesTitle = t.title.toLowerCase().contains(examQuery);
              final matchesCategory = t.categoryId != null &&
                  t.categoryId!.toLowerCase().contains(examQuery);

              final testCat = widget.allCategories.cast<CategoryModel?>().firstWhere(
                (c) =>
                    c != null &&
                    (c.id == t.categoryId ||
                        c.name.toLowerCase() == t.categoryId?.toLowerCase()),
                orElse: () => null,
              );
              final matchesExamCat = testCat != null &&
                  testCat.examCategoryId != null &&
                  testCat.examCategoryId!.toLowerCase() == examQuery;

              return matchesExamId ||
                  matchesTitle ||
                  matchesCategory ||
                  matchesExamCat;
            }).toList();

            final displayMocks =
                matchingTests.where((t) => t.testMode == 'mock').length;
            final displaySec = matchingTests
                .where((t) =>
                    t.testMode == 'chapter' ||
                    t.testMode == 'topic' ||
                    t.testMode == 'sectional')
                .length;
            final displayTests = matchingTests.length;

            return ExamCategoryCard(
              index: index + 1,
              id: exam.id,
              name: exam.name,
              width: cardWidth,
              badgeText: displayMocks > 0 || displaySec > 0
                  ? '$displayMocks Mock • $displaySec Sec'
                  : (displayTests > 0 ? '$displayTests Tests' : 'Exam Series'),
              stats: [
                ExamStatItem(
                  icon: Icons.assignment_turned_in_rounded,
                  iconColor: ExamCategoryPalette.forIndex(index + 1).accent,
                  value: '$displayTests',
                  label: 'Tests',
                ),
                ExamStatItem(
                  icon: Icons.track_changes_rounded,
                  iconColor: const Color(0xFFEF4444),
                  value: '$displayMocks',
                  label: 'Mocks',
                ),
                ExamStatItem(
                  icon: Icons.bar_chart_rounded,
                  iconColor: const Color(0xFF16A34A),
                  value: '$displaySec',
                  label: 'Sectional',
                ),
              ],
              features: const [
                ExamFeatureTile(
                  icon: Icons.computer_rounded,
                  iconColor: Color(0xFF2563EB),
                  bgColor: Color(0xFFEFF6FF),
                  label: 'Mock\nTest',
                ),
                ExamFeatureTile(
                  icon: Icons.layers_rounded,
                  iconColor: Color(0xFF7C3AED),
                  bgColor: Color(0xFFF5F3FF),
                  label: 'Previous\nYear Paper',
                ),
                ExamFeatureTile(
                  icon: Icons.menu_book_rounded,
                  iconColor: Color(0xFF16A34A),
                  bgColor: Color(0xFFF0FDF4),
                  label: 'Topic Wise\nPractice',
                ),
                ExamFeatureTile(
                  icon: Icons.bar_chart_rounded,
                  iconColor: Color(0xFFEC4899),
                  bgColor: Color(0xFFFDF2F8),
                  label: 'Performance\nAnalysis',
                ),
              ],
              onTap: () => _openExam(exam),
            );
          }),
        );
      },
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: const BoxDecoration(
                color: Color(0xFFF1F5F9),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.search_off_rounded,
                size: 36,
                color: Color(0xFF94A3B8),
              ),
            ),
            const SizedBox(height: 14),
            Text(
              _searchQuery.isNotEmpty
                  ? 'No target exams matching "$_searchQuery"'
                  : 'No exams found in this category',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 14.5,
                fontWeight: FontWeight.w700,
                color: Color(0xFF475569),
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Try searching for Railway, BPSC, SSC or Banking',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12,
                color: Color(0xFF94A3B8),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
