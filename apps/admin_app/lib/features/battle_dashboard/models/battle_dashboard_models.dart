import 'package:flutter/material.dart';
import 'package:design_system/design_system.dart';

enum BattleType {
  oneVOne,
  multiplayer,
  room,
}

extension BattleTypeExtension on BattleType {
  String get label {
    switch (this) {
      case BattleType.oneVOne:
        return '1 vs 1';
      case BattleType.multiplayer:
        return 'Multiplayer';
      case BattleType.room:
        return 'Room';
    }
  }

  Color get color {
    switch (this) {
      case BattleType.oneVOne:
        return AppColors.battleAdminPurple;
      case BattleType.multiplayer:
        return AppColors.coinGold;
      case BattleType.room:
        return AppColors.brandBlue;
    }
  }

  Color get bgColor {
    switch (this) {
      case BattleType.oneVOne:
        return AppColors.brandPurpleLight;
      case BattleType.multiplayer:
        return AppColors.coinGoldLight;
      case BattleType.room:
        return AppColors.brandBlueLight;
    }
  }
}

enum BattleStatus {
  waiting,
  live,
  paused,
  completed,
  cancelled,
}

extension BattleStatusExtension on BattleStatus {
  String get label {
    switch (this) {
      case BattleStatus.waiting:
        return 'Waiting';
      case BattleStatus.live:
        return 'Live';
      case BattleStatus.paused:
        return 'Paused';
      case BattleStatus.completed:
        return 'Completed';
      case BattleStatus.cancelled:
        return 'Cancelled';
    }
  }

  Color get color {
    switch (this) {
      case BattleStatus.live:
        return AppColors.liveRed;
      case BattleStatus.waiting:
        return AppColors.warning;
      case BattleStatus.paused:
        return AppColors.brandOrange;
      case BattleStatus.completed:
        return AppColors.brandGreen;
      case BattleStatus.cancelled:
        return AppColors.textMuted;
    }
  }
}

class BattleParticipant {
  final String id;
  final String name;
  final String avatarUrl;
  final int score;
  final int rank;
  final int correctAnswers;
  final bool isConnected;

  const BattleParticipant({
    required this.id,
    required this.name,
    required this.avatarUrl,
    this.score = 0,
    this.rank = 1,
    this.correctAnswers = 0,
    this.isConnected = true,
  });

  BattleParticipant copyWith({
    String? id,
    String? name,
    String? avatarUrl,
    int? score,
    int? rank,
    int? correctAnswers,
    bool? isConnected,
  }) {
    return BattleParticipant(
      id: id ?? this.id,
      name: name ?? this.name,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      score: score ?? this.score,
      rank: rank ?? this.rank,
      correctAnswers: correctAnswers ?? this.correctAnswers,
      isConnected: isConnected ?? this.isConnected,
    );
  }
}

class BattleItem {
  final String id;
  final String title;
  final BattleType type;
  final BattleStatus status;
  final String subject;
  final String category;
  final List<BattleParticipant> participants;
  final int totalPlayers;
  final int maxPlayers;
  final int timeRemainingSeconds;
  final int totalDurationSeconds;
  final int entryFee;
  final int prizePool;
  final String? roomName;
  final String? roomCode;
  final int currentQuestion;
  final int totalQuestions;
  final DateTime createdAt;
  final DateTime? completedAt;
  final String? creatorId;
  final String? opponentId;
  final String? winnerId;

  const BattleItem({
    required this.id,
    required this.title,
    required this.type,
    required this.status,
    required this.subject,
    required this.category,
    required this.participants,
    required this.totalPlayers,
    required this.maxPlayers,
    this.timeRemainingSeconds = 0,
    this.totalDurationSeconds = 0,
    required this.entryFee,
    required this.prizePool,
    this.roomName,
    this.roomCode,
    this.currentQuestion = 0,
    this.totalQuestions = 0,
    required this.createdAt,
    this.completedAt,
    this.creatorId,
    this.opponentId,
    this.winnerId,
  });

  String get formattedTimeLeft {
    final secs = timeRemainingSeconds > 0
        ? timeRemainingSeconds
        : (completedAt ?? DateTime.now()).difference(createdAt).inSeconds.clamp(0, 86400);
    final h = secs ~/ 3600;
    final m = ((secs % 3600) ~/ 60).toString().padLeft(2, '0');
    final s = (secs % 60).toString().padLeft(2, '0');
    return h > 0 ? '$h:$m:$s' : '$m:$s';
  }

  BattleItem copyWith({
    String? id,
    String? title,
    BattleType? type,
    BattleStatus? status,
    String? subject,
    String? category,
    List<BattleParticipant>? participants,
    int? totalPlayers,
    int? maxPlayers,
    int? timeRemainingSeconds,
    int? totalDurationSeconds,
    int? entryFee,
    int? prizePool,
    String? roomName,
    String? roomCode,
    int? currentQuestion,
    int? totalQuestions,
    DateTime? createdAt,
    DateTime? completedAt,
    String? creatorId,
    String? opponentId,
    String? winnerId,
  }) {
    return BattleItem(
      id: id ?? this.id,
      title: title ?? this.title,
      type: type ?? this.type,
      status: status ?? this.status,
      subject: subject ?? this.subject,
      category: category ?? this.category,
      participants: participants ?? this.participants,
      totalPlayers: totalPlayers ?? this.totalPlayers,
      maxPlayers: maxPlayers ?? this.maxPlayers,
      timeRemainingSeconds: timeRemainingSeconds ?? this.timeRemainingSeconds,
      totalDurationSeconds: totalDurationSeconds ?? this.totalDurationSeconds,
      entryFee: entryFee ?? this.entryFee,
      prizePool: prizePool ?? this.prizePool,
      roomName: roomName ?? this.roomName,
      roomCode: roomCode ?? this.roomCode,
      currentQuestion: currentQuestion ?? this.currentQuestion,
      totalQuestions: totalQuestions ?? this.totalQuestions,
      createdAt: createdAt ?? this.createdAt,
      completedAt: completedAt ?? this.completedAt,
      creatorId: creatorId ?? this.creatorId,
      opponentId: opponentId ?? this.opponentId,
      winnerId: winnerId ?? this.winnerId,
    );
  }
}

class OngoingRoomItem {
  final String id;
  final String name;
  final String code;
  final int currentPlayers;
  final int maxPlayers;
  final String subject;
  final BattleStatus status;
  final int entryFee;
  final int prizePool;

  const OngoingRoomItem({
    required this.id,
    required this.name,
    required this.code,
    required this.currentPlayers,
    required this.maxPlayers,
    required this.subject,
    required this.status,
    required this.entryFee,
    required this.prizePool,
  });

  OngoingRoomItem copyWith({
    String? id,
    String? name,
    String? code,
    int? currentPlayers,
    int? maxPlayers,
    String? subject,
    BattleStatus? status,
    int? entryFee,
    int? prizePool,
  }) {
    return OngoingRoomItem(
      id: id ?? this.id,
      name: name ?? this.name,
      code: code ?? this.code,
      currentPlayers: currentPlayers ?? this.currentPlayers,
      maxPlayers: maxPlayers ?? this.maxPlayers,
      subject: subject ?? this.subject,
      status: status ?? this.status,
      entryFee: entryFee ?? this.entryFee,
      prizePool: prizePool ?? this.prizePool,
    );
  }
}

class PlayerBattleRecord {
  final String id;
  final String username;
  final String email;
  final String avatarUrl;
  final String rank;
  final int totalBattles;
  final int wins;
  final int losses;
  final int winRate;
  final int coins;
  final String status; // active, suspended, banned (matches profiles.status CHECK)
  final String? banReason;
  final DateTime? banUntil;
  final DateTime joinedAt;

  const PlayerBattleRecord({
    required this.id,
    required this.username,
    this.email = '',
    required this.avatarUrl,
    required this.rank,
    required this.totalBattles,
    required this.wins,
    required this.losses,
    required this.winRate,
    required this.coins,
    required this.status,
    this.banReason,
    this.banUntil,
    required this.joinedAt,
  });

  PlayerBattleRecord copyWith({
    String? id,
    String? username,
    String? email,
    String? avatarUrl,
    String? rank,
    int? totalBattles,
    int? wins,
    int? losses,
    int? winRate,
    int? coins,
    String? status,
    String? banReason,
    DateTime? banUntil,
    DateTime? joinedAt,
  }) {
    return PlayerBattleRecord(
      id: id ?? this.id,
      username: username ?? this.username,
      email: email ?? this.email,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      rank: rank ?? this.rank,
      totalBattles: totalBattles ?? this.totalBattles,
      wins: wins ?? this.wins,
      losses: losses ?? this.losses,
      winRate: winRate ?? this.winRate,
      coins: coins ?? this.coins,
      status: status ?? this.status,
      banReason: banReason ?? this.banReason,
      banUntil: banUntil ?? this.banUntil,
      joinedAt: joinedAt ?? this.joinedAt,
    );
  }
}

class BattleBotConfig {
  final String id;
  final String name;
  final String rank;
  final String? avatarUrl;
  final double accuracy;
  final bool isActive;

  const BattleBotConfig({
    required this.id,
    required this.name,
    this.rank = 'AI Bot',
    this.avatarUrl,
    this.accuracy = 0.65,
    this.isActive = true,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'rank': rank,
        if (avatarUrl != null && avatarUrl!.isNotEmpty) 'avatarUrl': avatarUrl,
        'accuracy': accuracy,
        'isActive': isActive,
      };

  factory BattleBotConfig.fromJson(Map<String, dynamic> json) {
    final rawAvatar = json['avatarUrl']?.toString().trim();
    return BattleBotConfig(
      id: json['id']?.toString() ?? 'bot_${DateTime.now().millisecondsSinceEpoch}',
      name: json['name']?.toString() ?? 'AI Bot',
      rank: json['rank']?.toString() ?? 'AI Bot',
      avatarUrl: (rawAvatar != null && rawAvatar.isNotEmpty) ? rawAvatar : null,
      accuracy: ((json['accuracy'] as num?)?.toDouble() ?? 0.65).clamp(0.2, 0.98),
      isActive: json['isActive'] as bool? ?? true,
    );
  }

  BattleBotConfig copyWith({
    String? id,
    String? name,
    String? rank,
    String? avatarUrl,
    double? accuracy,
    bool? isActive,
  }) {
    return BattleBotConfig(
      id: id ?? this.id,
      name: name ?? this.name,
      rank: rank ?? this.rank,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      accuracy: accuracy ?? this.accuracy,
      isActive: isActive ?? this.isActive,
    );
  }
}

class BattleDailyMissionConfig {
  final String id;
  final String title;
  final String iconKey;
  final int targetProgress;
  final int rewardCoins;
  final bool isActive;

  const BattleDailyMissionConfig({
    required this.id,
    required this.title,
    required this.iconKey,
    required this.targetProgress,
    required this.rewardCoins,
    this.isActive = true,
  });

  BattleDailyMissionConfig copyWith({
    String? title,
    int? targetProgress,
    int? rewardCoins,
    bool? isActive,
  }) {
    return BattleDailyMissionConfig(
      id: id,
      title: title ?? this.title,
      iconKey: iconKey,
      targetProgress: targetProgress ?? this.targetProgress,
      rewardCoins: rewardCoins ?? this.rewardCoins,
      isActive: isActive ?? this.isActive,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'iconKey': iconKey,
        'targetProgress': targetProgress,
        'rewardCoins': rewardCoins,
        'isActive': isActive,
      };

  factory BattleDailyMissionConfig.fromJson(Map<String, dynamic> json) {
    return BattleDailyMissionConfig(
      id: json['id']?.toString() ?? 'bm_01',
      title: json['title']?.toString() ?? 'Play Battles',
      iconKey: json['iconKey']?.toString() ?? 'swords',
      targetProgress: ((json['targetProgress'] as num?)?.toInt() ?? 1).clamp(1, 100),
      rewardCoins: ((json['rewardCoins'] as num?)?.toInt() ?? 50).clamp(0, 10000),
      isActive: json['isActive'] as bool? ?? true,
    );
  }
}

class BattleSettingsData {
  static const List<BattleDailyMissionConfig> defaultDailyMissions = [
    BattleDailyMissionConfig(
      id: 'bm_01',
      title: 'Play 3 Battles',
      iconKey: 'swords',
      targetProgress: 3,
      rewardCoins: 100,
    ),
    BattleDailyMissionConfig(
      id: 'bm_02',
      title: 'Win 2 Battles',
      iconKey: 'trophy',
      targetProgress: 2,
      rewardCoins: 150,
    ),
    BattleDailyMissionConfig(
      id: 'bm_03',
      title: 'Score 80%+',
      iconKey: 'chart',
      targetProgress: 1,
      rewardCoins: 200,
    ),
    BattleDailyMissionConfig(
      id: 'bm_04',
      title: 'Battle with Friend',
      iconKey: 'friends',
      targetProgress: 1,
      rewardCoins: 100,
    ),
  ];

  final int matchmakingTimeout;
  final double botAccuracy;
  final bool botFallback;
  final int minEntryFee;
  final int maxEntryFee;
  final double prizeMultiplier;
  final int defaultQuestions;
  final int defaultQuestionTime;
  final int maxRoomCapacity;
  final double speedCheckThreshold;
  final bool maintenanceMode;
  final List<BattleBotConfig> bots;
  final List<BattleDailyMissionConfig> dailyMissions;

  const BattleSettingsData({
    this.matchmakingTimeout = 10,
    this.botAccuracy = 0.65,
    this.botFallback = true,
    this.minEntryFee = 10,
    this.maxEntryFee = 500,
    this.prizeMultiplier = 1.8,
    this.defaultQuestions = 5,
    this.defaultQuestionTime = 10,
    this.maxRoomCapacity = 100,
    this.speedCheckThreshold = 1.2,
    this.maintenanceMode = false,
    this.bots = const [],
    this.dailyMissions = defaultDailyMissions,
  });

  Map<String, dynamic> toJson() => {
        'matchmakingTimeout': matchmakingTimeout,
        'botAccuracy': botAccuracy,
        'botFallback': botFallback,
        'minEntryFee': minEntryFee,
        'maxEntryFee': maxEntryFee,
        'prizeMultiplier': prizeMultiplier,
        'defaultQuestions': defaultQuestions,
        'defaultQuestionTime': defaultQuestionTime,
        'maxRoomCapacity': maxRoomCapacity,
        'speedCheckThreshold': speedCheckThreshold,
        'maintenanceMode': maintenanceMode,
        'bots': bots.map((b) => b.toJson()).toList(),
        'dailyMissions': dailyMissions.map((m) => m.toJson()).toList(),
      };

  factory BattleSettingsData.fromJson(Map<String, dynamic> json) {
    final rawBots = json['bots'];
    final parsedBots = <BattleBotConfig>[];
    if (rawBots is List) {
      for (final b in rawBots) {
        if (b is Map) {
          parsedBots.add(BattleBotConfig.fromJson(Map<String, dynamic>.from(b)));
        }
      }
    }
    final rawMissions = json['dailyMissions'];
    final parsedMissions = <BattleDailyMissionConfig>[];
    if (rawMissions is List) {
      for (final m in rawMissions) {
        if (m is Map) {
          parsedMissions.add(
            BattleDailyMissionConfig.fromJson(Map<String, dynamic>.from(m)),
          );
        }
      }
    }
    return BattleSettingsData(
      matchmakingTimeout: (json['matchmakingTimeout'] as num?)?.toInt() ?? 10,
      botAccuracy: (json['botAccuracy'] as num?)?.toDouble() ?? 0.65,
      botFallback: json['botFallback'] as bool? ?? true,
      minEntryFee: (json['minEntryFee'] as num?)?.toInt() ?? 10,
      maxEntryFee: (json['maxEntryFee'] as num?)?.toInt() ?? 500,
      prizeMultiplier: (json['prizeMultiplier'] as num?)?.toDouble() ?? 1.8,
      defaultQuestions: (json['defaultQuestions'] as num?)?.toInt() ?? 5,
      defaultQuestionTime: (json['defaultQuestionTime'] as num?)?.toInt() ?? 10,
      maxRoomCapacity: (json['maxRoomCapacity'] as num?)?.toInt() ?? 100,
      speedCheckThreshold: (json['speedCheckThreshold'] as num?)?.toDouble() ?? 1.2,
      maintenanceMode: json['maintenanceMode'] as bool? ?? false,
      bots: parsedBots,
      dailyMissions:
          parsedMissions.isNotEmpty ? parsedMissions : defaultDailyMissions,
    );
  }

  BattleSettingsData copyWith({
    int? matchmakingTimeout,
    double? botAccuracy,
    bool? botFallback,
    int? minEntryFee,
    int? maxEntryFee,
    double? prizeMultiplier,
    int? defaultQuestions,
    int? defaultQuestionTime,
    int? maxRoomCapacity,
    double? speedCheckThreshold,
    bool? maintenanceMode,
    List<BattleBotConfig>? bots,
    List<BattleDailyMissionConfig>? dailyMissions,
  }) {
    return BattleSettingsData(
      matchmakingTimeout: matchmakingTimeout ?? this.matchmakingTimeout,
      botAccuracy: botAccuracy ?? this.botAccuracy,
      botFallback: botFallback ?? this.botFallback,
      minEntryFee: minEntryFee ?? this.minEntryFee,
      maxEntryFee: maxEntryFee ?? this.maxEntryFee,
      prizeMultiplier: prizeMultiplier ?? this.prizeMultiplier,
      defaultQuestions: defaultQuestions ?? this.defaultQuestions,
      defaultQuestionTime: defaultQuestionTime ?? this.defaultQuestionTime,
      maxRoomCapacity: maxRoomCapacity ?? this.maxRoomCapacity,
      speedCheckThreshold: speedCheckThreshold ?? this.speedCheckThreshold,
      maintenanceMode: maintenanceMode ?? this.maintenanceMode,
      bots: bots ?? this.bots,
      dailyMissions: dailyMissions ?? this.dailyMissions,
    );
  }
}

