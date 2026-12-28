import 'package:flutter/material.dart';
import 'package:design_system/design_system.dart';

/// Thin wrapper delegating to the centralized [AppLeaderboardSheet].
class TournamentLeaderboardDialog {
  TournamentLeaderboardDialog._();

  static Future<void> show(
    BuildContext context, {
    required List<Map<String, dynamic>> leaderboardUsers,
    String? currentUserId,
  }) {
    return AppLeaderboardSheet.show(
      context: context,
      title: 'Contest Leaderboard',
      subtitle: 'All-India rankings and prize leaders',
      entries: AppLeaderboardEntry.listFromMaps(
        leaderboardUsers,
        currentUserId: currentUserId,
        fallbackName: 'Aspirant',
      ),
      emptyTitle: 'No participants ranked yet',
      emptySubtitle:
          'Rankings will appear as aspirants join live contests.',
    );
  }
}
