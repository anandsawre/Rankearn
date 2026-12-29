import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:share_plus/share_plus.dart';
import 'package:design_system/design_system.dart';
import 'package:data_layer/data_layer.dart';

/// Interactive Glossy Porcelain Modals and Dialogs for the Rankearn Profile Tab.
class ProfileModals {
  ProfileModals._();

  // ---------------------------------------------------------------------------
  // 1. EDIT PROFILE MODAL
  // ---------------------------------------------------------------------------
  static void showEditProfile({
    required BuildContext context,
    required UserProfile profile,
    required ValueChanged<UserProfile> onSave,
  }) {
    final nameCtrl = TextEditingController(text: profile.name);
    final phoneCtrl = TextEditingController(text: profile.phone ?? '');
    final stateCtrl = TextEditingController(text: profile.state ?? '');
    final examCtrl = TextEditingController(
      text: profile.examPreparingFor ?? '',
    );

    Widget buildFieldPod(IconData icon, Color accent, LinearGradient gradient) {
      return Center(
        widthFactor: 1.0,
        heightFactor: 1.0,
        child: GlossyIconPod(
          icon: icon,
          gradient: gradient,
          color: accent,
          size: 28,
          iconSize: 15,
          radius: 8,
          showShadow: false,
        ),
      );
    }

    bool isSaving = false;

    AppBottomSheet.show(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setSheetState) => Padding(
            padding: EdgeInsets.only(
              bottom: MediaQuery.of(ctx).viewInsets.bottom,
            ),
            child: AppBottomSheet(
              title: 'Edit Profile',
              subtitle: 'Update your display name, contact & target exam',
              leadingIcon: const GlossyIconPod(
                icon: Icons.person_rounded,
                gradient: AppGlossyGradients.emerald,
                color: Color(0xFF10B981),
                size: 40,
                iconSize: 21,
                radius: 12,
              ),
              glossy: true,
              accentColor: const Color(0xFF10B981),
              showCloseButton: false,
              bottomAction: Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: 46,
                      child: Container(
                        decoration: BoxDecoration(
                          gradient: AppGlossyGradients.porcelainSurface,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: const Color(0xFFD6DFEE),
                            width: 1.2,
                          ),
                          boxShadow: const [
                            BoxShadow(
                              color: Color(0x142C3E78),
                              blurRadius: 10,
                              offset: Offset(0, 3),
                            ),
                          ],
                        ),
                        child: Material(
                          color: Colors.transparent,
                          child: InkWell(
                            borderRadius: BorderRadius.circular(14),
                            onTap: isSaving ? null : () => Navigator.pop(ctx),
                            child: const Center(
                              child: Text(
                                'Cancel',
                                style: TextStyle(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 13.5,
                                  color: AppGlossyColors.navyHeading,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: SizedBox(
                      height: 46,
                      child: _glossyCtaButton(
                        label: isSaving ? 'Saving...' : 'Save Changes',
                        gradient: AppGlossyGradients.emerald,
                        glowColor: const Color(0xFF19960B),
                        onTap: () async {
                          if (isSaving) return;
                          final trimmedName = nameCtrl.text.trim().isNotEmpty
                              ? nameCtrl.text.trim()
                              : profile.name;
                          final trimmedPhone = phoneCtrl.text.trim();
                          final trimmedState = stateCtrl.text.trim();
                          final trimmedExam = examCtrl.text.trim();

                          setSheetState(() => isSaving = true);
                          final res = await AuthRepository().updateProfile(
                            userId: profile.id,
                            name: trimmedName,
                            phone: trimmedPhone,
                            state: trimmedState,
                            examPreparingFor: trimmedExam,
                          );

                          if (!ctx.mounted) return;
                          if (res is Success<UserProfile>) {
                            onSave(res.data);
                            Navigator.pop(ctx);
                            if (context.mounted) {
                              AppToast.success(
                                context,
                                'Profile updated successfully!',
                              );
                            }
                          } else if (res is Failure<UserProfile>) {
                            setSheetState(() => isSaving = false);
                            if (context.mounted) {
                              AppToast.error(context, res.message);
                            }
                          }
                        },
                      ),
                    ),
                  ),
                ],
              ),
              child: Padding(
                padding: const EdgeInsets.only(top: 2, bottom: 8),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppTextField(
                      label: 'Full Name',
                      hintText: 'Enter your full name',
                      controller: nameCtrl,
                      prefixIcon: buildFieldPod(
                        Icons.person_rounded,
                        const Color(0xFF2563EB),
                        AppGlossyGradients.blue,
                      ),
                      glossy: true,
                      focusedBorderColor: const Color(0xFF2563EB),
                      cursorColor: const Color(0xFF2563EB),
                    ),
                    const SizedBox(height: 14),
                    AppTextField(
                      label: 'Phone Number',
                      hintText: 'Enter phone number',
                      controller: phoneCtrl,
                      prefixIcon: buildFieldPod(
                        Icons.phone_rounded,
                        const Color(0xFF10B981),
                        AppGlossyGradients.emerald,
                      ),
                      keyboardType: TextInputType.phone,
                      glossy: true,
                      focusedBorderColor: const Color(0xFF10B981),
                      cursorColor: const Color(0xFF10B981),
                    ),
                    const SizedBox(height: 14),
                    AppTextField(
                      label: 'Location / State',
                      hintText: 'e.g. Patna, Bihar',
                      controller: stateCtrl,
                      prefixIcon: buildFieldPod(
                        Icons.location_on_rounded,
                        const Color(0xFFF59E0B),
                        AppGlossyGradients.amber,
                      ),
                      glossy: true,
                      focusedBorderColor: const Color(0xFFF59E0B),
                      cursorColor: const Color(0xFFF59E0B),
                    ),
                    const SizedBox(height: 14),
                    AppTextField(
                      label: 'Target Exam / Role',
                      hintText: 'e.g. SSC, BPSC, Student',
                      controller: examCtrl,
                      prefixIcon: buildFieldPod(
                        Icons.school_rounded,
                        const Color(0xFF7C3AED),
                        AppGlossyGradients.purple,
                      ),
                      glossy: true,
                      focusedBorderColor: const Color(0xFF7C3AED),
                      cursorColor: const Color(0xFF7C3AED),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  // ---------------------------------------------------------------------------
  // 2. NOTIFICATION SETTINGS MODAL (Persisted in SharedPreferences + Topic Sync)
  // ---------------------------------------------------------------------------
  static Future<void> showNotificationSettings({
    required BuildContext context,
    bool isPro = false,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    if (!context.mounted) return;
    bool pushEnabled = prefs.getBool('notif_pref_push') ?? true;
    bool quizAlerts = prefs.getBool('notif_pref_quiz') ?? true;
    bool battleAlerts = prefs.getBool('notif_pref_battle') ?? true;
    bool coinAlerts = prefs.getBool('notif_pref_coin') ?? true;

    await AppBottomSheet.show(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            return AppBottomSheet(
              title: 'Notification Settings',
              subtitle: 'Choose which alerts you want to receive',
              leadingIcon: const GlossyIconPod(
                icon: Icons.notifications_active_rounded,
                gradient: AppGlossyGradients.blue,
                color: Color(0xFF0284C7),
                size: 40,
                iconSize: 20,
                radius: 12,
              ),
              glossy: true,
              accentColor: const Color(0xFF0284C7),
              showCloseButton: true,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _glossySwitchTile(
                    icon: Icons.notifications_rounded,
                    color: const Color(0xFF0284C7),
                    title: 'Push Notifications',
                    subtitle: 'Receive important alerts and announcements',
                    value: pushEnabled,
                    onChanged: (v) {
                      setModalState(() => pushEnabled = v);
                      prefs.setBool('notif_pref_push', v);
                      PushNotificationService.syncSegmentTopics(
                        pushEnabled: v,
                        isPro: isPro,
                      );
                    },
                  ),
                  _glossySwitchTile(
                    icon: Icons.quiz_rounded,
                    color: const Color(0xFF7C3AED),
                    title: 'Test & Quiz Alerts',
                    subtitle: 'Upcoming live contests and daily tests',
                    value: quizAlerts,
                    onChanged: (v) {
                      setModalState(() => quizAlerts = v);
                      prefs.setBool('notif_pref_quiz', v);
                    },
                  ),
                  _glossySwitchTile(
                    icon: Icons.sports_esports_rounded,
                    color: const Color(0xFFEC4899),
                    title: '1v1 Battle Challenges',
                    subtitle: 'Notify when opponents challenge you',
                    value: battleAlerts,
                    onChanged: (v) {
                      setModalState(() => battleAlerts = v);
                      prefs.setBool('notif_pref_battle', v);
                    },
                  ),
                  _glossySwitchTile(
                    icon: Icons.monetization_on_rounded,
                    color: const Color(0xFFF59E0B),
                    title: 'Coins & Wallet Alerts',
                    subtitle: 'Earnings, bonus credits and reward redemptions',
                    value: coinAlerts,
                    onChanged: (v) {
                      setModalState(() => coinAlerts = v);
                      prefs.setBool('notif_pref_coin', v);
                    },
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  // ---------------------------------------------------------------------------
  // 3. APP SETTINGS MODAL (Persisted sound/haptics + honest language row)
  // ---------------------------------------------------------------------------
  static Future<void> showAppSettings({required BuildContext context}) async {
    final prefs = await SharedPreferences.getInstance();
    if (!context.mounted) return;
    bool soundEnabled = prefs.getBool('app_pref_sound') ?? true;
    bool hapticsEnabled = prefs.getBool('app_pref_haptics') ?? true;

    await AppBottomSheet.show(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            return AppBottomSheet(
              title: 'App Settings',
              subtitle: 'Language, sound effects & haptic feedback',
              leadingIcon: const GlossyIconPod(
                icon: Icons.tune_rounded,
                gradient: AppGlossyGradients.purple,
                color: Color(0xFF4F46E5),
                size: 40,
                iconSize: 20,
                radius: 12,
              ),
              glossy: true,
              accentColor: const Color(0xFF4F46E5),
              showCloseButton: true,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _glossyInfoTile(
                    icon: Icons.language_rounded,
                    color: const Color(0xFF2563EB),
                    title: 'Language',
                    subtitle: 'English (Default)',
                    trailing: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEFF6FF),
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(color: const Color(0xFFBFDBFE)),
                      ),
                      child: const Text(
                        'More soon',
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF1D4ED8),
                        ),
                      ),
                    ),
                    onTap: () {
                      AppToast.info(
                        context,
                        'Currently available in English. More languages are coming soon!',
                      );
                    },
                  ),
                  _glossySwitchTile(
                    icon: Icons.volume_up_rounded,
                    color: const Color(0xFF10B981),
                    title: 'Sound Effects & Audio',
                    subtitle: 'Quiz timers and battle victory sound',
                    value: soundEnabled,
                    onChanged: (v) {
                      setModalState(() => soundEnabled = v);
                      prefs.setBool('app_pref_sound', v);
                    },
                  ),
                  _glossySwitchTile(
                    icon: Icons.vibration_rounded,
                    color: const Color(0xFFF59E0B),
                    title: 'Haptic Vibration',
                    subtitle: 'Tactile feedback on correct/wrong answers',
                    value: hapticsEnabled,
                    onChanged: (v) {
                      setModalState(() => hapticsEnabled = v);
                      prefs.setBool('app_pref_haptics', v);
                    },
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  // ---------------------------------------------------------------------------
  // 4. INVITE FRIENDS / REFERRAL MODAL (Real code + Native OS Share Sheet)
  // ---------------------------------------------------------------------------
  static void showInviteFriends({
    required BuildContext context,
    String? referralCode,
  }) {
    final cleanCode = referralCode?.trim() ?? '';
    final hasCode = cleanCode.isNotEmpty;
    const inviteUrl = 'https://rankearn.web.app';
    final fullMessage =
        'Join me on Rankearn to practice mock tests, play 1v1 quiz battles, and win rewards! Use my referral code $cleanCode to earn 100 bonus coins: $inviteUrl';

    AppBottomSheet.show(
      context: context,
      builder: (ctx) {
        return AppBottomSheet(
          title: 'Invite Friends & Earn 100 Coins',
          subtitle: 'Both of you earn 100 bonus coins on signup',
          leadingIcon: const GlossyIconPod(
            icon: Icons.card_giftcard_rounded,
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
              const SizedBox(height: 4),
              const GlossyIconPod(
                icon: Icons.card_giftcard_rounded,
                gradient: AppGlossyGradients.emerald,
                color: Color(0xFF10B981),
                size: 60,
                iconSize: 30,
                circle: true,
                showShadow: true,
              ),
              const SizedBox(height: 12),
              Text(
                hasCode
                    ? 'Share your unique referral code with friends and earn bonus coins together!'
                    : 'Your personal referral code is being generated. Please refresh your profile in a moment.',
                style: AppTypography.supporting.copyWith(
                  color: AppGlossyColors.navyBody,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 18),
              if (hasCode) ...[
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  decoration: AppGlossyDecorations.porcelainCard(
                    radius: 16,
                    accent: const Color(0xFF10B981),
                    borderWidth: 1.6,
                    topAlpha: 22,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'YOUR REFERRAL CODE',
                            style: AppTypography.microTag.copyWith(
                              color: const Color(0xFF047857),
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            cleanCode,
                            style: AppTypography.metricValue.copyWith(
                              letterSpacing: 1.5,
                              color: AppGlossyColors.navyHeading,
                            ),
                          ),
                        ],
                      ),
                      _glossyCtaButton(
                        label: 'Copy',
                        icon: Icons.copy_rounded,
                        gradient: AppGlossyGradients.emerald,
                        glowColor: const Color(0xFF19960B),
                        compact: true,
                        onTap: () {
                          Clipboard.setData(ClipboardData(text: cleanCode));
                          Navigator.pop(ctx);
                          AppToast.success(
                            context,
                            'Referral code $cleanCode copied to clipboard!',
                          );
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),

                // Native OS / Browser Share Sheet (lists installed apps on Mobile & Desktop)
                _glossyCtaButton(
                  label: 'Share Invite',
                  icon: Icons.share_rounded,
                  gradient: AppGlossyGradients.blue,
                  glowColor: const Color(0xFF2563EB),
                  onTap: () async {
                    try {
                      final box = ctx.findRenderObject() as RenderBox?;
                      final origin = (box != null && box.hasSize)
                          ? box.localToGlobal(Offset.zero) & box.size
                          : null;
                      await SharePlus.instance.share(
                        ShareParams(
                          text: fullMessage,
                          subject: 'Join me on Rankearn & Earn 100 Bonus Coins!',
                          sharePositionOrigin: origin,
                        ),
                      );
                    } catch (_) {
                      await Clipboard.setData(ClipboardData(text: fullMessage));
                      if (context.mounted) {
                        AppToast.info(
                          context,
                          'Invite message copied! Paste it in WhatsApp, Telegram or any app.',
                        );
                      }
                    }
                  },
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  // ---------------------------------------------------------------------------
  // 5. ROLE SELECTOR MODAL
  // ---------------------------------------------------------------------------
  static void showRoleSelector({
    required BuildContext context,
    required UserProfile profile,
    required ValueChanged<UserProfile> onSave,
  }) {
    const roles = [
      'Student',
      '70th BPSC Aspirant',
      'UPSC Civil Services Aspirant',
      'SSC CGL / CHSL Aspirant',
      'Railway RRB Aspirant',
      'Banking (IBPS / SBI) Aspirant',
      'College Graduate',
    ];

    AppBottomSheet.show(
      context: context,
      builder: (ctx) {
        return AppBottomSheet(
          title: 'Select Your Target Exam / Role',
          subtitle: 'Personalize tests, battles & recommendations',
          leadingIcon: const GlossyIconPod(
            icon: Icons.school_rounded,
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
            children: roles.map((role) {
              final isSelected = profile.examPreparingFor == role;
              return Container(
                margin: const EdgeInsets.only(bottom: 8),
                decoration: AppGlossyDecorations.porcelainCard(
                  radius: 14,
                  accent: isSelected
                      ? const Color(0xFF10B981)
                      : const Color(0xFF94A3B8),
                  borderWidth: isSelected ? 1.8 : 1.2,
                  topAlpha: isSelected ? 26 : 10,
                ),
                child: ListTile(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  leading: Icon(
                    isSelected
                        ? Icons.check_circle_rounded
                        : Icons.radio_button_unchecked_rounded,
                    color: isSelected
                        ? const Color(0xFF10B981)
                        : const Color(0xFF94A3B8),
                  ),
                  title: Text(
                    role,
                    style: TextStyle(
                      fontWeight:
                          isSelected ? FontWeight.w800 : FontWeight.w600,
                      color: AppGlossyColors.navyHeading,
                    ),
                  ),
                  onTap: () {
                    final updated = profile.copyWith(examPreparingFor: role);
                    onSave(updated);
                    Navigator.pop(ctx);
                  },
                ),
              );
            }).toList(),
          ),
        );
      },
    );
  }

  // ---------------------------------------------------------------------------
  // 6. SIMPLE INFO VIEWER MODAL (Terms / Privacy / About)
  // ---------------------------------------------------------------------------
  static void showInfoModal({
    required BuildContext context,
    required String title,
    required String content,
  }) {
    AppBottomSheet.show(
      context: context,
      builder: (ctx) {
        return AppBottomSheet(
          title: title,
          leadingIcon: const GlossyIconPod(
            icon: Icons.info_rounded,
            gradient: AppGlossyGradients.blue,
            color: Color(0xFF2563EB),
            size: 38,
            iconSize: 20,
            radius: 11,
          ),
          glossy: true,
          accentColor: const Color(0xFF2563EB),
          showCloseButton: true,
          child: Text(
            content,
            style: AppTypography.bodyMedium.copyWith(
              color: AppGlossyColors.navyBody,
              height: 1.5,
            ),
          ),
        );
      },
    );
  }

  // ---------------------------------------------------------------------------
  // SHARED GLOSSY HELPERS
  // ---------------------------------------------------------------------------
  static Widget _glossySwitchTile({
    required IconData icon,
    required Color color,
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: AppGlossyDecorations.porcelainCard(
        radius: 16,
        accent: color,
        borderWidth: 1.4,
        topAlpha: 20,
      ),
      child: Row(
        children: [
          GlossyIconPod(
            icon: icon,
            gradient: AppGlossyGradients.glossyFromColor(color),
            color: color,
            size: 38,
            iconSize: 19,
            radius: 11,
            showShadow: false,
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
                    fontSize: 13.5,
                    color: AppGlossyColors.navyHeading,
                  ),
                ),
                Text(
                  subtitle,
                  style: AppTypography.supporting.copyWith(
                    color: AppGlossyColors.navyBody,
                    fontSize: 11.5,
                  ),
                ),
              ],
            ),
          ),
          Switch(
            value: value,
            activeThumbColor: Colors.white,
            activeTrackColor: const Color(0xFF10B981),
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }

  static Widget _glossyInfoTile({
    required IconData icon,
    required Color color,
    required String title,
    required String subtitle,
    Widget? trailing,
    VoidCallback? onTap,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: AppGlossyDecorations.porcelainCard(
        radius: 16,
        accent: color,
        borderWidth: 1.4,
        topAlpha: 20,
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
            child: Row(
              children: [
                GlossyIconPod(
                  icon: icon,
                  gradient: AppGlossyGradients.glossyFromColor(color),
                  color: color,
                  size: 38,
                  iconSize: 19,
                  radius: 11,
                  showShadow: false,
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
                          fontSize: 13.5,
                          color: AppGlossyColors.navyHeading,
                        ),
                      ),
                      Text(
                        subtitle,
                        style: AppTypography.supporting.copyWith(
                          color: AppGlossyColors.navyBody,
                          fontSize: 11.5,
                        ),
                      ),
                    ],
                  ),
                ),
                ?trailing,
              ],
            ),
          ),
        ),
      ),
    );
  }

  static Widget _glossyCtaButton({
    required String label,
    IconData? icon,
    required Gradient gradient,
    required Color glowColor,
    bool compact = false,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          decoration: BoxDecoration(
            gradient: gradient,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.78),
              width: 1.3,
            ),
            boxShadow: AppGlossyShadows.glow(glowColor, blur: 10, dy: 3),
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
                Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: compact ? 10 : 20,
                    vertical: compact ? 10 : 12,
                  ),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Row(
                      mainAxisSize: compact ? MainAxisSize.min : MainAxisSize.max,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        if (icon != null) ...[
                          Icon(icon, size: compact ? 15 : 17, color: Colors.white),
                          const SizedBox(width: 6),
                        ],
                        Text(
                          label,
                          style: TextStyle(
                            fontSize: compact ? 12.5 : 14,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                            height: 1.15,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
