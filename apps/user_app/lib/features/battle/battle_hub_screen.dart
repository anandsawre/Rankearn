import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:design_system/design_system.dart';
import 'package:data_layer/data_layer.dart';
import 'battle_screen.dart';

/// Rankearn 1v1 Quiz Battle Tab
/// High-fidelity, responsive screen matching the reference image.
class BattleHubScreen extends StatefulWidget {
  final int userCoins;
  final UserProfile profile;
  final void Function(int coinsDelta)? onCoinUpdate;
  final VoidCallback? onOpenWallet;

  const BattleHubScreen({
    super.key,
    required this.userCoins,
    required this.profile,
    this.onCoinUpdate,
    this.onOpenWallet,
  });

  @override
  State<BattleHubScreen> createState() => _BattleHubScreenState();
}

class _BattleHubScreenState extends State<BattleHubScreen> {
  final BattleRepository _repository = BattleRepository();

  BattleNavTab _selectedTab = BattleNavTab.oneVOne;
  BattleStatsModel _stats = const BattleStatsModel();
  List<BattlePlayerModel> _topPlayers = [];
  List<BattleMissionModel> _missions = [];
  List<BattleHistoryItemModel> _history = [];
  List<OpenBattleRoom> _openBattles = [];
  bool _isJoiningBattle = false;

  @override
  void initState() {
    super.initState();
    _loadBattleData();
  }

  Future<void> _loadBattleData() async {
    final userId = widget.profile.id;
    final results = await Future.wait<dynamic>([
      _repository.getBattleStats(userId: userId),
      _repository.getTopPlayers(),
      _repository.getDailyMissions(userId: userId),
      _repository.getBattleHistory(userId: userId),
      _repository.getOpenBattles(userId: userId),
    ]);

    final statsRes = results[0];
    final playersRes = results[1];
    final missionsRes = results[2];
    final historyRes = results[3];
    final openRes = results[4];

    if (!mounted) return;
    setState(() {
      if (statsRes is Success<BattleStatsModel>) _stats = statsRes.data;
      if (playersRes is Success<List<BattlePlayerModel>>) _topPlayers = playersRes.data;
      if (missionsRes is Success<List<BattleMissionModel>>) _missions = missionsRes.data;
      if (historyRes is Success<List<BattleHistoryItemModel>>) _history = historyRes.data;
      if (openRes is Success<List<OpenBattleRoom>>) _openBattles = openRes.data;
    });
  }

  Future<void> _joinOpenBattle(OpenBattleRoom battle) async {
    if (_isJoiningBattle) return;
    if (!FeatureFlagsRepository().isEnabled('1v1_battle')) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('⚠️ 1v1 Quiz Battles are currently paused by administrator.'),
          backgroundColor: Color(0xFFD97706),
        ),
      );
      return;
    }
    if (widget.userCoins < battle.entryFee) {
      _showInsufficientCoinsDialog(battle.entryFee);
      return;
    }

    setState(() => _isJoiningBattle = true);
    final res = await _repository.joinExistingBattleSession(
      battle: battle,
      userId: widget.profile.id,
      playerName: widget.profile.name,
    );
    if (!mounted) return;
    setState(() => _isJoiningBattle = false);

    if (res is Success<BattleSession>) {
      if (battle.entryFee > 0) {
        widget.onCoinUpdate?.call(-battle.entryFee);
      }
      await Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => LiveArenaScreen(
            initialSession: res.data,
            userCoins: widget.userCoins - battle.entryFee,
            userProfile: widget.profile,
            onCoinUpdate: (coinsDelta) {
              widget.onCoinUpdate?.call(coinsDelta);
              _loadBattleData();
            },
          ),
        ),
      );
      if (mounted) _loadBattleData();
    } else if (res is Failure<BattleSession>) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(res.message),
          backgroundColor: const Color(0xFFDC2626),
        ),
      );
    }
  }

  // --- Interactive Matchmaking Flow (Screen 1: Finding Opponent Radar) ---
  void _startMatchmaking({
    required String battleType,
    required int entryFee,
    String? existingBattleId,
    bool disableBotFallback = false,
  }) {
    if (!FeatureFlagsRepository().isEnabled('1v1_battle')) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('⚠️ 1v1 Quiz Battles are currently paused by administrator.'),
          backgroundColor: Color(0xFFD97706),
        ),
      );
      return;
    }
    if (widget.userCoins < entryFee) {
      _showInsufficientCoinsDialog(entryFee);
      return;
    }

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => FindingOpponentScreen(
          userCoins: widget.userCoins,
          profile: widget.profile,
          battleType: battleType,
          entryFee: entryFee,
          existingBattleId: existingBattleId,
          disableBotFallback: disableBotFallback,
          onCoinUpdate: (coinsWon) {
            widget.onCoinUpdate?.call(coinsWon);
            _loadBattleData();
          },
        ),
      ),
    );
  }

  // --- Multiplayer Tournament Arena Flow (Phase 3) ---
  void _openMultiplayerArena({
    String title = 'Maha GK Clash (Up to 50 Players)',
    String subject = 'General Knowledge & Science',
    int fee = 50,
    int minPlayers = 3,
    int maxPlayers = 50,
    int commissionPercent = 10,
  }) {
    if (!FeatureFlagsRepository().isEnabled('multiplayer_battle')) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('⚠️ Multiplayer Battles are currently paused by administrator.'),
          backgroundColor: Color(0xFFD97706),
        ),
      );
      return;
    }

    final hasEnoughCoins = widget.userCoins >= fee;
    final perPlayerPool = (fee * (100 - commissionPercent) / 100).floor();
    final minPrizePool = perPlayerPool * minPlayers;

    AppBottomSheet.show(
      context: context,
      builder: (ctx) => AppBottomSheet(
        title: title,
        subtitle: subject,
        leadingIcon: const GlossyIconPod(
          icon: Icons.groups_rounded,
          gradient: AppGlossyGradients.emerald,
          color: Color(0xFF10B981),
          size: 40,
          iconSize: 21,
          radius: 12,
        ),
        showCloseButton: false,
        bottomAction: Row(
          children: [
            Expanded(
              child: Container(
                height: 46,
                decoration: BoxDecoration(
                  gradient: AppGlossyGradients.porcelainSurface,
                  borderRadius: AppRadii.borderMd,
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
                  borderRadius: AppRadii.borderMd,
                  child: InkWell(
                    onTap: () => Navigator.pop(ctx),
                    borderRadius: AppRadii.borderMd,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(11),
                      child: const Stack(
                        alignment: Alignment.center,
                        children: [
                          Positioned.fill(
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
                              color: AppGlossyColors.navyHeading,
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
              child: hasEnoughCoins
                  ? AppButton(
                      label: 'Enter Lobby ($fee Coins)',
                      variant: AppButtonVariant.primary,
                      fullWidth: true,
                      glossy: true,
                      height: 46,
                      borderRadius: AppRadii.borderMd,
                      onPressed: () {
                        Navigator.pop(ctx);
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => MultiplayerArenaScreen(
                              arenaTitle: title,
                              subject: subject,
                              totalPlayers: maxPlayers,
                              entryFee: fee,
                              minPlayers: minPlayers,
                              commissionPercent: commissionPercent,
                              profile: widget.profile,
                              userCoins: widget.userCoins,
                              onCoinUpdate: (delta) {
                                widget.onCoinUpdate?.call(delta);
                                _loadBattleData();
                              },
                            ),
                          ),
                        );
                      },
                    )
                  : AppButton(
                      label: 'Add Coins',
                      variant: AppButtonVariant.primary,
                      fullWidth: true,
                      glossy: true,
                      height: 46,
                      backgroundColor: const Color(0xFF10B981),
                      foregroundColor: Colors.white,
                      borderRadius: AppRadii.borderMd,
                      onPressed: () {
                        Navigator.pop(ctx);
                        widget.onOpenWallet?.call();
                      },
                    ),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                _buildArenaStatTile(
                  icon: Icons.people_alt_rounded,
                  label: 'Min–Max',
                  value: '$minPlayers–$maxPlayers',
                  accent: AppColors.brandPrimary,
                ),
                const SizedBox(width: 10),
                _buildArenaStatTile(
                  icon: Icons.monetization_on_rounded,
                  label: 'Entry Fee',
                  value: '$fee Coins',
                  accent: const Color(0xFFF59E0B),
                ),
                const SizedBox(width: 10),
                _buildArenaStatTile(
                  icon: Icons.emoji_events_rounded,
                  label: 'Prize Pool',
                  value: '$minPrizePool+ Coins',
                  accent: const Color(0xFF10B981),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Container(
              decoration: AppGlossyDecorations.porcelainCard(
                radius: 18,
                accent: const Color(0xFF10B981),
                borderWidth: 1.6,
                topAlpha: 16,
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Stack(
                  children: [
                    const Positioned.fill(
                      child: GlossySheenOverlay(
                        heightFraction: 0.36,
                        opacity: 0.36,
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(15),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'How Live Multiplayer Works',
                            style: AppTypography.labelLarge.copyWith(
                              fontWeight: FontWeight.w900,
                              color: AppGlossyColors.navyHeading,
                            ),
                          ),
                          const SizedBox(height: 10),
                          _buildArenaRuleRow(
                            Icons.hourglass_top_rounded,
                            '45s waiting lobby: starts when $minPlayers+ players join, else 100% instant refund.',
                            accent: const Color(0xFF0EA5E9),
                          ),
                          const SizedBox(height: 9),
                          _buildArenaRuleRow(
                            Icons.bolt_rounded,
                            'Live Speed Scoring: faster correct answers earn more points (15 + seconds left).',
                            accent: const Color(0xFFF59E0B),
                          ),
                          const SizedBox(height: 13),
                          Text(
                            'Prize Distribution (${100 - commissionPercent}% of total entries)',
                            style: AppTypography.labelMedium.copyWith(
                              fontWeight: FontWeight.w900,
                              color: AppGlossyColors.navyHeading,
                            ),
                          ),
                          const SizedBox(height: 8),
                          _buildArenaRuleRow(
                            Icons.looks_one_rounded,
                            'Rank #1: 25% • Rank #2: 15% • Rank #3: 10% of prize pool.',
                            accent: const Color(0xFF10B981),
                          ),
                          const SizedBox(height: 8),
                          _buildArenaRuleRow(
                            Icons.groups_rounded,
                            'Ranks #4 – #20: remaining 50% shared equally (up to Top 20 winners; Top 3 in small lobbies).',
                            accent: const Color(0xFF8B5CF6),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (!hasEnoughCoins) ...[
              const SizedBox(height: 12),
              Container(
                decoration: AppGlossyDecorations.porcelainCard(
                  radius: 14,
                  accent: const Color(0xFFF59E0B),
                  borderWidth: 1.5,
                  topAlpha: 28,
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Stack(
                    children: [
                      const Positioned.fill(
                        child: GlossySheenOverlay(
                          heightFraction: 0.48,
                          opacity: 0.40,
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                        child: Row(
                          children: [
                            const GlossyIconPod(
                              icon: Icons.info_outline_rounded,
                              gradient: AppGlossyGradients.amber,
                              color: Color(0xFFD97706),
                              size: 24,
                              iconSize: 14,
                              circle: true,
                              showShadow: false,
                            ),
                            const SizedBox(width: 9),
                            Expanded(
                              child: Text(
                                'Need $fee coins to join (Balance: ${widget.userCoins} coins).',
                                style: AppTypography.bodySmall.copyWith(
                                  color: const Color(0xFF92400E),
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildArenaStatTile({
    required IconData icon,
    required String label,
    required String value,
    required Color accent,
  }) {
    return Expanded(
      child: Container(
        decoration: AppGlossyDecorations.porcelainCard(
          radius: 16,
          accent: accent,
          borderWidth: 1.6,
          topAlpha: 26,
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(14),
          child: Stack(
            alignment: Alignment.center,
            children: [
              const Positioned.fill(
                child: GlossySheenOverlay(
                  heightFraction: 0.44,
                  opacity: 0.40,
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    GlossyIconPod(
                      icon: icon,
                      gradient: AppGlossyGradients.glossyFromColor(accent),
                      color: accent,
                      size: 30,
                      iconSize: 16,
                      circle: true,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      value,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.labelLarge.copyWith(
                        fontWeight: FontWeight.w900,
                        color: AppGlossyColors.navyHeading,
                      ),
                    ),
                    const SizedBox(height: 1),
                    Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.bodySmall.copyWith(
                        color: AppGlossyColors.navyBody,
                        fontWeight: FontWeight.w600,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildArenaRuleRow(
    IconData icon,
    String text, {
    Color accent = const Color(0xFF10B981),
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 1),
          child: GlossyIconPod(
            icon: icon,
            gradient: AppGlossyGradients.glossyFromColor(accent),
            color: accent,
            size: 22,
            iconSize: 12.5,
            radius: 7,
            showShadow: false,
          ),
        ),
        const SizedBox(width: 9),
        Expanded(
          child: Text(
            text,
            style: AppTypography.bodySmall.copyWith(
              color: AppGlossyColors.navyBody,
              fontWeight: FontWeight.w600,
              height: 1.38,
            ),
          ),
        ),
      ],
    );
  }

  void _showInsufficientCoinsDialog(int requiredCoins) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: const [
            Icon(Icons.monetization_on_rounded, color: Color(0xFFF59E0B)),
            SizedBox(width: 8),
            Text('Insufficient Coins', style: TextStyle(fontWeight: FontWeight.w900)),
          ],
        ),
        content: Text(
          'You need $requiredCoins coins to enter this battle arena. Current balance: ${widget.userCoins} coins.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          AppButton(
            label: 'Add Coins',
            size: AppButtonSize.small,
            variant: AppButtonVariant.primary,
            glossy: true,
            backgroundColor: const Color(0xFF10B981),
            foregroundColor: Colors.white,
            onPressed: () {
              Navigator.pop(context);
              widget.onOpenWallet?.call();
            },
          ),
        ],
      ),
    );
  }

  // --- Custom Room Dialog ---
  void _openCustomRoomDialog({bool initialCreateTab = true}) {
    if (!FeatureFlagsRepository().isEnabled('multiplayer_battle')) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('⚠️ Custom Rooms & Multiplayer are currently paused by administrator.'),
          backgroundColor: Color(0xFFD97706),
        ),
      );
      return;
    }
    AppBottomSheet.show(
      context: context,
      builder: (context) => _CustomRoomDialog(
        userCoins: widget.userCoins,
        userId: widget.profile.id,
        hostName: widget.profile.name,
        initialCreateTab: initialCreateTab,
        onRoomCreated: (battleId, roomCode, fee, subject, chapter, qCount, timerSecs) {
          Navigator.pop(context);
          _showRoomCreatedLobbyDialog(
            battleId,
            roomCode,
            fee,
            subject: subject,
            chapter: chapter,
            questionCount: qCount,
            timerSeconds: timerSecs,
          );
        },
        onJoinRoom: (session, entryFee) async {
          Navigator.pop(context);
          if (entryFee > 0) {
            widget.onCoinUpdate?.call(-entryFee);
          }
          await Navigator.of(this.context).push(
            MaterialPageRoute(
              builder: (_) => LiveArenaScreen(
                initialSession: session,
                userCoins: widget.userCoins - entryFee,
                userProfile: widget.profile,
                onCoinUpdate: (coinsDelta) {
                  widget.onCoinUpdate?.call(coinsDelta);
                  _loadBattleData();
                },
              ),
            ),
          );
          if (mounted) _loadBattleData();
        },
      ),
    );
  }

  Future<void> _showRoomCreatedLobbyDialog(
    String battleId,
    String roomCode,
    int fee, {
    String subject = 'All Subjects',
    String chapter = 'All Chapters',
    int questionCount = 5,
    int timerSeconds = 15,
  }) async {
    final topicLabel = (chapter != 'All Chapters' && chapter.isNotEmpty)
        ? '$subject ($chapter)'
        : subject;
    final feeLabel = fee == 0 ? 'Free' : '$fee Coins';
    var enteredArena = false;

    await AppBottomSheet.show(
      context: context,
      builder: (ctx) => AppBottomSheet(
        title: 'Custom Room Ready!',
        subtitle: '$topicLabel • $questionCount Qs • ${timerSeconds}s/Q • $feeLabel',
        leadingIcon: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: const Color(0xFFFFF7ED),
            borderRadius: AppRadii.borderMd,
            border: Border.all(
              color: const Color(0xFFF97316).withValues(alpha: 0.25),
            ),
          ),
          child: const Icon(
            Icons.meeting_room_rounded,
            color: Color(0xFFF97316),
            size: 20,
          ),
        ),
        showCloseButton: false,
        bottomAction: Row(
          children: [
            Expanded(
              child: AppButton(
                label: 'Close',
                variant: AppButtonVariant.outlined,
                fullWidth: true,
                borderRadius: AppRadii.borderMd,
                onPressed: () => Navigator.pop(ctx),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              flex: 2,
              child: AppButton(
                label: 'Enter Arena',
                variant: AppButtonVariant.primary,
                fullWidth: true,
                glossy: true,
                backgroundColor: const Color(0xFFF97316),
                foregroundColor: Colors.white,
                borderRadius: AppRadii.borderMd,
                onPressed: () {
                  enteredArena = true;
                  Navigator.pop(ctx);
                  _startMatchmaking(
                    battleType: 'Custom Room ($roomCode)',
                    entryFee: fee,
                    existingBattleId: battleId,
                    disableBotFallback: true,
                  );
                },
              ),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Share this code with your friend to play together:',
              textAlign: TextAlign.center,
              style: AppTypography.bodyMedium.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF7ED),
                borderRadius: AppRadii.borderLg,
                border: Border.all(
                  color: const Color(0xFFF97316).withValues(alpha: 0.6),
                  width: 1.5,
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    roomCode,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w900,
                      color: Color(0xFFEA580C),
                      letterSpacing: 3,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Material(
                    color: Colors.white,
                    borderRadius: AppRadii.borderSm,
                    child: InkWell(
                      borderRadius: AppRadii.borderSm,
                      onTap: () {
                        Clipboard.setData(ClipboardData(text: roomCode));
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Room code copied!'),
                            duration: Duration(seconds: 1),
                          ),
                        );
                      },
                      child: const Padding(
                        padding: EdgeInsets.all(8),
                        child: Icon(
                          Icons.copy_rounded,
                          color: Color(0xFFEA580C),
                          size: 20,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            AppButton(
              label: 'Share on WhatsApp',
              variant: AppButtonVariant.primary,
              fullWidth: true,
              glossy: true,
              backgroundColor: const Color(0xFF25D366),
              foregroundColor: Colors.white,
              borderRadius: AppRadii.borderMd,
              leadingIcon: const Icon(
                Icons.share_rounded,
                size: 18,
                color: Colors.white,
              ),
              onPressed: () {
                final text =
                    'Hey! Challenge me in a Quiz Battle on Rankearn ⚔️!\n'
                    'Room Code: $roomCode (Entry: $feeLabel)\n'
                    'Open app and enter code to play: https://rankearn.in/battle';
                Clipboard.setData(ClipboardData(text: text));
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Invite copied! Share on WhatsApp!'),
                    backgroundColor: Color(0xFF25D366),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );

    if (!enteredArena) {
      BattleRepository().cancelWaitingBattle(battleId: battleId);
    }
  }

  // --- Leaderboard Modal (Tokenized AppBottomSheet) ---
  void _openLeaderboardModal() {
    AppLeaderboardSheet.show(
      context: context,
      title: 'Battle Leaderboard',
      subtitle: 'Top quiz battle champions ranked by coins',
      entries: _topPlayers
          .map(
            (p) => AppLeaderboardEntry(
              rank: p.rank,
              name: p.name,
              score: p.score,
              avatarUrl: p.avatarUrl,
            ),
          )
          .toList(),
      emptyTitle: 'No leaderboard data available yet',
      emptySubtitle: 'Rankings will appear as players win quiz battles.',
    );
  }

  // --- Missions Modal ---
  void _openMissionsModal() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.70,
        decoration: const BoxDecoration(
          gradient: AppGlossyGradients.porcelainSurface,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: const [
                    Icon(Icons.track_changes_rounded, color: Color(0xFF2587F8)),
                    SizedBox(width: 8),
                    Text(
                      'All Daily Missions',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                        color: Color(0xFF111A4B),
                      ),
                    ),
                  ],
                ),
                IconButton(
                  icon: const Icon(Icons.close_rounded),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
            const Divider(),
            Expanded(
              child: ListView.separated(
                physics: const BouncingScrollPhysics(),
                itemCount: _missions.length,
                separatorBuilder: (context, index) => const SizedBox(height: 8),
                itemBuilder: (context, index) {
                  final m = _missions[index];
                  return BattleMissionCard(
                    icon: _getMissionIcon(m.iconKey),
                    iconColor: _getMissionIconColor(m.iconKey),
                    iconBgColor: _getMissionIconBg(m.iconKey),
                    title: m.title,
                    currentProgress: m.currentProgress,
                    targetProgress: m.targetProgress,
                    rewardCoins: m.rewardCoins,
                    isClaimed: m.isClaimed,
                    onClaim: () {
                      Navigator.pop(context);
                      _claimMissionReward(m);
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _claimMissionReward(BattleMissionModel m) async {
    final res = await _repository.claimDailyMissionReward(
      userId: widget.profile.id,
      mission: m,
    );
    if (!mounted) return;
    if (res is Success<int>) {
      widget.onCoinUpdate?.call(m.rewardCoins);
      setState(() {
        final index = _missions.indexWhere((item) => item.id == m.id);
        if (index != -1) {
          _missions[index] = _missions[index].copyWith(isClaimed: true);
        }
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('+${m.rewardCoins} coins added to your wallet!'),
          backgroundColor: const Color(0xFF10B981),
        ),
      );
    } else if (res is Failure<int>) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(res.message),
          backgroundColor: const Color(0xFFD97706),
        ),
      );
    }
  }

  IconData _getMissionIcon(String key) {
    switch (key) {
      case 'swords':
        return Icons.sports_esports_rounded;
      case 'trophy':
        return Icons.emoji_events_rounded;
      case 'chart':
        return Icons.bar_chart_rounded;
      default:
        return Icons.groups_rounded;
    }
  }

  Color _getMissionIconColor(String key) {
    switch (key) {
      case 'swords':
        return const Color(0xFF3B82F6);
      case 'trophy':
        return const Color(0xFFF59E0B);
      case 'chart':
        return const Color(0xFF10B981);
      default:
        return const Color(0xFF0284C7);
    }
  }

  Color _getMissionIconBg(String key) {
    switch (key) {
      case 'swords':
        return const Color(0xFFEFF6FF);
      case 'trophy':
        return const Color(0xFFFEF3C7);
      case 'chart':
        return const Color(0xFFD1FAE5);
      default:
        return const Color(0xFFE0F2FE);
    }
  }

  void _openRewardsModal() {
    AppBottomSheet.show(
      context: context,
      builder: (ctx) => AppBottomSheet(
        title: '1v1 Battle Rewards',
        subtitle: 'Win coins, badges, passes & verified certificates',
        glossy: true,
        accentColor: const Color(0xFFF59E0B),
        leadingIcon: const GlossyIconPod(
          icon: Icons.military_tech_rounded,
          gradient: AppGlossyGradients.amber,
          color: Color(0xFFF59E0B),
          size: 40,
          iconSize: 21,
          radius: 12,
        ),
        showCloseButton: false,
        child: Padding(
          padding: const EdgeInsets.only(top: 4, bottom: 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildGlossyRewardCard(
                icon: Icons.monetization_on_rounded,
                accent: const Color(0xFFF59E0B),
                gradient: AppGlossyGradients.amber,
                title: 'Instant Coins',
                subtitle: 'Earn 50 to 100+ coins on each 1v1 battle victory!',
              ),
              const SizedBox(height: 10),
              _buildGlossyRewardCard(
                icon: Icons.emoji_events_rounded,
                accent: const Color(0xFFEA580C),
                gradient: AppGlossyGradients.glossyFromColor(const Color(0xFFEAB308)),
                title: 'Rank Badges',
                subtitle: 'Climb divisions from Bronze up to Grandmaster.',
              ),
              const SizedBox(height: 10),
              _buildGlossyRewardCard(
                icon: Icons.card_giftcard_rounded,
                accent: const Color(0xFF7D22E8),
                gradient: AppGlossyGradients.purple,
                title: 'Exciting Prizes & Passes',
                subtitle: 'Top performers receive special gifts and tournament entries.',
              ),
              const SizedBox(height: 10),
              _buildGlossyRewardCard(
                icon: Icons.workspace_premium_rounded,
                accent: const Color(0xFF0677E8),
                gradient: AppGlossyGradients.blue,
                title: 'Verified Certificates',
                subtitle: 'Showcase verified Rankearn academic competition skill.',
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGlossyRewardCard({
    required IconData icon,
    required Color accent,
    required LinearGradient gradient,
    required String title,
    required String subtitle,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        gradient: AppGlossyGradients.tintedPorcelain(accent, topAlpha: 20),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.92),
          width: 1.4,
        ),
        boxShadow: [
          BoxShadow(
            color: accent.withValues(alpha: 0.10),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
          const BoxShadow(
            color: Color(0x0D182258),
            blurRadius: 4,
            offset: Offset(0, 1),
          ),
        ],
      ),
      child: Row(
        children: [
          GlossyIconPod(
            icon: icon,
            gradient: gradient,
            color: accent,
            size: 40,
            iconSize: 20,
            radius: 12,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 14,
                    color: AppGlossyColors.navyHeading,
                    letterSpacing: -0.1,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: 12.2,
                    fontWeight: FontWeight.w500,
                    color: AppGlossyColors.navyBody,
                    height: 1.32,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRightSidebar() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // 1. Today's Goal
        const AppSectionHeader(
          title: "Today's Goal",
          icon: Icons.flag_rounded,
          iconColor: Color(0xFF2587F8),
        ),
        const SizedBox(height: 10),
        TodayGoalCard(
          completed: _stats.battlesPlayed.clamp(0, 5),
          target: 5,
          unitLabel: 'Battles',
          subtitle: 'Complete 5 battles today to earn 50 coins!',
          onTap: () => _startMatchmaking(battleType: 'Quick Battle', entryFee: 50),
        ),
        const SizedBox(height: 18),

        // 2. Daily Streak
        DailyStreakCard(
          streakDays: 7,
          completedDays: 5,
          onTap: () {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('7-Day Streak Active! Keep battling daily for bonus rewards.'),
                backgroundColor: Color(0xFFF97316),
              ),
            );
          },
        ),
        const SizedBox(height: 18),

        // 3. Weekly Leaderboard (Real Supabase Top Players)
        if (_topPlayers.isNotEmpty) ...[
          WeeklyLeaderboardCard(
            title: 'Weekly Leaderboard',
            topUsers: List.generate(_topPlayers.take(5).length, (index) {
              final p = _topPlayers[index];
              const palette = [
                Color(0xFF3B82F6),
                Color(0xFFEC4899),
                Color(0xFFF59E0B),
                Color(0xFF10B981),
                Color(0xFF8B5CF6),
              ];
              final initial = p.name.trim().isNotEmpty
                  ? p.name.trim()[0].toUpperCase()
                  : 'P';
              return {
                'rank': p.rank,
                'name': p.name,
                'coins': p.score,
                'avatarUrl': p.avatarUrl,
                'avatarColor': palette[index % palette.length],
                'initial': initial,
              };
            }),
            onViewAll: _openLeaderboardModal,
            onUserTap: (user) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    '${user['name']} • Rank #${user['rank']} with ${user['coins']} coins',
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 18),
        ],

        // 4. Top Battle Rewards
        BattleTopRewardsCard(
          onViewAll: _openRewardsModal,
          onRewardTap: (rewardType) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('$rewardType: Win exciting rewards in 1v1 battles!'),
                backgroundColor: const Color(0xFFF43F5E),
              ),
            );
          },
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isDesktop = constraints.maxWidth >= 990;
        final isTablet = constraints.maxWidth >= 640 && constraints.maxWidth < 990;

        final mainContent = Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // 1. Hero Banner
            BattleHeroBanner(
              onStartBattle: () => _startMatchmaking(battleType: 'Quick Battle', entryFee: 50),
            ),
            const SizedBox(height: 18),

            // 2. Battle Statistics (4 Cards)
            BattleMetricsRow(
              playersOnline: '${_stats.playersOnline}',
              battlesPlayed: '${_stats.battlesPlayed}',
              yourWins: '${_stats.yourWins}',
              winRate: '${_stats.winRatePercent}%',
            ),
            const SizedBox(height: 18),

            // 3. Battle Navigation Tabs
            BattleNavigationTabs(
              selectedTab: _selectedTab,
              onTabSelected: (tab) {
                if (tab == BattleNavTab.customRoom) {
                  _openCustomRoomDialog();
                } else if (tab == BattleNavTab.twoPlayers) {
                  _openMultiplayerArena();
                } else {
                  setState(() => _selectedTab = tab);
                }
              },
            ),
            const SizedBox(height: 20),

            // 4. Tab Content: If History is selected, show History; else show Choose Battle Type
            if (_selectedTab == BattleNavTab.history) ...[
              _buildHistorySection(),
            ] else ...[
              if (_openBattles.isNotEmpty) ...[
                AppSectionHeader(
                  title: 'Open Battles & Challenges',
                  icon: Icons.sports_kabaddi_rounded,
                  iconColor: const Color(0xFF7C3AED),
                  actionLabel: 'Refresh',
                  onAction: _loadBattleData,
                ),
                const SizedBox(height: 12),
                _buildOpenBattlesList(),
                const SizedBox(height: 22),
              ],

              // A. Choose Battle Type Section
              const AppSectionHeader(
                title: 'Choose Battle Type',
                icon: Icons.bolt_rounded,
                iconColor: Color(0xFF2587F8),
              ),
              const SizedBox(height: 12),
              _buildBattleTypeCards(isDesktop, isTablet),
              const SizedBox(height: 24),

              // B. Top Players Section (Pure-Vector Crown & Ribbon Panel)
              if (_topPlayers.isNotEmpty) ...[
                BattleTopPlayersPanel(
                  players: _topPlayers.take(4).map((p) {
                    return BattleTopPlayerItem(
                      rank: p.rank,
                      name: p.name,
                      coins: p.score,
                      avatarUrl: p.avatarUrl,
                      onTap: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              '${p.name} • Rank #${p.rank} with ${p.score} coins',
                            ),
                          ),
                        );
                      },
                    );
                  }).toList(),
                  onViewAll: _openLeaderboardModal,
                ),
                const SizedBox(height: 24),
              ],

              // C. Daily Battle Mission Section (Pure-Vector Purple Header + Dual-Coin Panel)
              if (_missions.isNotEmpty)
                BattleDailyMissionsPanel(
                  missions: _missions.take(4).map((m) {
                    return BattleDailyMissionItem(
                      title: m.title,
                      currentProgress: m.currentProgress,
                      targetProgress: m.targetProgress,
                      rewardCoins: m.rewardCoins,
                      icon: _getMissionIcon(m.iconKey),
                      isClaimed: m.isClaimed,
                      onClaim: () => _claimMissionReward(m),
                    );
                  }).toList(),
                  onViewAll: _openMissionsModal,
                ),
            ],
          ],
        );

        final rightSidebar = _buildRightSidebar();

        return SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: AppSpacing.pagePadding(context),
          child: isDesktop
              ? Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Main Column (70%)
                    Expanded(
                      flex: 70,
                      child: mainContent,
                    ),
                    const SizedBox(width: 24),
                    // Right Sidebar (30%)
                    Expanded(
                      flex: 30,
                      child: rightSidebar,
                    ),
                  ],
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    mainContent,
                    const SizedBox(height: 24),
                    rightSidebar,
                  ],
                ),
        );
      },
    );
  }

  // --- Open Admin / Waiting Battles List ---
  Widget _buildOpenBattlesList() {
    return Column(
      children: _openBattles.take(4).map((battle) {
        final isInvited = battle.isAssignedTo(widget.profile.id);
        final prizeCoins = battle.entryFee > 0 ? battle.entryFee * 2 : 0;
        return Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.all(14),
          decoration: AppGlossyDecorations.porcelainCard(
            radius: 18,
            accent: const Color(0xFF7C3AED),
            borderWidth: 1.6,
            topAlpha: 20,
          ),
          child: Row(
            children: [
              const GlossyIconPod(
                icon: Icons.bolt_rounded,
                gradient: AppGlossyGradients.purple,
                color: Color(0xFF7C3AED),
                size: 40,
                iconSize: 20,
                circle: true,
                showShadow: false,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            '1v1 vs ${battle.creatorName}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w800,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: isInvited
                                ? const Color(0xFFDCFCE7)
                                : const Color(0xFFEFF6FF),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            isInvited ? 'ASSIGNED' : 'OPEN',
                            style: TextStyle(
                              fontSize: 9.5,
                              fontWeight: FontWeight.w800,
                              color: isInvited
                                  ? const Color(0xFF15803D)
                                  : const Color(0xFF2563EB),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      battle.entryFee > 0
                          ? 'Entry: ${battle.entryFee} Coins • Win: $prizeCoins Coins'
                          : 'Free Practice Match',
                      style: const TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              AppButton(
                label: 'Join',
                size: AppButtonSize.small,
                variant: AppButtonVariant.primary,
                glossy: true,
                backgroundColor: const Color(0xFF7C3AED),
                foregroundColor: Colors.white,
                borderRadius: BorderRadius.circular(10),
                onPressed: _isJoiningBattle ? null : () => _joinOpenBattle(battle),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  // --- Choose Battle Type Cards Grid ---
  Widget _buildBattleTypeCards(bool isDesktop, bool isTablet) {
    final quickCard = BattleTypeCard.quick(
      onPlay: () => _startMatchmaking(battleType: 'Quick Battle', entryFee: 50),
    );
    final rankedCard = BattleTypeCard.ranked(
      onPlay: () => _startMatchmaking(battleType: 'Ranked Battle', entryFee: 100),
    );
    final friendsCard = BattleTypeCard.friends(
      onCreateRoom: () => _openCustomRoomDialog(initialCreateTab: true),
      onJoinRoom: () => _openCustomRoomDialog(initialCreateTab: false),
    );

    if (isDesktop) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: quickCard),
          const SizedBox(width: 14),
          Expanded(child: rankedCard),
          const SizedBox(width: 14),
          Expanded(child: friendsCard),
        ],
      );
    }

    if (isTablet) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: quickCard),
          const SizedBox(width: 10),
          Expanded(child: rankedCard),
          const SizedBox(width: 10),
          Expanded(child: friendsCard),
        ],
      );
    }

    // Mobile vertical stack
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        quickCard,
        const SizedBox(height: 12),
        rankedCard,
        const SizedBox(height: 12),
        friendsCard,
      ],
    );
  }

  // --- Battle History Section ---
  Widget _buildHistorySection() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const GlossySectionHeader(
            icon: Icons.history_rounded,
            gradient: AppGlossyGradients.purple,
            accentColor: Color(0xFF7C3AED),
            title: 'Recent Battle History',
          ),
          const SizedBox(height: 12),
          if (_history.isEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 28),
              decoration: AppGlossyDecorations.porcelainCard(
                radius: 20,
                accent: const Color(0xFF7C3AED),
                topAlpha: 14,
              ),
              child: const Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  GlossyIconPod(
                    icon: Icons.sports_esports_rounded,
                    gradient: AppGlossyGradients.purple,
                    color: Color(0xFF7C3AED),
                    size: 48,
                    iconSize: 24,
                    circle: true,
                    showShadow: true,
                  ),
                  SizedBox(height: 10),
                  Text(
                    'No battles played yet',
                    style: TextStyle(
                      color: AppGlossyColors.navyHeading,
                      fontSize: 14.5,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    'Start your first 1v1 battle now!',
                    style: TextStyle(
                      color: AppGlossyColors.navyBody,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            )
          else
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              padding: const EdgeInsets.only(top: 2, bottom: 8),
              itemCount: _history.length,
              separatorBuilder: (context, index) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final h = _history[index];
                final isWon = h.result == 'Won';
                final isDraw = !isWon &&
                    (h.result.toLowerCase() == 'draw' ||
                        h.myScore == h.opponentScore);

                final Color accent = isWon
                    ? const Color(0xFF10B981)
                    : isDraw
                        ? const Color(0xFFF59E0B)
                        : const Color(0xFFE11D48);
                final LinearGradient podGradient = isWon
                    ? AppGlossyGradients.emerald
                    : isDraw
                        ? AppGlossyGradients.amber
                        : AppGlossyGradients.crimson;
                final IconData statusIcon = isWon
                    ? Icons.emoji_events_rounded
                    : isDraw
                        ? Icons.handshake_rounded
                        : Icons.close_rounded;
                final Color pillText = isWon
                    ? const Color(0xFF047857)
                    : isDraw
                        ? const Color(0xFFB45309)
                        : const Color(0xFFBE123C);
                final List<Color> pillColors = isWon
                    ? const [Color(0xFFECFDF5), Color(0xFFD1FAE5)]
                    : isDraw
                        ? const [Color(0xFFFFFBEB), Color(0xFFFEF3C7)]
                        : const [Color(0xFFFFF1F2), Color(0xFFFFE4E6)];
                final String coinLabel = isWon
                    ? '+${h.coinsDelta} Coins'
                    : isDraw
                        ? '${h.coinsDelta} Coins'
                        : '${h.coinsDelta} Coins';

                return Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        const Color(0xFFFFFFFF),
                        Color.alphaBlend(
                          accent.withAlpha(isWon ? 14 : 16),
                          Colors.white,
                        ),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: Colors.white,
                      width: 1.6,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: accent.withValues(alpha: 0.12),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                      const BoxShadow(
                        color: Color(0x0D0F172A),
                        blurRadius: 4,
                        offset: Offset(0, 1.5),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(16.4),
                    child: Stack(
                      children: [
                        const Positioned.fill(
                          child: IgnorePointer(
                            child: GlossySheenOverlay(
                              heightFraction: 0.44,
                              opacity: 0.36,
                            ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 13,
                            vertical: 11,
                          ),
                          child: Row(
                            children: [
                              GlossyIconPod(
                                icon: statusIcon,
                                gradient: podGradient,
                                color: accent,
                                size: 42,
                                iconSize: 21,
                                circle: true,
                                showShadow: true,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'vs ${h.opponentName}',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontSize: 13.8,
                                        fontWeight: FontWeight.w900,
                                        color: AppGlossyColors.navyHeading,
                                      ),
                                    ),
                                    const SizedBox(height: 3),
                                    Text(
                                      '${h.battleType} • ${h.dateString}',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontSize: 11.2,
                                        fontWeight: FontWeight.w600,
                                        color: AppGlossyColors.navyBody,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(
                                    '${h.myScore} - ${h.opponentScore}',
                                    style: const TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w900,
                                      color: AppGlossyColors.navyHeading,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 9,
                                      vertical: 3,
                                    ),
                                    decoration: BoxDecoration(
                                      gradient: LinearGradient(
                                        begin: Alignment.topCenter,
                                        end: Alignment.bottomCenter,
                                        colors: pillColors,
                                      ),
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(
                                        color: Colors.white,
                                        width: 1.1,
                                      ),
                                      boxShadow: [
                                        BoxShadow(
                                          color: accent.withValues(alpha: 0.14),
                                          blurRadius: 4,
                                          offset: const Offset(0, 1.5),
                                        ),
                                      ],
                                    ),
                                    child: Text(
                                      coinLabel,
                                      style: TextStyle(
                                        fontSize: 10.8,
                                        fontWeight: FontWeight.w900,
                                        color: pillText,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
        ],
      ),
    );
  }
}

/// Matchmaking Dialog with live animated search & opponent found countdown
class _MatchmakingDialog extends StatefulWidget {
  final String battleType;
  final int entryFee;
  final String playerName;
  final void Function(String opponentName) onMatchFound;
  final VoidCallback onCancel;

  const _MatchmakingDialog({
    required this.battleType,
    required this.entryFee,
    required this.playerName,
    required this.onMatchFound,
    required this.onCancel,
  });

  @override
  State<_MatchmakingDialog> createState() => _MatchmakingDialogState();
}

class _MatchmakingDialogState extends State<_MatchmakingDialog>
    with SingleTickerProviderStateMixin {
  late AnimationController _animController;
  Timer? _searchDelayTimer;
  Timer? _countdownTimer;
  int _countdown = 3;
  bool _opponentFound = false;
  final String _foundOpponent = 'Amit Verma (Rank #4)';

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat();

    // Simulate search -> opponent found -> countdown -> launch
    _searchDelayTimer = Timer(const Duration(milliseconds: 1600), () {
      if (!mounted) return;
      setState(() => _opponentFound = true);

      _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
        if (!mounted) return;
        if (_countdown > 1) {
          setState(() => _countdown--);
        } else {
          timer.cancel();
          widget.onMatchFound(_foundOpponent);
        }
      });
    });
  }

  @override
  void dispose() {
    _animController.dispose();
    _searchDelayTimer?.cancel();
    _countdownTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.all(24),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
        decoration: BoxDecoration(
          color: const Color(0xFF0F0728),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: const Color(0xFF8B5CF6).withValues(alpha: 0.4), width: 1.5),
          boxShadow: const [
            BoxShadow(
              color: Color(0x66000000),
              blurRadius: 24,
              offset: Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Glowing Radar / Battle Icon
            RotationTransition(
              turns: _opponentFound ? const AlwaysStoppedAnimation(0) : _animController,
              child: Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const RadialGradient(
                    colors: [Color(0xFF8B5CF6), Color(0xFF1B0E54)],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF8B5CF6).withValues(alpha: 0.5),
                      blurRadius: 18,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Center(
                  child: Icon(
                    _opponentFound ? Icons.verified_rounded : Icons.sports_esports_rounded,
                    color: _opponentFound ? const Color(0xFFFFD633) : Colors.white,
                    size: 38,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Title
            Text(
              _opponentFound ? 'Opponent Found!' : 'Searching Opponent...',
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w900,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 6),

            // Subtitle
            Text(
              _opponentFound
                  ? 'Matched with $_foundOpponent'
                  : 'Matching with skilled players in ${widget.battleType}',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w500,
                color: Color(0xFFCBD5E1),
              ),
            ),
            const SizedBox(height: 16),

            // Countdown / Entry Fee
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                _opponentFound
                    ? 'Starting in $_countdown...'
                    : 'Entry Fee: ${widget.entryFee} Coins',
                style: TextStyle(
                  fontSize: _opponentFound ? 15 : 12.5,
                  fontWeight: FontWeight.w900,
                  color: _opponentFound ? const Color(0xFFFFD633) : Colors.white,
                ),
              ),
            ),
            const SizedBox(height: 22),

            // Cancel Button
            if (!_opponentFound)
              TextButton(
                onPressed: widget.onCancel,
                child: const Text(
                  'Cancel Matchmaking',
                  style: TextStyle(
                    color: Color(0xFFF43F5E),
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Custom Room creation / join dialog
class _CustomRoomDialog extends StatefulWidget {
  final int userCoins;
  final String userId;
  final String hostName;
  final bool initialCreateTab;
  final void Function(
    String battleId,
    String roomCode,
    int fee,
    String subject,
    String chapter,
    int questionCount,
    int timerSeconds,
  ) onRoomCreated;
  final Future<void> Function(BattleSession session, int entryFee) onJoinRoom;

  const _CustomRoomDialog({
    required this.userCoins,
    required this.userId,
    required this.hostName,
    this.initialCreateTab = true,
    required this.onRoomCreated,
    required this.onJoinRoom,
  });

  @override
  State<_CustomRoomDialog> createState() => _CustomRoomDialogState();
}

class _CustomRoomDialogState extends State<_CustomRoomDialog> {
  int _selectedFee = 20;
  int _selectedQuestions = 5;
  int _selectedTimerSeconds = 15;
  String _selectedSubject = 'All Subjects';
  String _selectedChapter = 'All Chapters';
  List<String> _subjects = ['All Subjects'];
  List<String> _chapters = ['All Chapters'];
  final TextEditingController _codeController = TextEditingController();
  late bool _isCreateTab;
  bool _isSubmitting = false;
  String? _errorMsg;

  @override
  void initState() {
    super.initState();
    _isCreateTab = widget.initialCreateTab;
    _loadSubjects();
  }

  Future<void> _loadSubjects() async {
    final list = await BattleRepository().getAvailableBattleSubjects();
    if (!mounted) return;
    setState(() {
      _subjects = list;
      if (!_subjects.contains(_selectedSubject)) {
        _selectedSubject = _subjects.first;
      }
    });
    await _loadChapters(_selectedSubject);
  }

  Future<void> _loadChapters(String subject) async {
    final list = await BattleRepository().getAvailableBattleChapters(
      subject: subject,
    );
    if (!mounted) return;
    setState(() {
      _chapters = list;
      if (!_chapters.contains(_selectedChapter)) {
        _selectedChapter = 'All Chapters';
      }
    });
  }

  Future<void> _handleCreateRoom() async {
    if (_isSubmitting) return;
    if (widget.userCoins < _selectedFee) {
      setState(() => _errorMsg = 'Insufficient coins! Need $_selectedFee Coins.');
      return;
    }
    setState(() {
      _isSubmitting = true;
      _errorMsg = null;
    });
    final res = await BattleRepository().createCustomRoom(
      entryFee: _selectedFee,
      hostName: widget.hostName,
      userId: widget.userId,
      subject: _selectedSubject,
      chapter: _selectedChapter,
      questionCount: _selectedQuestions,
      timerSeconds: _selectedTimerSeconds,
    );
    if (!mounted) return;
    setState(() => _isSubmitting = false);
    if (res is Success<Map<String, dynamic>>) {
      final battleId = res.data['battle_id']?.toString() ?? '';
      final roomCode = res.data['room_code']?.toString() ?? '';
      widget.onRoomCreated(
        battleId,
        roomCode,
        _selectedFee,
        _selectedSubject,
        _selectedChapter,
        _selectedQuestions,
        _selectedTimerSeconds,
      );
    } else if (res is Failure<Map<String, dynamic>>) {
      setState(() => _errorMsg = res.message);
    }
  }

  Future<void> _handleJoinRoom() async {
    if (_isSubmitting) return;
    final code = _codeController.text.trim().toUpperCase();
    if (code.isEmpty) {
      setState(() => _errorMsg = 'Please enter a room code.');
      return;
    }
    setState(() {
      _isSubmitting = true;
      _errorMsg = null;
    });
    final res = await BattleRepository().joinCustomRoomByCode(
      roomCode: code,
      userId: widget.userId,
      playerName: widget.hostName,
      userCoins: widget.userCoins,
    );
    if (!mounted) return;
    setState(() => _isSubmitting = false);
    if (res is Success<BattleSession>) {
      await widget.onJoinRoom(res.data, res.data.entryFee);
    } else if (res is Failure<BattleSession>) {
      setState(() => _errorMsg = res.message);
    }
  }

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: AppBottomSheet(
        glossy: true,
        accentColor: const Color(0xFFF97316),
        title: 'Custom Battle Room',
        subtitle: 'Create a private 1v1 room or join with code',
        leadingIcon: const GlossyIconPod(
          icon: Icons.meeting_room_rounded,
          gradient: AppGlossyGradients.amber,
          color: Color(0xFFF57C08),
          size: 38,
          iconSize: 20,
          radius: 12,
        ),
        showCloseButton: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            // Tab switch: Create vs Join
            Row(
              children: [
                Expanded(
                  child: _buildModalTabButton(
                    label: 'Create Room',
                    isSelected: _isCreateTab,
                    onTap: () => setState(() => _isCreateTab = true),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _buildModalTabButton(
                    label: 'Join Room',
                    isSelected: !_isCreateTab,
                    onTap: () => setState(() => _isCreateTab = false),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            if (_isCreateTab) ...[
              _buildSectionLabel(
                icon: Icons.menu_book_outlined,
                text: 'Subject',
              ),
              const SizedBox(height: 8),
              Container(
                decoration: AppGlossyDecorations.porcelainCard(
                  radius: 12,
                  borderWidth: 1.4,
                ),
                child: AppDropdown<String>.simple(
                  value: _subjects.contains(_selectedSubject)
                      ? _selectedSubject
                      : 'All Subjects',
                  items: _subjects,
                  prefixIcon: const Icon(
                    Icons.menu_book_rounded,
                    size: 18,
                    color: Color(0xFFF97316),
                  ),
                  fillColor: Colors.transparent,
                  borderColor: Colors.transparent,
                  focusedBorderColor: const Color(0xFFF97316),
                  borderRadius: BorderRadius.circular(12),
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: AppGlossyColors.navyHeading,
                  ),
                  onChanged: (val) {
                    if (val != null) {
                      setState(() {
                        _selectedSubject = val;
                        _selectedChapter = 'All Chapters';
                      });
                      _loadChapters(val);
                    }
                  },
                ),
              ),
              if (_selectedSubject != 'All Subjects') ...[
                const SizedBox(height: 12),
                _buildSectionLabel(
                  icon: Icons.topic_outlined,
                  text: 'Chapter / Topic',
                ),
                const SizedBox(height: 8),
                Container(
                  decoration: AppGlossyDecorations.porcelainCard(
                    radius: 12,
                    borderWidth: 1.4,
                  ),
                  child: AppDropdown<String>.simple(
                    value: _chapters.contains(_selectedChapter)
                        ? _selectedChapter
                        : 'All Chapters',
                    items: _chapters,
                    prefixIcon: const Icon(
                      Icons.topic_rounded,
                      size: 18,
                      color: Color(0xFFF97316),
                    ),
                    fillColor: Colors.transparent,
                    borderColor: Colors.transparent,
                    focusedBorderColor: const Color(0xFFF97316),
                    borderRadius: BorderRadius.circular(12),
                    style: const TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: AppGlossyColors.navyHeading,
                    ),
                    onChanged: (val) {
                      if (val != null) setState(() => _selectedChapter = val);
                    },
                  ),
                ),
              ],
              const SizedBox(height: 12),

              _buildSectionLabel(
                icon: Icons.assignment_outlined,
                text: 'No. of Questions',
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  for (int i = 0; i < 4; i++) ...[
                    if (i > 0) const SizedBox(width: 8),
                    Expanded(
                      child: _buildChoiceChip(
                        label: '${[5, 10, 15, 20][i]} Qs',
                        isSelected: _selectedQuestions == [5, 10, 15, 20][i],
                        onTap: () => setState(
                          () => _selectedQuestions = [5, 10, 15, 20][i],
                        ),
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 14),

              _buildSectionLabel(
                icon: Icons.timer_outlined,
                text: 'Timer per Question',
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  for (int i = 0; i < 4; i++) ...[
                    if (i > 0) const SizedBox(width: 8),
                    Expanded(
                      child: _buildChoiceChip(
                        label: '${[10, 15, 20, 30][i]}s',
                        isSelected: _selectedTimerSeconds == [10, 15, 20, 30][i],
                        onTap: () => setState(
                          () => _selectedTimerSeconds = [10, 15, 20, 30][i],
                        ),
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 14),

              _buildSectionLabel(
                icon: Icons.monetization_on_outlined,
                text: 'Entry Fee per Player',
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  for (int i = 0; i < 3; i++) ...[
                    if (i > 0) const SizedBox(width: 8),
                    Expanded(
                      child: _buildChoiceChip(
                        label: [0, 10, 20][i] == 0 ? 'Free' : '${[0, 10, 20][i]} Coins',
                        isSelected: _selectedFee == [0, 10, 20][i],
                        onTap: () => setState(() => _selectedFee = [0, 10, 20][i]),
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  for (int i = 0; i < 3; i++) ...[
                    if (i > 0) const SizedBox(width: 8),
                    Expanded(
                      child: _buildChoiceChip(
                        label: '${[50, 100, 200][i]} Coins',
                        isSelected: _selectedFee == [50, 100, 200][i],
                        onTap: () => setState(() => _selectedFee = [50, 100, 200][i]),
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 16),
              if (_errorMsg != null) ...[
                Text(
                  _errorMsg!,
                  style: const TextStyle(
                    color: Color(0xFFDC2626),
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 10),
              ],
              Row(
                children: [
                  Expanded(
                    flex: 1,
                    child: Material(
                      color: Colors.transparent,
                      borderRadius: BorderRadius.circular(12),
                      child: InkWell(
                        onTap: () => Navigator.of(context).pop(),
                        borderRadius: BorderRadius.circular(12),
                        child: Container(
                          height: 44,
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [Color(0xFFFFFFFF), Color(0xFFEDF2FA)],
                            ),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: AppGlossyColors.divider,
                              width: 1.4,
                            ),
                          ),
                          alignment: Alignment.center,
                          child: const Text(
                            'Cancel',
                            style: TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w800,
                              color: AppGlossyColors.navyHeading,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    flex: 2,
                    child: AppButton(
                      label: 'Generate Room Code',
                      size: AppButtonSize.medium,
                      variant: AppButtonVariant.primary,
                      glossy: true,
                      gradient: AppGlossyGradients.amber,
                      fullWidth: true,
                      height: 44,
                      isLoading: _isSubmitting,
                      backgroundColor: const Color(0xFFF57C08),
                      foregroundColor: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      onPressed: _isSubmitting ? null : _handleCreateRoom,
                    ),
                  ),
                ],
              ),
            ] else ...[
              const Text(
                'Enter 6-Digit Room Code:',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: AppGlossyColors.navyHeading,
                ),
              ),
              const SizedBox(height: 8),
              Container(
                decoration: AppGlossyDecorations.porcelainCard(
                  radius: 12,
                  borderWidth: 1.4,
                ),
                child: TextField(
                  controller: _codeController,
                  textCapitalization: TextCapitalization.characters,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    color: AppGlossyColors.navyHeading,
                    letterSpacing: 1.1,
                  ),
                  decoration: InputDecoration(
                    hintText: 'e.g. RK-7821',
                    hintStyle: const TextStyle(
                      color: AppGlossyColors.navyBody,
                      fontWeight: FontWeight.w500,
                      letterSpacing: 0,
                    ),
                    filled: true,
                    fillColor: Colors.transparent,
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: Colors.transparent),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(
                        color: Color(0xFFF97316),
                        width: 1.6,
                      ),
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              if (_errorMsg != null) ...[
                Text(
                  _errorMsg!,
                  style: const TextStyle(
                    color: Color(0xFFDC2626),
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 10),
              ],
              Row(
                children: [
                  Expanded(
                    flex: 1,
                    child: Material(
                      color: Colors.transparent,
                      borderRadius: BorderRadius.circular(12),
                      child: InkWell(
                        onTap: () => Navigator.of(context).pop(),
                        borderRadius: BorderRadius.circular(12),
                        child: Container(
                          height: 44,
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [Color(0xFFFFFFFF), Color(0xFFEDF2FA)],
                            ),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: AppGlossyColors.divider,
                              width: 1.4,
                            ),
                          ),
                          alignment: Alignment.center,
                          child: const Text(
                            'Cancel',
                            style: TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w800,
                              color: AppGlossyColors.navyHeading,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    flex: 2,
                    child: AppButton(
                      label: 'Join Arena',
                      size: AppButtonSize.medium,
                      variant: AppButtonVariant.primary,
                      glossy: true,
                      fullWidth: true,
                      height: 44,
                      isLoading: _isSubmitting,
                      backgroundColor: const Color(0xFF10B981),
                      foregroundColor: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      onPressed: _isSubmitting ? null : _handleJoinRoom,
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildModalTabButton({
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          height: 38,
          alignment: Alignment.center,
          decoration: isSelected
              ? AppGlossyDecorations.glossyButton(
                  color: const Color(0xFFF57C08),
                  gradient: AppGlossyGradients.amber,
                  radius: 12,
                  blur: 10,
                  dy: 3,
                  borderOpacity: 0.62,
                )
              : BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0xFFFFFFFF), Color(0xFFF1F5FF)],
                  ),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: AppGlossyColors.divider,
                    width: 1.2,
                  ),
                ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(11),
            child: Stack(
              alignment: Alignment.center,
              children: [
                if (isSelected)
                  const Positioned.fill(
                    child: GlossySheenOverlay(
                      heightFraction: 0.48,
                      opacity: 0.34,
                    ),
                  ),
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w800,
                    color:
                        isSelected ? Colors.white : AppGlossyColors.navyBody,
                    shadows: isSelected
                        ? const [
                            Shadow(
                              color: Color(0x330F172A),
                              blurRadius: 4,
                              offset: Offset(0, 1),
                            ),
                          ]
                        : null,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSectionLabel({required IconData icon, required String text}) {
    return Row(
      children: [
        Icon(icon, size: 14.5, color: const Color(0xFFF97316)),
        const SizedBox(width: 6),
        Text(
          text,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w800,
            color: AppGlossyColors.navyHeading,
          ),
        ),
      ],
    );
  }

  Widget _buildChoiceChip({
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(11),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(11),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          height: 38,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            gradient: isSelected
                ? const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0xFFFFFFFF), Color(0xFFFFEDD5)],
                  )
                : const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0xFFFFFFFF), Color(0xFFF1F5FF)],
                  ),
            borderRadius: BorderRadius.circular(11),
            border: Border.all(
              color: isSelected
                  ? const Color(0xFFF97316)
                  : AppGlossyColors.divider,
              width: isSelected ? 1.5 : 1.1,
            ),
            boxShadow: isSelected
                ? [
                    BoxShadow(
                      color: const Color(0xFFF97316).withValues(alpha: 0.20),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ]
                : const [
                    BoxShadow(
                      color: Color(0x0D182258),
                      blurRadius: 4,
                      offset: Offset(0, 1),
                    ),
                  ],
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w800,
              color: isSelected
                  ? const Color(0xFFEA580C)
                  : AppGlossyColors.navyBody,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ),
    );
  }
}
