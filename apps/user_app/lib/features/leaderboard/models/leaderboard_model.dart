import 'package:flutter/material.dart';
import 'package:design_system/design_system.dart';

/// Scope of the leaderboard rankings
enum LeaderboardScope { global, friends, myState }

/// Time frame for ranking calculations
enum LeaderboardPeriod { allTime, weekly, monthly }

/// User achievement / tier badge
enum LeaderboardBadgeTier { legend, master, expert, pro, advanced }

/// Typed Domain Model representing a ranked user on the Rankearn Leaderboard
class LeaderboardUserEntry {
  final int rank;
  final String userId;
  final String name;
  final String state;
  final String? avatarUrl;
  final int level;
  final int testsCompleted;
  final int winRate; // percentage 0 - 100
  final int coinsEarned;
  final LeaderboardBadgeTier badgeTier;
  final bool isVerified;
  final bool isCurrentUser;
  final bool isPro;
  final Color avatarBgColor;

  const LeaderboardUserEntry({
    required this.rank,
    required this.userId,
    required this.name,
    required this.state,
    this.avatarUrl,
    required this.level,
    required this.testsCompleted,
    required this.winRate,
    required this.coinsEarned,
    required this.badgeTier,
    this.isVerified = false,
    this.isCurrentUser = false,
    this.isPro = false,
    this.avatarBgColor = AppColors.avatarPastelBlue,
  });

  /// Canonical badge display details
  String get badgeLabel => switch (badgeTier) {
    LeaderboardBadgeTier.legend => 'Legend',
    LeaderboardBadgeTier.master => 'Master',
    LeaderboardBadgeTier.expert => 'Expert',
    LeaderboardBadgeTier.pro => 'Pro',
    LeaderboardBadgeTier.advanced => 'Advanced',
  };

  IconData get badgeIcon => switch (badgeTier) {
    LeaderboardBadgeTier.legend => Icons.workspace_premium_rounded,
    LeaderboardBadgeTier.master => Icons.military_tech_rounded,
    LeaderboardBadgeTier.expert => Icons.star_rounded,
    LeaderboardBadgeTier.pro => Icons.shield_rounded,
    LeaderboardBadgeTier.advanced => Icons.diamond_rounded,
  };

  Color get badgeColor => switch (badgeTier) {
    LeaderboardBadgeTier.legend => AppColors.leaderboardBronze,
    LeaderboardBadgeTier.master => AppColors.brandPurple,
    LeaderboardBadgeTier.expert => AppColors.brandOrange,
    LeaderboardBadgeTier.pro => AppColors.brandBlue,
    LeaderboardBadgeTier.advanced => AppColors.infoBlue,
  };

  Color get badgeBgColor => switch (badgeTier) {
    LeaderboardBadgeTier.legend => AppColors.coinGoldLight,
    LeaderboardBadgeTier.master => AppColors.brandPurpleLight,
    LeaderboardBadgeTier.expert => AppColors.brandOrangeLight,
    LeaderboardBadgeTier.pro => AppColors.brandBlueLight,
    LeaderboardBadgeTier.advanced => AppColors.infoBlueLight,
  };
}
