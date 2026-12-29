import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:design_system/design_system.dart';
import 'package:data_layer/data_layer.dart';
import 'components/profile_hero_card.dart';
import 'components/profile_stats_grid.dart';
import 'components/profile_streak_banner.dart';
import 'components/profile_shortcuts_grid.dart';
import 'components/profile_premium_banner.dart';
import 'components/profile_settings_list.dart';
import 'components/avatar_adjust_modal.dart';
import 'components/profile_modals.dart';
import '../about/about_us_screen.dart';
import '../about/contact_us_screen.dart';
import '../about/privacy_policy_screen.dart';
import '../about/social_handles_screen.dart';
import '../about/terms_of_use_screen.dart';

/// Rankearn Profile Dashboard Tab
/// Full responsive architecture supporting both Mobile native app experience
/// and Desktop 1200px dashboard experience.
class ProfileScreen extends StatefulWidget {
  final UserProfile profile;
  final void Function(UserProfile updatedProfile) onUpdateProfile;
  final VoidCallback onLogout;
  final VoidCallback onOpenSupport;
  final VoidCallback onOpenFeedback;
  final void Function(UserNavTab tab)? onNavigateToTab;

  const ProfileScreen({
    super.key,
    required this.profile,
    required this.onUpdateProfile,
    required this.onLogout,
    required this.onOpenSupport,
    required this.onOpenFeedback,
    this.onNavigateToTab,
  });

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late UserProfile _currentProfile;
  Map<String, dynamic> _userStats = {};

  int get _realStreakDays => (_userStats['streakDays'] as num?)?.toInt() ?? 0;
  int get _realCompletedDays =>
      ((_userStats['testsAttempted'] as num?)?.toInt() ?? 0).clamp(0, 7);

  @override
  void initState() {
    super.initState();
    _currentProfile = widget.profile;
    _loadUserStats();
  }

  Future<void> _loadUserStats() async {
    try {
      final stats = await TestsRepository().getUserStats(_currentProfile.id);
      if (mounted) {
        setState(() => _userStats = stats);
      }
    } catch (_) {}
  }

  @override
  void didUpdateWidget(covariant ProfileScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.profile != oldWidget.profile) {
      _currentProfile = widget.profile;
    }
  }

  void _handleProfileUpdate(UserProfile updated) {
    setState(() => _currentProfile = updated);
    widget.onUpdateProfile(updated);
  }

  bool _isUploadingAvatar = false;

  Future<void> _uploadAdjustedAvatar(
    Uint8List bytes,
    AvatarCropSpec cropSpec,
  ) async {
    setState(() => _isUploadingAvatar = true);
    if (mounted) {
      AppToast.info(
        context,
        'Updating your profile photo...',
        duration: const Duration(seconds: 2),
      );
    }

    final res = await AuthRepository().uploadProfileAvatar(
      userId: _currentProfile.id,
      rawImageBytes: bytes,
      crop: cropSpec,
    );

    if (!mounted) return;
    setState(() => _isUploadingAvatar = false);

    switch (res) {
      case Success(data: final uploadRes):
        _handleProfileUpdate(uploadRes.profile);
        AppToast.success(context, 'Profile photo updated!');
      case Failure(message: final msg):
        AppToast.error(context, msg);
    }
  }

  Future<void> _pickAndUploadAvatar() async {
    if (_isUploadingAvatar) return;
    try {
      final files = await FilePicker.pickFiles(
        type: FileType.image,
      );
      if (files.isEmpty) return;

      final bytes = await files.first.xFile.readAsBytes();
      if (bytes.isEmpty) {
        if (!mounted) return;
        AppToast.error(context, 'Could not read selected image file.');
        return;
      }

      if (!mounted) return;
      final cropSpec = await AvatarAdjustModal.show(
        context: context,
        imageBytes: bytes,
      );
      if (cropSpec == null || !mounted) return;

      await _uploadAdjustedAvatar(bytes, cropSpec);
    } catch (e) {
      if (!mounted) return;
      setState(() => _isUploadingAvatar = false);
      AppToast.error(context, 'Upload failed: $e');
    }
  }

  Future<void> _adjustCurrentAvatar() async {
    if (_isUploadingAvatar) return;
    try {
      setState(() => _isUploadingAvatar = true);
      final res = await AuthRepository().downloadProfileAvatar(_currentProfile.id);
      if (!mounted) return;
      setState(() => _isUploadingAvatar = false);

      switch (res) {
        case Success(data: final bytes):
          final cropSpec = await AvatarAdjustModal.show(
            context: context,
            imageBytes: bytes,
          );
          if (cropSpec == null || !mounted) return;
          await _uploadAdjustedAvatar(bytes, cropSpec);
        case Failure(message: final msg):
          AppToast.error(context, msg);
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _isUploadingAvatar = false);
      AppToast.error(context, 'Could not load current photo: $e');
    }
  }

  Future<void> _resetAvatarToDefault() async {
    final updated = _currentProfile.copyWith(profilePhotoUrl: '');
    _handleProfileUpdate(updated);
    if (_currentProfile.id.isNotEmpty) {
      await AuthRepository().updateProfile(
        userId: _currentProfile.id,
        photoUrl: '',
      );
    }
  }

  // ---------------------------------------------------------------------------
  // INTERACTION HANDLERS
  // ---------------------------------------------------------------------------
  void _openEditProfile() {
    ProfileModals.showEditProfile(
      context: context,
      profile: _currentProfile,
      onSave: _handleProfileUpdate,
    );
  }

  void _openAvatarPicker() {
    AppBottomSheet.show(
      context: context,
      builder: (ctx) => AppBottomSheet(
        title: 'Change Profile Photo',
        subtitle: 'Personalize your Rankearn profile',
        leadingIcon: const GlossyIconPod(
          icon: Icons.camera_alt_rounded,
          gradient: AppGlossyGradients.purple,
          color: Color(0xFF7C3AED),
          size: 40,
          iconSize: 20,
          radius: 12,
        ),
        glossy: true,
        accentColor: const Color(0xFF7C3AED),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildSheetActionTile(
              icon: Icons.cloud_upload_rounded,
              color: const Color(0xFF2563EB),
              title: 'Upload Photo',
              subtitle: 'Choose a photo from your device',
              onTap: () {
                Navigator.pop(ctx);
                _pickAndUploadAvatar();
              },
            ),
            if ((_currentProfile.profilePhotoUrl ?? '').trim().startsWith('http')) ...[
              const SizedBox(height: 10),
              _buildSheetActionTile(
                icon: Icons.crop_rounded,
                color: const Color(0xFF059669),
                title: 'Adjust Current Photo',
                subtitle: 'Pan, zoom or rotate your uploaded avatar',
                onTap: () {
                  Navigator.pop(ctx);
                  _adjustCurrentAvatar();
                },
              ),
            ],
            const SizedBox(height: 10),
            _buildSheetActionTile(
              icon: Icons.face_rounded,
              color: const Color(0xFF7C3AED),
              title: 'Use Rankearn 3D Avatar (Default)',
              subtitle: 'Restore built-in student portrait',
              onTap: () {
                Navigator.pop(ctx);
                _resetAvatarToDefault();
              },
            ),
          ],
        ),
      ),
    );
  }

  void _openRoleSelector() {
    ProfileModals.showRoleSelector(
      context: context,
      profile: _currentProfile,
      onSave: _handleProfileUpdate,
    );
  }

  void _showRankDetails() {
    AppBottomSheet.show(
      context: context,
      builder: (ctx) => AppBottomSheet(
        title: 'All-India Rank #1256',
        subtitle: 'Top 5% of active test aspirants in India',
        leadingIcon: const GlossyIconPod(
          icon: Icons.military_tech_rounded,
          gradient: AppGlossyGradients.blue,
          color: Color(0xFF1D4ED8),
          size: 40,
          iconSize: 22,
          radius: 12,
        ),
        glossy: true,
        accentColor: const Color(0xFF2563EB),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const GlossyIconPod(
              icon: Icons.military_tech_rounded,
              gradient: AppGlossyGradients.blue,
              color: Color(0xFF1D4ED8),
              size: 62,
              iconSize: 34,
              circle: true,
              showShadow: true,
            ),
            const SizedBox(height: 12),
            Text(
              'Earn 744 more points to unlock Rank #1000 and enter the Elite League!',
              textAlign: TextAlign.center,
              style: AppTypography.bodyMedium.copyWith(
                color: AppGlossyColors.navyBody,
              ),
            ),
            const SizedBox(height: 18),
            _buildGlossySheetButton(
              label: 'Take Tests to Boost Rank',
              gradient: AppGlossyGradients.blue,
              glowColor: const Color(0xFF0677E8),
              onTap: () {
                Navigator.pop(ctx);
                widget.onNavigateToTab?.call(UserNavTab.tests);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showStreakDetails() {
    final days = _realStreakDays;
    AppBottomSheet.show(
      context: context,
      builder: (ctx) => AppBottomSheet(
        title: days > 0
            ? '$days ${days == 1 ? 'Day' : 'Days'} Active Streak!'
            : 'Start Your Streak Today!',
        subtitle: 'Practice consistently to unlock mega bonuses',
        leadingIcon: const GlossyIconPod(
          icon: Icons.local_fire_department_rounded,
          gradient: AppGlossyGradients.amber,
          color: Color(0xFFF97316),
          size: 40,
          iconSize: 22,
          radius: 12,
        ),
        glossy: true,
        accentColor: const Color(0xFFF97316),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const GlossyIconPod(
              icon: Icons.local_fire_department_rounded,
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFFFFB224), Color(0xFFF97316), Color(0xFFC2410C)],
              ),
              color: Color(0xFFF97316),
              size: 62,
              iconSize: 34,
              circle: true,
              showShadow: true,
            ),
            const SizedBox(height: 12),
            Text(
              days > 0
                  ? 'Keep it going! Practice every day to build a 7-day streak and earn bonus coins.'
                  : 'Complete today\'s quiz to start your daily learning streak and unlock bonus coins!',
              textAlign: TextAlign.center,
              style: AppTypography.bodyMedium.copyWith(
                color: AppGlossyColors.navyBody,
              ),
            ),
            const SizedBox(height: 18),
            _buildGlossySheetButton(
              label: 'Practice Today\'s Quiz',
              gradient: AppGlossyGradients.amber,
              glowColor: const Color(0xFFF57C08),
              textColor: const Color(0xFF4E2305),
              onTap: () {
                Navigator.pop(ctx);
                widget.onNavigateToTab?.call(UserNavTab.tests);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showProgress() {
    AppBottomSheet.show(
      context: context,
      builder: (ctx) => AppBottomSheet(
        title: 'My Learning Progress',
        subtitle: 'Your tests, accuracy & battle performance',
        leadingIcon: const GlossyIconPod(
          icon: Icons.insights_rounded,
          gradient: AppGlossyGradients.blue,
          color: AppColors.brandPrimary,
          size: 40,
          iconSize: 20,
          radius: 12,
        ),
        glossy: true,
        accentColor: AppColors.brandPrimary,
        showCloseButton: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildMetricTile(
              title: 'Tests Attempted',
              value: '28 Tests',
              icon: Icons.feed_rounded,
              color: const Color(0xFF10B981),
            ),
            _buildMetricTile(
              title: 'Average Accuracy',
              value: '78%',
              icon: Icons.track_changes_rounded,
              color: const Color(0xFFF43F5E),
            ),
            _buildMetricTile(
              title: '1v1 Battle Win Rate',
              value: '64%',
              icon: Icons.sports_kabaddi_rounded,
              color: const Color(0xFF0284C7),
            ),
            _buildMetricTile(
              title: 'Total Study Time',
              value: '34 Hours',
              icon: Icons.timer_rounded,
              color: const Color(0xFF8B5CF6),
            ),
          ],
        ),
      ),
    );
  }

  void _showAchievements() {
    final badges = [
      (
        'Quiz Master',
        'Scored 90%+ in 5 consecutive tests',
        Icons.emoji_events_rounded,
        const Color(0xFFF59E0B),
        true,
      ),
      (
        'Streak Champion',
        'Completed 7-day daily learning streak',
        Icons.local_fire_department_rounded,
        const Color(0xFFF97316),
        true,
      ),
      (
        '1v1 Gladiator',
        'Won 10 arena battles against peers',
        Icons.sports_kabaddi_rounded,
        const Color(0xFF2563EB),
        true,
      ),
      (
        'Fast Solver',
        'Answered all questions in under 30s',
        Icons.bolt_rounded,
        const Color(0xFF8B5CF6),
        true,
      ),
      (
        'PRO Gold Member',
        'Active premium subscription tier',
        Icons.workspace_premium_rounded,
        const Color(0xFFEAB308),
        _currentProfile.isPro,
      ),
    ];

    AppBottomSheet.show(
      context: context,
      builder: (ctx) => AppBottomSheet(
        title: 'My Achievements & Badges',
        subtitle: 'Unlocked milestones & membership tier',
        leadingIcon: const GlossyIconPod(
          icon: Icons.emoji_events_rounded,
          gradient: AppGlossyGradients.amber,
          color: Color(0xFFF59E0B),
          size: 40,
          iconSize: 20,
          radius: 12,
        ),
        glossy: true,
        accentColor: const Color(0xFFF59E0B),
        showCloseButton: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: badges
              .map(
                (b) => Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(12),
                  decoration: AppGlossyDecorations.porcelainCard(
                    radius: 16,
                    accent: b.$4,
                    borderWidth: 1.5,
                    topAlpha: 22,
                  ),
                  child: Row(
                    children: [
                      GlossyIconPod(
                        icon: b.$3,
                        gradient: AppGlossyGradients.glossyFromColor(b.$4),
                        color: b.$4,
                        size: 42,
                        iconSize: 22,
                        radius: 12,
                        showShadow: true,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              b.$1,
                              style: AppTypography.titleSmall.copyWith(
                                color: AppGlossyColors.navyHeading,
                              ),
                            ),
                            Text(
                              b.$2,
                              style: AppTypography.metricLabel.copyWith(
                                color: AppGlossyColors.navyBody,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Icon(
                        b.$5
                            ? Icons.check_circle_rounded
                            : Icons.lock_outline_rounded,
                        color: b.$5
                            ? const Color(0xFF10B981)
                            : const Color(0xFF94A3B8),
                      ),
                    ],
                  ),
                ),
              )
              .toList(),
        ),
      ),
    );
  }

  void _showDownloads() {
    AppBottomSheet.show(
      context: context,
      builder: (ctx) => AppBottomSheet(
        title: 'Downloaded Tests & Notes',
        subtitle: 'Available offline anytime without internet',
        leadingIcon: const GlossyIconPod(
          icon: Icons.download_done_rounded,
          gradient: AppGlossyGradients.emerald,
          color: Color(0xFF059669),
          size: 40,
          iconSize: 20,
          radius: 12,
        ),
        glossy: true,
        accentColor: const Color(0xFF10B981),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const GlossyIconPod(
              icon: Icons.download_done_rounded,
              gradient: AppGlossyGradients.emerald,
              color: Color(0xFF059669),
              size: 60,
              iconSize: 30,
              circle: true,
              showShadow: true,
            ),
            const SizedBox(height: 12),
            Text(
              '3 full-length mock tests and 14 quick revision notes available offline.',
              textAlign: TextAlign.center,
              style: AppTypography.bodyMedium.copyWith(
                color: AppGlossyColors.navyBody,
              ),
            ),
            const SizedBox(height: 18),
            _buildGlossySheetButton(
              label: 'Open Offline Tests',
              gradient: AppGlossyGradients.emerald,
              glowColor: const Color(0xFF19960B),
              onTap: () {
                Navigator.pop(ctx);
                widget.onNavigateToTab?.call(UserNavTab.tests);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showWishlist() {
    AppBottomSheet.show(
      context: context,
      builder: (ctx) => AppBottomSheet(
        title: 'Saved Tests (Wishlist)',
        subtitle: 'Bookmarked series ready to practice later',
        leadingIcon: const GlossyIconPod(
          icon: Icons.favorite_rounded,
          gradient: AppGlossyGradients.crimson,
          color: Color(0xFFE11D48),
          size: 40,
          iconSize: 20,
          radius: 12,
        ),
        glossy: true,
        accentColor: const Color(0xFFE11D48),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const GlossyIconPod(
              icon: Icons.favorite_rounded,
              gradient: AppGlossyGradients.crimson,
              color: Color(0xFFE11D48),
              size: 60,
              iconSize: 30,
              circle: true,
              showShadow: true,
            ),
            const SizedBox(height: 12),
            Text(
              'You have 5 bookmarked test series saved to practice later.',
              textAlign: TextAlign.center,
              style: AppTypography.bodyMedium.copyWith(
                color: AppGlossyColors.navyBody,
              ),
            ),
            const SizedBox(height: 18),
            _buildGlossySheetButton(
              label: 'Browse Saved Tests',
              gradient: AppGlossyGradients.crimson,
              glowColor: const Color(0xFFE11D48),
              onTap: () {
                Navigator.pop(ctx);
                widget.onNavigateToTab?.call(UserNavTab.tests);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showUpgradePass() {
    const proCost = 5000;
    final isPro = _currentProfile.isPro;
    final currentCoins = _currentProfile.coins;
    final hasEnoughCoins = currentCoins >= proCost;
    final shortBy = (proCost - currentCoins).clamp(0, proCost);
    bool isActivating = false;

    String fmt(int n) => n.toString().replaceAllMapped(
          RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (m) => '${m[1]},',
        );

    String formatExpiry(DateTime? dt) {
      if (dt == null) return 'Active';
      final local = dt.toLocal();
      const months = [
        'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
        'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
      ];
      return 'Valid till ${local.day} ${months[local.month - 1]} ${local.year}';
    }

    AppBottomSheet.show(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) => AppBottomSheet(
          title: isPro ? 'Rankearn PRO Pass' : 'Upgrade to Rankearn PRO',
          subtitle: isPro
              ? formatExpiry(_currentProfile.subscriptionEndDate)
              : 'Unlock every VIP perk & tournament pass (30 days)',
          leadingIcon: const GlossyIconPod(
            icon: Icons.workspace_premium_rounded,
            gradient: AppGlossyGradients.amber,
            color: Color(0xFFF59E0B),
            size: 40,
            iconSize: 22,
            radius: 12,
          ),
          glossy: true,
          accentColor: const Color(0xFFF59E0B),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: AppGlossyDecorations.warmAmberCard(radius: 18),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _buildProPerkRow(
                      icon: Icons.workspace_premium_rounded,
                      gradient: AppGlossyGradients.amber,
                      color: const Color(0xFFF59E0B),
                      text: 'Gold VIP PRO Crown Badge on Leaderboard (Live)',
                    ),
                    const SizedBox(height: 8),
                    _buildProPerkRow(
                      icon: Icons.verified_user_rounded,
                      gradient: AppGlossyGradients.emerald,
                      color: const Color(0xFF059669),
                      text: 'PRO Member Badge on Profile & Header (Live)',
                    ),
                    const SizedBox(height: 8),
                    _buildProPerkRow(
                      icon: Icons.quiz_rounded,
                      gradient: AppGlossyGradients.purple,
                      color: const Color(0xFF7C3AED),
                      text: 'PRO-Only Mock Tests Access (Coming Soon)',
                    ),
                    const SizedBox(height: 8),
                    _buildProPerkRow(
                      icon: Icons.support_agent_rounded,
                      gradient: AppGlossyGradients.blue,
                      color: const Color(0xFF2563EB),
                      text: 'Priority Support & Free Weekly Entry (Coming Soon)',
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              if (isPro)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  decoration: AppGlossyDecorations.porcelainCard(
                    radius: 14,
                    accent: const Color(0xFF10B981),
                    borderWidth: 1.5,
                    topAlpha: 22,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const GlossyIconPod(
                        icon: Icons.verified_rounded,
                        gradient: AppGlossyGradients.emerald,
                        color: Color(0xFF10B981),
                        size: 24,
                        iconSize: 14,
                        circle: true,
                        showShadow: false,
                      ),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          'All PRO Gold perks are unlocked on your account.',
                          style: AppTypography.bodySmall.copyWith(
                            color: const Color(0xFF047857),
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                )
              else
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  decoration: AppGlossyDecorations.porcelainCard(
                    radius: 14,
                    accent: hasEnoughCoins
                        ? const Color(0xFF10B981)
                        : const Color(0xFFF59E0B),
                    borderWidth: 1.5,
                    topAlpha: 22,
                  ),
                  child: Row(
                    children: [
                      GlossyIconPod(
                        icon: hasEnoughCoins
                            ? Icons.account_balance_wallet_rounded
                            : Icons.info_outline_rounded,
                        gradient: hasEnoughCoins
                            ? AppGlossyGradients.emerald
                            : AppGlossyGradients.amber,
                        color: hasEnoughCoins
                            ? const Color(0xFF059669)
                            : const Color(0xFFD97706),
                        size: 26,
                        iconSize: 14,
                        circle: true,
                        showShadow: false,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'Upgrade Cost: ${fmt(proCost)} Coins (30 Days)',
                              style: AppTypography.bodySmall.copyWith(
                                color: AppGlossyColors.navyHeading,
                                fontWeight: FontWeight.w900,
                                height: 1.25,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              hasEnoughCoins
                                  ? 'Balance: ${fmt(currentCoins)} • Remaining: ${fmt(currentCoins - proCost)} coins'
                                  : 'Balance: ${fmt(currentCoins)} • Need ${fmt(shortBy)} more coins',
                              style: AppTypography.bodySmall.copyWith(
                                color: AppGlossyColors.navyBody,
                                fontWeight: FontWeight.w600,
                                height: 1.25,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 16),
              if (isPro)
                _buildGlossySheetButton(
                  label: 'Close',
                  gradient: AppGlossyGradients.emerald,
                  glowColor: const Color(0xFF10B981),
                  textColor: Colors.white,
                  onTap: () => Navigator.pop(ctx),
                )
              else if (hasEnoughCoins)
                Row(
                  children: [
                    Expanded(
                      flex: 1,
                      child: Container(
                        height: 48,
                        decoration: BoxDecoration(
                          gradient: AppGlossyGradients.porcelainSurface,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: const Color(0xFFD5DFEF),
                            width: 1.4,
                          ),
                          boxShadow: const [
                            BoxShadow(
                              color: Color(0x141E293B),
                              blurRadius: 8,
                              offset: Offset(0, 3),
                            ),
                          ],
                        ),
                        child: Material(
                          color: Colors.transparent,
                          borderRadius: BorderRadius.circular(14),
                          child: InkWell(
                            onTap: isActivating ? null : () => Navigator.pop(ctx),
                            borderRadius: BorderRadius.circular(14),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(13),
                              child: Stack(
                                alignment: Alignment.center,
                                children: [
                                  const Positioned.fill(
                                    child: GlossySheenOverlay(
                                      heightFraction: 0.48,
                                      opacity: 0.55,
                                    ),
                                  ),
                                  Text(
                                    'Cancel',
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w800,
                                      color: isActivating
                                          ? AppGlossyColors.navyBody
                                              .withValues(alpha: 0.5)
                                          : AppGlossyColors.navyHeading,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 2,
                      child: _buildGlossySheetButton(
                        label: isActivating
                            ? 'Activating...'
                            : 'Activate PRO →',
                        gradient: AppGlossyGradients.amber,
                        glowColor: const Color(0xFFF59E0B),
                        textColor: Colors.white,
                        onTap: () async {
                          if (isActivating) return;
                          setSheetState(() => isActivating = true);
                          final res = await AuthRepository().activatePro();
                          if (!ctx.mounted) return;
                          if (res is Success<UserProfile>) {
                            _handleProfileUpdate(res.data);
                            Navigator.pop(ctx);
                            if (mounted) {
                              AppToast.success(
                                context,
                                'Rankearn PRO Gold activated for 30 days!',
                                duration: const Duration(seconds: 4),
                              );
                            }
                          } else if (res is Failure<UserProfile>) {
                            setSheetState(() => isActivating = false);
                            AppToast.error(ctx, res.message);
                          }
                        },
                      ),
                    ),
                  ],
                )
              else
                _buildGlossySheetButton(
                  label: 'Get More Coins →',
                  gradient: AppGlossyGradients.emerald,
                  glowColor: const Color(0xFF10B981),
                  textColor: Colors.white,
                  onTap: () {
                    Navigator.pop(ctx);
                    widget.onNavigateToTab?.call(UserNavTab.wallet);
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProPerkRow({
    required IconData icon,
    required LinearGradient gradient,
    required Color color,
    required String text,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.82),
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: Colors.white, width: 1.2),
        boxShadow: const [
          BoxShadow(
            color: Color(0x10B45309),
            blurRadius: 5,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          GlossyIconPod(
            icon: icon,
            gradient: gradient,
            color: color,
            size: 32,
            iconSize: 17,
            radius: 10,
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Text(
              text,
              style: AppTypography.bodyMedium.copyWith(
                color: const Color(0xFF78350F),
                fontWeight: FontWeight.w700,
                height: 1.25,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSheetActionTile({
    required IconData icon,
    required Color color,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Container(
      decoration: AppGlossyDecorations.porcelainCard(
        radius: 16,
        accent: color,
        borderWidth: 1.5,
        topAlpha: 22,
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                GlossyIconPod(
                  icon: icon,
                  gradient: AppGlossyGradients.glossyFromColor(color),
                  color: color,
                  size: 42,
                  iconSize: 21,
                  radius: 12,
                  showShadow: true,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 14,
                          color: AppGlossyColors.navyHeading,
                        ),
                      ),
                      Text(
                        subtitle,
                        style: AppTypography.supporting.copyWith(
                          color: AppGlossyColors.navyBody,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(Icons.chevron_right_rounded, color: color),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildGlossySheetButton({
    required String label,
    required Gradient gradient,
    required Color glowColor,
    Color textColor = Colors.white,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          width: double.infinity,
          height: 48,
          decoration: BoxDecoration(
            gradient: gradient,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.78),
              width: 1.3,
            ),
            boxShadow: AppGlossyShadows.glow(glowColor, blur: 12, dy: 4),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(13),
            child: Stack(
              alignment: Alignment.center,
              children: [
                const Positioned.fill(
                  child: GlossySheenOverlay(
                    heightFraction: 0.48,
                    opacity: 0.36,
                  ),
                ),
                Text(
                  label,
                  style: TextStyle(
                    fontWeight: FontWeight.w900,
                    fontSize: 14.5,
                    color: textColor,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMetricTile({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: AppGlossyDecorations.porcelainCard(
        radius: 16,
        accent: color,
        borderWidth: 1.5,
        topAlpha: 22,
      ),
      child: Row(
        children: [
          GlossyIconPod(
            icon: icon,
            gradient: AppGlossyGradients.glossyFromColor(color),
            color: color,
            size: 38,
            iconSize: 20,
            circle: true,
            showShadow: true,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              title,
              style: AppTypography.titleSmall.copyWith(
                color: AppGlossyColors.navyHeading,
              ),
            ),
          ),
          Text(
            value,
            style: AppTypography.metricValue.copyWith(
              color: AppGlossyColors.navyHeading,
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // MAIN BUILD
  // ---------------------------------------------------------------------------
  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isDesktop = constraints.maxWidth >= 960;

        if (isDesktop) {
          // Desktop: 2-Column Dashboard Layout
          // Left: Hero Section, Statistics, Streak, Shortcuts, Premium
          // Right: Account & Settings, Legal & About, Logout
          return SingleChildScrollView(
            padding: AppSpacing.pagePadding(context),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // LEFT COLUMN (Starts with Hero Section)
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // 1. Profile Hero Card (Iridescent mesh gradient + Student Avatar + Rank Card)
                      ProfileHeroCard(
                        profile: _currentProfile,
                        onEditProfile: _openEditProfile,
                        onChangeAvatar: _openAvatarPicker,
                        onSelectRole: _openRoleSelector,
                        onRankTap: _showRankDetails,
                        rankLabel: _userStats['rank']?.toString(),
                        isDesktop: true,
                      ),
                      const SizedBox(height: 16),

                      // 2. Statistics Grid (Coins, Tests, Average Score, Badges)
                      ProfileStatsGrid(
                        coins: _currentProfile.coins,
                        testsAttempted: 28,
                        averageScore: 78,
                        badgesEarned: _currentProfile.badges.isNotEmpty
                            ? _currentProfile.badges.length
                            : 12,
                        onCoinsTap: () =>
                            widget.onNavigateToTab?.call(UserNavTab.wallet),
                        onTestsTap: () =>
                            widget.onNavigateToTab?.call(UserNavTab.tests),
                        onScoreTap: _showProgress,
                        onBadgesTap: _showAchievements,
                        isDesktop: true,
                      ),
                      const SizedBox(height: 16),

                      // 3. Daily Streak Banner (Glossy Porcelain + Flame + Weekday Indicators)
                      ProfileStreakBanner(
                        streakDays: _realStreakDays,
                        completedDays: _realCompletedDays,
                        onTap: _showStreakDetails,
                      ),
                      const SizedBox(height: 16),

                      // 4. Six Shortcut Cards (Edit, Progress, Achievements, History, Downloads, Wishlist)
                      ProfileShortcutsGrid(
                        onEditProfile: _openEditProfile,
                        onMyProgress: _showProgress,
                        onMyAchievements: _showAchievements,
                        onTestHistory: () =>
                            widget.onNavigateToTab?.call(UserNavTab.tests),
                        onDownloads: _showDownloads,
                        onMyWishlist: _showWishlist,
                        isDesktop: true,
                      ),
                      const SizedBox(height: 16),

                      // 5. Premium Upgrade Banner (Soft Gold Gradient + Crown Illustration)
                      ProfilePremiumBanner(
                        isPro: _currentProfile.isPro,
                        onUpgrade: _showUpgradePass,
                      ),
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
                const SizedBox(width: 24),

                // RIGHT COLUMN (Directly to the right of Hero Section)
                SizedBox(
                  width: constraints.maxWidth > 1250 ? 440 : 380,
                  child: ProfileSettingsList(
                    onPersonalInformation: _openEditProfile,
                    onNotificationSettings: () =>
                        ProfileModals.showNotificationSettings(
                          context: context,
                          isPro: _currentProfile.isPro,
                        ),
                    onAppSettings: () =>
                        ProfileModals.showAppSettings(context: context),
                    onHelpSupport: widget.onOpenSupport,
                    onInviteFriends: () => ProfileModals.showInviteFriends(
                      context: context,
                      referralCode: _currentProfile.referralCode ?? 'RANK100',
                    ),
                    onTermsConditions: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const TermsOfUseScreen(),
                      ),
                    ),
                    onPrivacyPolicy: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const PrivacyPolicyScreen(),
                      ),
                    ),
                    onContactUs: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const ContactUsScreen(),
                      ),
                    ),
                    onSocialHandles: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const SocialHandlesScreen(),
                      ),
                    ),
                    onAboutRankearn: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const AboutUsScreen(),
                      ),
                    ),
                    onLogout: widget.onLogout,
                    appVersion: 'v1.0.0',
                    isDesktop: true,
                    isSidebar: true,
                  ),
                ),
              ],
            ),
          );
        }

        // Mobile / Tablet: Stack vertically
        return SingleChildScrollView(
          padding: AppSpacing.pagePadding(context),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // 1. Profile Hero Card (Iridescent mesh gradient + Student Avatar + Rank Card)
              ProfileHeroCard(
                profile: _currentProfile,
                onEditProfile: _openEditProfile,
                onChangeAvatar: _openAvatarPicker,
                onSelectRole: _openRoleSelector,
                onRankTap: _showRankDetails,
                rankLabel: _userStats['rank']?.toString(),
                isDesktop: false,
              ),
              const SizedBox(height: 16),

              // 2. Statistics Grid (Coins, Tests, Average Score, Badges)
              ProfileStatsGrid(
                coins: _currentProfile.coins,
                testsAttempted: 28,
                averageScore: 78,
                badgesEarned: _currentProfile.badges.isNotEmpty
                    ? _currentProfile.badges.length
                    : 12,
                onCoinsTap: () =>
                    widget.onNavigateToTab?.call(UserNavTab.wallet),
                onTestsTap: () =>
                    widget.onNavigateToTab?.call(UserNavTab.tests),
                onScoreTap: _showProgress,
                onBadgesTap: _showAchievements,
                isDesktop: false,
              ),
              const SizedBox(height: 16),

              // 3. Daily Streak Banner (Glossy Porcelain + Flame + Weekday Indicators)
              ProfileStreakBanner(
                streakDays: _realStreakDays,
                completedDays: _realCompletedDays,
                onTap: _showStreakDetails,
              ),
              const SizedBox(height: 16),

              // 4. Six Shortcut Cards (Edit, Progress, Achievements, History, Downloads, Wishlist)
              ProfileShortcutsGrid(
                onEditProfile: _openEditProfile,
                onMyProgress: _showProgress,
                onMyAchievements: _showAchievements,
                onTestHistory: () =>
                    widget.onNavigateToTab?.call(UserNavTab.tests),
                onDownloads: _showDownloads,
                onMyWishlist: _showWishlist,
                isDesktop: false,
              ),
              const SizedBox(height: 16),

              // 5. Premium Upgrade Banner (Soft Gold Gradient + Crown Illustration)
              ProfilePremiumBanner(
                isPro: _currentProfile.isPro,
                onUpgrade: _showUpgradePass,
              ),
              const SizedBox(height: 22),

              // 6. Account & Settings + Legal & About + Pink Logout Button
              ProfileSettingsList(
                onPersonalInformation: _openEditProfile,
                onNotificationSettings: () =>
                    ProfileModals.showNotificationSettings(
                      context: context,
                      isPro: _currentProfile.isPro,
                    ),
                onAppSettings: () =>
                    ProfileModals.showAppSettings(context: context),
                onHelpSupport: widget.onOpenSupport,
                onInviteFriends: () => ProfileModals.showInviteFriends(
                  context: context,
                  referralCode: _currentProfile.referralCode ?? 'RANK100',
                ),
                onTermsConditions: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => const TermsOfUseScreen(),
                  ),
                ),
                onPrivacyPolicy: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => const PrivacyPolicyScreen(),
                  ),
                ),
                onContactUs: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => const ContactUsScreen(),
                  ),
                ),
                onSocialHandles: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => const SocialHandlesScreen(),
                  ),
                ),
                onAboutRankearn: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => const AboutUsScreen(),
                  ),
                ),
                onLogout: widget.onLogout,
                appVersion: 'v1.0.0',
                isDesktop: false,
                isSidebar: false,
              ),
              const SizedBox(height: 24),
            ],
          ),
        );
      },
    );
  }
}
