import 'package:flutter/material.dart';
import 'package:design_system/design_system.dart';
import 'package:data_layer/data_layer.dart'
    hide WheelRewardType, WheelCampaignStatus, WheelRewardSegment;
import 'models/lucky_wheel_item.dart';
import 'widgets/lucky_wheel_hero_card.dart';
import 'widgets/lucky_wheel_quick_actions.dart';
import 'widgets/lucky_wheel_metrics_row.dart';
import 'widgets/lucky_wheel_table_card.dart';
import 'widgets/wheel_reward_donut_card.dart';
import 'widgets/spins_trend_bar_card.dart';
import 'widgets/lucky_wheel_recent_activity_card.dart';
import 'dialogs/create_campaign_dialog.dart';
import 'dialogs/set_rewards_dialog.dart';
import 'dialogs/manage_campaigns_dialog.dart';
import 'dialogs/spin_history_dialog.dart';
import 'dialogs/send_wheel_notification_dialog.dart';
import 'dialogs/export_wheel_reports_dialog.dart';

class LuckyWheelTab extends StatefulWidget {
  final VoidCallback? onGoToUsers;
  final VoidCallback? onGoToFinance;

  const LuckyWheelTab({
    super.key,
    this.onGoToUsers,
    this.onGoToFinance,
  });

  @override
  State<LuckyWheelTab> createState() => _LuckyWheelTabState();
}

class _LuckyWheelTabState extends State<LuckyWheelTab> {
  List<LuckyWheelCampaignItem> _allCampaigns = [];
  List<Map<String, dynamic>>? _spinHistory;
  List<Map<String, dynamic>> get _spins => _spinHistory ?? const [];
  bool _isLoading = true;
  String _searchQuery = '';
  String _selectedStatus = 'All Status';
  String _selectedRewardType = 'All Reward Types';
  DateTimeRange? _selectedDateRange;
  int _currentPage = 1;
  int _rowsPerPage = 10;

  @override
  void initState() {
    super.initState();
    _fetchSupabaseCampaigns();
  }

  Future<void> _fetchSupabaseCampaigns() async {
    setState(() => _isLoading = true);
    try {
      final repo = LuckyWheelRepository();
      final results = await Future.wait([
        repo.getAllCampaigns(),
        repo.getSpinHistory(limit: 500),
      ]);
      final campRes = results[0] as Result<List<LuckyWheelCampaignModel>>;
      final spinRes = results[1] as Result<List<Map<String, dynamic>>>;

      if (!mounted) return;
      setState(() {
        if (campRes.isSuccess && campRes.dataOrNull != null) {
          _allCampaigns = campRes.dataOrNull!
              .map((m) => LuckyWheelCampaignItem(
                    id: m.id,
                    rowNumber: m.rowNumber,
                    title: m.title,
                    subtitle: m.subtitle,
                    rewardType: m.rewardType,
                    startDate: m.startDate,
                    endDate: m.endDate,
                    totalSpins: m.totalSpins,
                    participants: m.participants,
                    status: m.status,
                    createdBy: m.createdBy,
                    spinCost: m.spinCost,
                    dailyLimit: m.dailyLimit,
                    campaignLimit: m.campaignLimit,
                    slices: m.slices,
                  ))
              .toList();
        }
        if (spinRes.isSuccess && spinRes.dataOrNull != null) {
          _spinHistory = spinRes.dataOrNull!;
        }
      });
    } catch (e) {
      debugPrint('Supabase fetch error: $e');
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  List<LuckyWheelCampaignItem> get _filteredItems {
    return _allCampaigns.where((item) {
      if (_searchQuery.isNotEmpty) {
        final q = _searchQuery.toLowerCase();
        final match = item.title.toLowerCase().contains(q) ||
            item.subtitle.toLowerCase().contains(q) ||
            item.rewardType.label.toLowerCase().contains(q);
        if (!match) return false;
      }
      if (_selectedStatus != 'All Status' &&
          item.status.label.toLowerCase() != _selectedStatus.toLowerCase()) {
        return false;
      }
      if (_selectedRewardType != 'All Reward Types' &&
          item.rewardType.label.toLowerCase() != _selectedRewardType.toLowerCase()) {
        return false;
      }
      if (_selectedDateRange != null) {
        if (item.startDate.isBefore(_selectedDateRange!.start) ||
            item.startDate.isAfter(_selectedDateRange!.end.add(const Duration(days: 1)))) {
          return false;
        }
      }
      return true;
    }).toList();
  }

  void _openCreateDialog([LuckyWheelCampaignItem? editItem]) {
    AppModalDialog.show(
      context: context,
      builder: (ctx) => CreateLuckyWheelDialog(
        editItem: editItem,
        onCampaignCreated: (newCamp) async {
          setState(() {
            if (editItem != null) {
              final idx = _allCampaigns.indexWhere((c) => c.id == editItem.id);
              if (idx != -1) _allCampaigns[idx] = newCamp;
            } else {
              _allCampaigns.insert(0, newCamp);
            }
          });

          // Sync to database
          await LuckyWheelRepository().upsertCampaign(
            LuckyWheelCampaignModel(
              id: newCamp.id,
              title: newCamp.title,
              subtitle: newCamp.subtitle,
              rewardType: newCamp.rewardType,
              startDate: newCamp.startDate,
              endDate: newCamp.endDate,
              totalSpins: newCamp.totalSpins,
              participants: newCamp.participants,
              status: newCamp.status,
              createdBy: newCamp.createdBy,
              spinCost: newCamp.spinCost,
              dailyLimit: newCamp.dailyLimit,
              campaignLimit: newCamp.campaignLimit,
              slices: newCamp.slices,
            ),
          );
        },
      ),
    );
  }

  void _openSetRewardsDialog() {
    if (_allCampaigns.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No campaigns found. Please create a campaign first.')),
      );
      return;
    }
    final active = _allCampaigns.firstWhere(
      (c) => c.status == WheelCampaignStatus.active,
      orElse: () => _allCampaigns.first,
    );

    AppModalDialog.show(
      context: context,
      builder: (ctx) => SetRewardsDialog(
        initialSlices: active.slices.isNotEmpty ? active.slices : null,
        initialDailyLimit: active.dailyLimit,
        onSave: (newSlices, newDailyLimit) async {
          await LuckyWheelRepository().saveCampaignSlices(
            campaignId: active.id,
            slices: newSlices,
          );
          await LuckyWheelRepository().updateCampaignDailyLimit(
            campaignId: active.id,
            dailyLimit: newDailyLimit,
          );
          if (mounted) {
            setState(() {
              final idx = _allCampaigns.indexWhere((c) => c.id == active.id);
              if (idx != -1) {
                _allCampaigns[idx] = _allCampaigns[idx].copyWith(
                  slices: newSlices,
                  dailyLimit: newDailyLimit,
                );
              }
            });
          }
        },
      ),
    );
  }

  void _openManageCampaignsDialog() {
    AppModalDialog.show(
      context: context,
      builder: (ctx) => ManageCampaignsDialog(
        campaigns: _allCampaigns,
        onToggleStatus: (updated) async {
          setState(() {
            final idx = _allCampaigns.indexWhere((c) => c.id == updated.id);
            if (idx != -1) _allCampaigns[idx] = updated;
          });
          await LuckyWheelRepository().upsertCampaign(
            LuckyWheelCampaignModel(
              id: updated.id,
              rowNumber: updated.rowNumber,
              title: updated.title,
              subtitle: updated.subtitle,
              rewardType: updated.rewardType,
              startDate: updated.startDate,
              endDate: updated.endDate,
              totalSpins: updated.totalSpins,
              participants: updated.participants,
              status: updated.status,
              createdBy: updated.createdBy,
              spinCost: updated.spinCost,
              dailyLimit: updated.dailyLimit,
              campaignLimit: updated.campaignLimit,
              slices: updated.slices,
            ),
          );
        },
      ),
    );
  }

  void _openSpinHistoryDialog([String? campaignId]) {
    AppModalDialog.show(
      context: context,
      builder: (ctx) => SpinHistoryDialog(
        campaignId: campaignId,
        campaigns: _allCampaigns,
      ),
    );
  }

  void _openNotificationDialog() {
    AppModalDialog.show(
      context: context,
      builder: (ctx) => const SendWheelNotificationDialog(),
    );
  }

  void _openExportDialog() {
    AppModalDialog.show(
      context: context,
      builder: (ctx) => ExportWheelReportsDialog(
        campaigns: _allCampaigns,
        spinHistory: _spins,
      ),
    );
  }

  Future<void> _deleteCampaign(LuckyWheelCampaignItem item) async {
    setState(() {
      _allCampaigns.removeWhere((c) => c.id == item.id);
    });
    final res = await LuckyWheelRepository().deleteCampaign(item.id);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          res.isSuccess
              ? 'Campaign "${item.title}" deleted from database'
              : 'Delete failed: ${res.errorOrNull ?? 'Unknown error'}',
        ),
        backgroundColor: res.isSuccess ? const Color(0xFF10B981) : const Color(0xFFEF4444),
      ),
    );
  }

  Future<void> _duplicateCampaign(LuckyWheelCampaignItem item) async {
    final duplicated = LuckyWheelCampaignItem(
      id: 'wheel-camp-${DateTime.now().millisecondsSinceEpoch}',
      rowNumber: 1,
      title: '${item.title} (Copy)',
      subtitle: item.subtitle,
      rewardType: item.rewardType,
      startDate: item.startDate,
      endDate: item.endDate,
      totalSpins: 0,
      participants: 0,
      status: WheelCampaignStatus.paused,
      createdBy: item.createdBy,
      spinCost: item.spinCost,
      dailyLimit: item.dailyLimit,
      campaignLimit: item.campaignLimit,
      slices: item.slices,
    );
    setState(() {
      _allCampaigns.insert(0, duplicated);
    });
    await LuckyWheelRepository().upsertCampaign(
      LuckyWheelCampaignModel(
        id: duplicated.id,
        rowNumber: duplicated.rowNumber,
        title: duplicated.title,
        subtitle: duplicated.subtitle,
        rewardType: duplicated.rewardType,
        startDate: duplicated.startDate,
        endDate: duplicated.endDate,
        totalSpins: duplicated.totalSpins,
        participants: duplicated.participants,
        status: duplicated.status,
        createdBy: duplicated.createdBy,
        spinCost: duplicated.spinCost,
        dailyLimit: duplicated.dailyLimit,
        campaignLimit: duplicated.campaignLimit,
        slices: duplicated.slices,
      ),
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Duplicated "${item.title}"')),
    );
  }

  Future<void> _togglePauseCampaign(LuckyWheelCampaignItem item) async {
    final updatedStatus = item.status == WheelCampaignStatus.paused
        ? WheelCampaignStatus.active
        : WheelCampaignStatus.paused;
    final updated = item.copyWith(status: updatedStatus);
    setState(() {
      final idx = _allCampaigns.indexWhere((c) => c.id == item.id);
      if (idx != -1) {
        _allCampaigns[idx] = updated;
      }
    });
    await LuckyWheelRepository().upsertCampaign(
      LuckyWheelCampaignModel(
        id: updated.id,
        rowNumber: updated.rowNumber,
        title: updated.title,
        subtitle: updated.subtitle,
        rewardType: updated.rewardType,
        startDate: updated.startDate,
        endDate: updated.endDate,
        totalSpins: updated.totalSpins,
        participants: updated.participants,
        status: updated.status,
        createdBy: updated.createdBy,
        spinCost: updated.spinCost,
        dailyLimit: updated.dailyLimit,
        campaignLimit: updated.campaignLimit,
        slices: updated.slices,
      ),
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          updatedStatus == WheelCampaignStatus.paused
              ? 'Paused "${item.title}"'
              : 'Resumed "${item.title}"',
        ),
      ),
    );
  }

  List<WheelRewardDistributionItem> _buildRewardDistribution() {
    final counts = <String, int>{};
    if (_spins.isNotEmpty) {
      for (final s in _spins) {
        final raw = s['reward_type']?.toString().trim() ?? 'coins';
        final label = raw.isEmpty ? 'Coins' : '${raw[0].toUpperCase()}${raw.substring(1)}';
        counts[label] = (counts[label] ?? 0) + 1;
      }
    } else {
      for (final c in _allCampaigns) {
        final label = c.rewardType.label;
        counts[label] = (counts[label] ?? 0) + 1;
      }
    }
    if (counts.isEmpty) return const [];
    final total = counts.values.fold<int>(0, (a, b) => a + b);
    const palette = [
      Color(0xFF2587F8),
      Color(0xFF6B4EFF),
      Color(0xFF10B981),
      Color(0xFFF59E0B),
      Color(0xFFF04483),
    ];
    int idx = 0;
    return counts.entries.map((e) {
      final pct = total > 0 ? ((e.value / total) * 100).round() : 0;
      final color = palette[idx % palette.length];
      idx++;
      return WheelRewardDistributionItem(
        label: e.key,
        count: e.value,
        percentage: pct,
        color: color,
      );
    }).toList();
  }

  List<WheelSpinsTrendDay> _buildSpinsTrend() {
    if (_spins.isEmpty) return const [];
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    final now = DateTime.now();
    final counts = <int>[];
    final labels = <String>[];
    for (int i = 6; i >= 0; i--) {
      final day = DateTime(now.year, now.month, now.day).subtract(Duration(days: i));
      final nextDay = day.add(const Duration(days: 1));
      int c = 0;
      for (final s in _spins) {
        final dt = DateTime.tryParse(s['created_at']?.toString() ?? '')?.toLocal();
        if (dt != null && !dt.isBefore(day) && dt.isBefore(nextDay)) {
          c++;
        }
      }
      counts.add(c);
      labels.add('${months[day.month - 1]} ${day.day}');
    }
    final maxCount = counts.fold<int>(0, (m, v) => v > m ? v : m);
    if (maxCount == 0) return const [];
    return List.generate(7, (i) {
      return WheelSpinsTrendDay(
        dateLabel: labels[i],
        count: counts[i],
        heightRatio: (counts[i] / maxCount).clamp(0.05, 1.0),
      );
    });
  }

  List<WheelActivityItem> _buildRecentActivities() {
    final items = <WheelActivityItem>[];
    final campNames = {for (final c in _allCampaigns) c.id: c.title};
    for (final s in _spins.take(4)) {
      final label = s['reward_label']?.toString() ?? 'Reward';
      final campTitle = campNames[s['campaign_id']?.toString() ?? ''] ?? 'Lucky Wheel';
      final dt = DateTime.tryParse(s['created_at']?.toString() ?? '')?.toLocal();
      items.add(WheelActivityItem(
        id: s['id']?.toString() ?? '',
        title: 'Won $label in $campTitle',
        timeAgo: _formatTimeAgo(dt),
        icon: Icons.rotate_right_rounded,
        iconColor: const Color(0xFF10B981),
        iconBgColor: const Color(0xFFDCFCE7),
      ));
    }
    if (items.isEmpty) {
      for (final c in _allCampaigns.take(4)) {
        items.add(WheelActivityItem(
          id: c.id,
          title: '${c.status.label}: ${c.title}',
          timeAgo: _formatTimeAgo(c.startDate.toLocal()),
          icon: Icons.emoji_events_rounded,
          iconColor: const Color(0xFF6B4EFF),
          iconBgColor: const Color(0xFFF3F0FF),
        ));
      }
    }
    return items;
  }

  String _formatTimeAgo(DateTime? dt) {
    if (dt == null) return 'Recent';
    final diff = DateTime.now().difference(dt);
    if (diff.isNegative) return 'Scheduled';
    if (diff.inDays > 0) return '${diff.inDays}d ago';
    if (diff.inHours > 0) return '${diff.inHours}h ago';
    if (diff.inMinutes > 0) return '${diff.inMinutes}m ago';
    return 'Just now';
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filteredItems;

    return LayoutBuilder(
      builder: (context, constraints) {
        final screenWidth = constraints.maxWidth;
        final isDesktop = screenWidth >= 1050;

        return SingleChildScrollView(
          padding: AppSpacing.pagePadding(context),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (_isLoading)
                const Padding(
                  padding: EdgeInsets.only(bottom: 12),
                  child: LinearProgressIndicator(
                    minHeight: 3,
                    backgroundColor: Color(0xFFF1F5F9),
                    color: Color(0xFF10B981),
                  ),
                ),

              // 1. Top Section: Hero Banner + Quick Actions
              if (isDesktop) ...[
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Expanded(
                      flex: 7,
                      child: LuckyWheelHeroCard(),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      flex: 5,
                      child: LuckyWheelQuickActions(
                        onCreateLuckyWheel: () => _openCreateDialog(),
                        onSetRewards: _openSetRewardsDialog,
                        onManageCampaigns: _openManageCampaignsDialog,
                        onSpinHistory: _openSpinHistoryDialog,
                        onSendNotification: _openNotificationDialog,
                        onExportReports: _openExportDialog,
                      ),
                    ),
                  ],
                ),
              ] else ...[
                const LuckyWheelHeroCard(),
                const SizedBox(height: 12),
                LuckyWheelQuickActions(
                  onCreateLuckyWheel: () => _openCreateDialog(),
                  onSetRewards: _openSetRewardsDialog,
                  onManageCampaigns: _openManageCampaignsDialog,
                  onSpinHistory: _openSpinHistoryDialog,
                  onSendNotification: _openNotificationDialog,
                  onExportReports: _openExportDialog,
                ),
              ],
              const SizedBox(height: 14),

              // 2. Statistics Cards Row (5 Cards - 100% Real DB Data)
              Builder(
                builder: (context) {
                  final now = DateTime.now();
                  final monthStart = DateTime(now.year, now.month, 1);
                  final distinctUsers = _spins
                      .map((s) => s['user_id']?.toString() ?? '')
                      .where((id) => id.isNotEmpty)
                      .toSet()
                      .length;
                  final rewardsSum = _spins.fold<int>(
                    0,
                    (sum, s) => sum + ((s['reward_value'] as num?)?.toInt() ?? 0),
                  );
                  final monthSpins = _spins.where((s) {
                    final dt = DateTime.tryParse(s['created_at']?.toString() ?? '')?.toLocal();
                    return dt != null && !dt.isBefore(monthStart);
                  }).length;
                  final trend = _buildSpinsTrend();
                  final sparkline = trend.map((d) => (d.heightRatio * 100).clamp(5.0, 100.0)).toList();

                  return LuckyWheelMetricsRow(
                    totalCampaigns: _allCampaigns.length,
                    totalParticipants: distinctUsers > 0
                        ? distinctUsers
                        : _allCampaigns.fold<int>(0, (sum, c) => sum + c.participants),
                    totalRewardsGiven: rewardsSum,
                    activeCampaigns: _allCampaigns.where((c) => c.status == WheelCampaignStatus.active).length,
                    totalSpins: _spins.isNotEmpty
                        ? _spins.length
                        : _allCampaigns.fold<int>(0, (sum, c) => sum + c.totalSpins),
                    spinsThisMonth: monthSpins,
                    spinsSparkline: sparkline,
                  );
                },
              ),
              const SizedBox(height: 14),

              // 3. Main Section: Table (Left) + Analytics (Right)
              if (isDesktop) ...[
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Left Column: Table
                    Expanded(
                      child: LuckyWheelTableCard(
                        items: filtered,
                        totalCount: filtered.length,
                        currentPage: _currentPage,
                        rowsPerPage: _rowsPerPage,
                        searchQuery: _searchQuery,
                        selectedStatus: _selectedStatus,
                        selectedRewardType: _selectedRewardType,
                        dateRange: _selectedDateRange,
                        onSearchChanged: (q) => setState(() => _searchQuery = q),
                        onStatusChanged: (st) => setState(() => _selectedStatus = st),
                        onRewardTypeChanged: (rt) => setState(() => _selectedRewardType = rt),
                        onDateRangeChanged: (r) => setState(() => _selectedDateRange = r),
                        onPageChanged: (p) => setState(() => _currentPage = p),
                        onRowsPerPageChanged: (r) => setState(() => _rowsPerPage = r),
                        onViewCampaign: (item) => _openSpinHistoryDialog(item.id),
                        onAnalyticsCampaign: (item) => _openSpinHistoryDialog(item.id),
                        onEditCampaign: (item) => _openCreateDialog(item),
                        onDeleteCampaign: _deleteCampaign,
                        onDuplicateCampaign: _duplicateCampaign,
                        onTogglePauseCampaign: _togglePauseCampaign,
                        onFiltersTap: () {
                          setState(() {
                            _searchQuery = '';
                            _selectedStatus = 'All Status';
                            _selectedRewardType = 'All Reward Types';
                            _selectedDateRange = null;
                          });
                        },
                      ),
                    ),
                    const SizedBox(width: 14),

                    // Right Column: Analytics (Donut, Spins Trend, Recent Activity)
                    SizedBox(
                      width: 295,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          WheelRewardDonutCard(
                            totalCount: _allCampaigns.length,
                            items: _buildRewardDistribution(),
                            onViewAll: _openManageCampaignsDialog,
                          ),
                          const SizedBox(height: 12),
                          SpinsTrendBarCard(
                            data: _buildSpinsTrend(),
                            onViewAll: _openSpinHistoryDialog,
                          ),
                          const SizedBox(height: 12),
                          LuckyWheelRecentActivityCard(
                            activities: _buildRecentActivities(),
                            onViewAll: _openSpinHistoryDialog,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ] else ...[
                // Tablet/Mobile: Stacked layout
                LuckyWheelTableCard(
                  items: filtered,
                  totalCount: filtered.length,
                  currentPage: _currentPage,
                  rowsPerPage: _rowsPerPage,
                  searchQuery: _searchQuery,
                  selectedStatus: _selectedStatus,
                  selectedRewardType: _selectedRewardType,
                  dateRange: _selectedDateRange,
                  onSearchChanged: (q) => setState(() => _searchQuery = q),
                  onStatusChanged: (st) => setState(() => _selectedStatus = st),
                  onRewardTypeChanged: (rt) => setState(() => _selectedRewardType = rt),
                  onDateRangeChanged: (r) => setState(() => _selectedDateRange = r),
                  onPageChanged: (p) => setState(() => _currentPage = p),
                  onRowsPerPageChanged: (r) => setState(() => _rowsPerPage = r),
                  onViewCampaign: (item) => _openSpinHistoryDialog(item.id),
                  onAnalyticsCampaign: (item) => _openSpinHistoryDialog(item.id),
                  onEditCampaign: (item) => _openCreateDialog(item),
                  onDeleteCampaign: _deleteCampaign,
                  onDuplicateCampaign: _duplicateCampaign,
                  onTogglePauseCampaign: _togglePauseCampaign,
                ),
                const SizedBox(height: 14),
                WheelRewardDonutCard(
                  totalCount: _allCampaigns.length,
                  items: _buildRewardDistribution(),
                  onViewAll: _openManageCampaignsDialog,
                ),
                const SizedBox(height: 12),
                SpinsTrendBarCard(
                  data: _buildSpinsTrend(),
                  onViewAll: _openSpinHistoryDialog,
                ),
                const SizedBox(height: 12),
                LuckyWheelRecentActivityCard(
                  activities: _buildRecentActivities(),
                  onViewAll: _openSpinHistoryDialog,
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}
