import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:design_system/design_system.dart';
import 'package:data_layer/data_layer.dart';
import 'features/quiz/quiz_screen.dart';
import 'features/spin/lucky_wheel_screen.dart';
import 'features/battle/battle_hub_screen.dart';
import 'features/dashboard/dashboard_screen.dart';
import 'features/tests/test_series_screen.dart';
import 'features/tests/screens/test_result_screen.dart';
import 'features/tests/score_card/score_card_preview_modal.dart';
import 'features/live/live_tests_screen.dart';
import 'features/wallet/wallet_screen.dart';
import 'features/wallet/components/buy_coins_modal.dart';
import 'features/profile/profile_screen.dart';
import 'features/rewards/rewards_hub_screen.dart';
import 'features/auth/user_auth_screen.dart';
import 'features/leaderboard/leaderboard_screen.dart';
import 'features/tournament/screens/tournament_screen.dart';
import 'features/notifications/web_notification_helper.dart';
import 'features/notifications/in_app_notification_dialog.dart';
import 'features/notifications/notification_permission_dialog.dart';
import 'features/common/exit_app_modal.dart';
import 'features/splash/splash_screen.dart';
import 'features/about/about_us_screen.dart';
import 'features/about/contact_us_screen.dart';
import 'features/about/privacy_policy_screen.dart';
import 'features/about/social_handles_screen.dart';
import 'features/about/terms_of_use_screen.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.white,
      statusBarIconBrightness: Brightness.dark,
      statusBarBrightness: Brightness.light,
      systemNavigationBarColor: Colors.white,
      systemNavigationBarIconBrightness: Brightness.dark,
    ),
  );
  AuthLogger.log('UserApp main starting');
  runApp(const ProviderScope(child: RankearnBootstrapApp()));
}

class RankearnBootstrapApp extends StatefulWidget {
  const RankearnBootstrapApp({super.key});

  @override
  State<RankearnBootstrapApp> createState() => _RankearnBootstrapAppState();
}

class _RankearnBootstrapAppState extends State<RankearnBootstrapApp> {
  bool _ready = false;
  UserProfile? _initialProfile;

  @override
  void initState() {
    super.initState();
    _bootstrap();
  }

  Future<void> _bootstrap() async {
    UserProfile? restoredProfile;

    Future<void> initServices() async {
      try {
        await SupabaseConfig.initialize();
      } catch (e) {
        AuthLogger.logInit(success: false, error: e.toString());
      }

      try {
        final authRepo = AuthRepository();
        final res = await authRepo.restoreSession();
        if (res case Success(:final data)) {
          restoredProfile = data;
        }
      } catch (e) {
        AuthLogger.log('Startup session restore error', {'error': e.toString()});
      }
    }

    await Future.wait([
      initServices(),
      Future<void>.delayed(const Duration(milliseconds: 250)),
    ]);

    if (!mounted) return;
    setState(() {
      _initialProfile = restoredProfile;
      _ready = true;
    });

    // Initialize push infrastructure without popping the native OS/browser dialog yet;
    // the custom glossy Rankearn pre-prompt shows only after the user logs in.
    Future<void>.delayed(const Duration(milliseconds: 500), () async {
      try {
        await PushNotificationService.initialize(promptPermission: false);
      } catch (e) {
        AuthLogger.log(
          'PushNotificationService initialization error',
          {'error': e.toString()},
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 350),
      switchInCurve: Curves.easeOut,
      switchOutCurve: Curves.easeIn,
      child: _ready
          ? RankearnUserApp(
              key: const ValueKey('user_app'),
              initialProfile: _initialProfile,
              showAuthInitially: _initialProfile == null,
            )
          : MaterialApp(
              key: const ValueKey('splash_app'),
              title: 'Rankearn',
              debugShowCheckedModeBanner: false,
              theme: AppTheme.lightTheme,
              home: const SplashScreen(),
            ),
    );
  }
}

class RankearnUserApp extends StatefulWidget {
  final List<TestModel>? initialTests;
  final bool? showAuthInitially;
  final bool autoCheckSession;
  final UserProfile? initialProfile;

  const RankearnUserApp({
    super.key,
    this.initialTests,
    this.showAuthInitially,
    this.autoCheckSession = false,
    this.initialProfile,
  });

  @override
  State<RankearnUserApp> createState() => _RankearnUserAppState();
}

class _RankearnUserAppState extends State<RankearnUserApp> {
  final AuthRepository _authRepository = AuthRepository();
  StreamSubscription<dynamic>? _authSubscription;
  late bool _showAuth;
  bool _isCheckingSession = false;
  UserProfile? _currentUser;

  @override
  void initState() {
    super.initState();
    _currentUser = widget.initialProfile;

    if (_currentUser != null) {
      _showAuth = false;
      _isCheckingSession = false;
      AuthLogger.logNavigationDecision(
        screen: 'UserAppShell (Home)',
        reason: 'initialProfile_provided',
        userId: _currentUser!.id,
      );
    } else if (widget.showAuthInitially != null) {
      _isCheckingSession = false;
      _showAuth = widget.showAuthInitially!;
      AuthLogger.logNavigationDecision(
        screen: _showAuth ? 'UserAuthScreen' : 'UserAppShell',
        reason: 'showAuthInitially_explicit',
      );
    } else if (widget.autoCheckSession) {
      _isCheckingSession = true;
      _showAuth = false;
      AuthLogger.logNavigationDecision(
        screen: 'SplashScreen (Checking)',
        reason: 'autoCheckSession_initiated',
      );
      _checkSession();
    } else {
      _isCheckingSession = false;
      _showAuth = false;
      AuthLogger.logNavigationDecision(
        screen: 'UserAppShell',
        reason: 'default_test_shell',
      );
    }

    _subscribeAuth();
  }

  Future<void> _checkSession() async {
    try {
      final res = await _authRepository.restoreSession();
      if (mounted) {
        if (res case Success(:final data)) {
          AuthLogger.logNavigationDecision(
            screen: 'UserAppShell',
            reason: 'restoreSession_succeeded',
            userId: data.id,
          );
          setState(() {
            _currentUser = data;
            _showAuth = false;
            _isCheckingSession = false;
          });
          return;
        }
      }
    } catch (e) {
      AuthLogger.log('Session check error', {'error': e.toString()});
    }
    if (mounted) {
      AuthLogger.logNavigationDecision(
        screen: 'UserAuthScreen',
        reason: 'no_authenticated_supabase_session',
      );
      setState(() {
        _currentUser = null;
        _showAuth = true;
        _isCheckingSession = false;
      });
    }
  }

  void _subscribeAuth() {
    _authSubscription = _authRepository.authStateChanges.listen((
      authState,
    ) async {
      final session = authState.session;
      final event = authState.event;

      AuthLogger.logAuthStateEvent(
        event: event.name,
        userId: session?.user.id,
        signOutReason: authState.signOutReason?.name,
      );

      if (session != null &&
          (event == AuthChangeEvent.initialSession ||
           event == AuthChangeEvent.signedIn ||
           event == AuthChangeEvent.tokenRefreshed)) {
        // Avoid redundant immediate profile fetch on cold start when bootstrap just loaded it.
        if (event == AuthChangeEvent.initialSession &&
            _currentUser != null &&
            _currentUser!.id == session.user.id) {
          return;
        }
        final res = await _authRepository.getProfile(session.user.id);
        if (mounted) {
          if (res case Success(:final data)) {
            await _authRepository.saveLocalProfile(data);
            setState(() {
              _currentUser = data;
              _showAuth = false;
              _isCheckingSession = false;
            });
          } else {
            final cached = await _authRepository.getLocalProfile();
            if (cached != null) {
              setState(() {
                _currentUser = cached;
                _showAuth = false;
                _isCheckingSession = false;
              });
            } else {
              final meta = session.user.userMetadata ?? {};
              final fallback = UserProfile(
                id: session.user.id,
                name: meta['name']?.toString() ??
                    meta['full_name']?.toString() ??
                    session.user.email?.split('@').first ??
                    'Rankearn Aspirant',
                email: session.user.email ?? 'aspirant@rankearn.in',
                phone: session.user.phone ?? meta['phone']?.toString(),
                coins: 0,
                subscriptionStatus: 'free',
                examPreparingFor: meta['exam_goal']?.toString() ?? 'Competitive Aspirant',
                state: 'India',
                createdAt: DateTime.now(),
              );
              await _authRepository.saveLocalProfile(fallback);
              setState(() {
                _currentUser = fallback;
                _showAuth = false;
                _isCheckingSession = false;
              });
            }
          }
        }
      } else if (event == AuthChangeEvent.signedOut) {
        // ONLY clear local profile if the logout was explicitly user-initiated (never on cold start / background timeout)
        if (authState.signOutReason == SignOutReason.userInitiated) {
          AuthLogger.logLogoutTrigger(trigger: 'onAuthStateChange.signedOut', userInitiated: true);
          await _authRepository.clearLocalProfile();
          if (mounted) {
            setState(() {
              _currentUser = null;
              _showAuth = true;
              _isCheckingSession = false;
            });
          }
        } else {
          AuthLogger.logLogoutTrigger(
            trigger: 'onAuthStateChange.signedOut (ignored, non-user: ${authState.signOutReason?.name})',
            userInitiated: false,
          );
        }
      }
    });
  }

  @override
  void dispose() {
    _authSubscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_isCheckingSession) {
      return MaterialApp(
        title: 'Rankearn',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        home: const SplashScreen(),
      );
    }

    return MaterialApp(
      title: 'Rankearn',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: _showAuth
          ? UserAuthScreen(
              initialMode: AuthScreenMode.login,
              onAuthSuccess: (profile) async {
                await _authRepository.saveLocalProfile(profile);
                if (mounted) {
                  setState(() {
                    _currentUser = profile;
                    _showAuth = false;
                  });
                }
              },
            )
          : UserAppShell(
              initialTests: widget.initialTests,
              initialProfile: _currentUser,
              onLogout: () async {
                try {
                  await _authRepository.signOut();
                } catch (e) {
                  debugPrint('Logout error: $e');
                }
                await _authRepository.clearLocalProfile();
                if (mounted) {
                  setState(() {
                    _showAuth = true;
                    _currentUser = null;
                  });
                }
              },
            ),
    );
  }
}

class UserAppShell extends StatefulWidget {
  final List<TestModel>? initialTests;
  final UserProfile? initialProfile;
  final VoidCallback? onLogout;

  const UserAppShell({
    super.key,
    this.initialTests,
    this.initialProfile,
    this.onLogout,
  });

  @override
  State<UserAppShell> createState() => _UserAppShellState();
}

class _UserAppShellState extends State<UserAppShell> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  UserNavTab _activeTab = UserNavTab.home;
  final Set<UserNavTab> _mountedTabs = <UserNavTab>{UserNavTab.home};
  final List<UserNavTab> _tabHistory = [];

  static const List<UserNavTab> _keepAliveTabs = [
    UserNavTab.home,
    UserNavTab.tests,
    UserNavTab.live,
    UserNavTab.leaderboard,
    UserNavTab.battle,
    UserNavTab.tournament,
    UserNavTab.rewards,
    UserNavTab.spin,
    UserNavTab.wallet,
    UserNavTab.profile,
  ];

  UserNavTab _canonicalTab(UserNavTab tab) => switch (tab) {
    UserNavTab.categories => UserNavTab.tests,
    UserNavTab.earn => UserNavTab.live,
    _ => tab,
  };
  bool _isExitDialogOpen = false;
  late UserProfile _profile;
  DateTime? _lastProfileSyncAt;

  @override
  void initState() {
    super.initState();
    _profile =
        widget.initialProfile ??
        UserProfile(
          id: '',
          name: 'Student',
          email: '',
          coins: 0,
          subscriptionStatus: 'free',
          examPreparingFor: 'Competitive Aspirant',
          createdAt: DateTime.now(),
        );
    // Skip redundant immediate profile query if bootstrap already provided a fresh profile.
    if (widget.initialProfile == null || widget.initialProfile!.id.isEmpty) {
      _syncProfileWithDatabase(force: true);
    } else {
      _lastProfileSyncAt = DateTime.now();
    }
    _syncPlatformConfigs();
    _loadNotifications();
    _subscribeRealtimeNotifications();
    _flagsSub = _flagsRepo.streamFeatureFlags().listen(
      (updated) {
        if (mounted) setState(() => _featureFlags = updated);
      },
      onError: (_) {},
    );
  }

  bool _isUnderMaintenance = false;
  final FeatureFlagsRepository _flagsRepo = FeatureFlagsRepository();
  StreamSubscription<Map<String, bool>>? _flagsSub;
  Map<String, bool> _featureFlags = Map<String, bool>.from(FeatureFlagsRepository.defaultFlags);

  final NotificationsRepository _notificationsRepo = NotificationsRepository();
  StreamSubscription<Map<String, dynamic>>? _notificationsSub;
  List<Map<String, dynamic>> _notificationsList = [];
  final Set<String> _seenNotificationIds = <String>{};
  DateTime? _notificationsClearedAt;
  bool _adminInAppEnabled = true;

  Future<bool> _shouldPresentNotification(Map<String, dynamic> notif) async {
    if (!_adminInAppEnabled) return false;
    final prefs = await SharedPreferences.getInstance();
    if (!(prefs.getBool('notif_pref_push') ?? true)) return false;

    final type = (notif['type'] ?? '').toString().toLowerCase();
    if (type == 'quiz' || type == 'contest' || type == 'live_test') {
      return prefs.getBool('notif_pref_quiz') ?? true;
    }
    if (type == 'battle' || type == 'tournament') {
      return prefs.getBool('notif_pref_battle') ?? true;
    }
    if (type == 'coin' || type == 'reward' || type == 'offer' || type == 'wallet') {
      return prefs.getBool('notif_pref_coin') ?? true;
    }
    return true;
  }

  bool _isNotificationReadByUser(Map<String, dynamic> n, String userId) {
    final readBy = n['read_by'] is List ? (n['read_by'] as List) : const [];
    if (userId.isNotEmpty && readBy.any((id) => id?.toString() == userId)) {
      return true;
    }
    final rowUserId = n['user_id']?.toString() ?? 'global';
    // Global broadcasts track read state per user via read_by only
    if (rowUserId == 'global') return false;
    return n['is_read'] == true;
  }

  @override
  void dispose() {
    _flagsSub?.cancel();
    _notificationsSub?.cancel();
    super.dispose();
  }

  Future<void> _loadNotifications() async {
    try {
      final currentUserId = SupabaseConfig.clientSafe?.auth.currentUser?.id ?? _profile.id;
      final prefs = await SharedPreferences.getInstance();
      final localClearedMillis =
          prefs.getInt('notifications_cleared_at_$currentUserId') ?? 0;
      final localClearedAt = localClearedMillis > 0
          ? DateTime.fromMillisecondsSinceEpoch(localClearedMillis, isUtc: true)
          : null;

      // Sync cross-device cleared timestamp from Supabase (single tiny column read)
      final remoteClearedAt = await _notificationsRepo.getClearedAt(
        userId: currentUserId,
      );
      DateTime? effectiveClearedAt = localClearedAt;
      if (remoteClearedAt != null &&
          (effectiveClearedAt == null || remoteClearedAt.isAfter(effectiveClearedAt))) {
        effectiveClearedAt = remoteClearedAt;
        await prefs.setInt(
          'notifications_cleared_at_$currentUserId',
          remoteClearedAt.millisecondsSinceEpoch,
        );
      }
      _notificationsClearedAt = effectiveClearedAt;

      // Filter server-side by clearedAt so cleared rows are NEVER downloaded
      final list = await _notificationsRepo.fetchNotifications(
        limit: 25,
        userId: currentUserId,
        clearedAt: effectiveClearedAt,
      );

      final filteredList = list.where((n) {
        final createdAtStr = n['created_at']?.toString();
        if (createdAtStr != null && effectiveClearedAt != null) {
          final createdAt = DateTime.tryParse(createdAtStr)?.toUtc();
          if (createdAt != null && !createdAt.isAfter(effectiveClearedAt)) {
            return false;
          }
        }
        return true;
      }).toList();

      if (mounted) {
        final unreadCount = filteredList
            .where((n) => !_isNotificationReadByUser(n, currentUserId))
            .length;
        for (final n in filteredList) {
          final id = n['id']?.toString();
          if (id != null && id.isNotEmpty) _seenNotificationIds.add(id);
        }

        setState(() {
          _notificationsList = filteredList;
          _unreadNotifications = unreadCount;
        });
      }
    } catch (_) {}
  }

  Future<void> _clearAllNotifications() async {
    final currentUserId = SupabaseConfig.clientSafe?.auth.currentUser?.id ?? _profile.id;
    final clearedAt =
        await _notificationsRepo.clearAllNotifications() ?? DateTime.now().toUtc();
    _notificationsClearedAt = clearedAt;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(
        'notifications_cleared_at_$currentUserId',
        clearedAt.millisecondsSinceEpoch,
      );
    } catch (_) {}

    if (mounted) {
      setState(() {
        _notificationsList.clear();
        _unreadNotifications = 0;
      });
    }
  }

  void _subscribeRealtimeNotifications() {
    final currentUserId = SupabaseConfig.clientSafe?.auth.currentUser?.id ?? _profile.id;
    _notificationsSub?.cancel();
    _notificationsSub = _notificationsRepo
        .streamIncomingNotifications(userId: currentUserId)
        .listen((notif) {
          if (!mounted) return;
          _handleIncomingNotification(notif);
        });

    // Also connect PushNotificationService foreground & click listeners (lazy prompt)
    PushNotificationService.initialize(
      promptPermission: false,
      onForegroundNotification: (notif) {
        if (!mounted) return;
        _handleIncomingNotification(notif, fromFcmForeground: true);
      },
      onNotificationTap: (data) {
        final notifId = data['notification_id']?.toString() ?? data['id']?.toString();
        if (notifId != null && notifId.isNotEmpty) {
          _notificationsRepo.markRead(notifId, userId: currentUserId);
          _notificationsRepo.recordClick(notifId);
        }
        final actionUrl = data['actionUrl']?.toString() ?? data['action_url']?.toString();
        if (actionUrl != null && actionUrl.isNotEmpty) {
          _handleNotificationUrl(actionUrl);
        }
      },
    );

    // Gently show Rankearn's custom glossy pre-prompt after login when not yet decided
    Future<void>.delayed(const Duration(milliseconds: 1200), _maybeShowPermissionPrePrompt);
  }

  Future<void> _maybeShowPermissionPrePrompt() async {
    if (!mounted) return;
    try {
      final prefs = await SharedPreferences.getInstance();
      final dismissedAt = prefs.getInt('notif_preprompt_dismissed_at') ?? 0;
      const cooldownMs = 7 * 24 * 60 * 60 * 1000;
      if (dismissedAt > 0 &&
          DateTime.now().millisecondsSinceEpoch - dismissedAt < cooldownMs) {
        return;
      }

      final needsPrompt = await PushNotificationService.isPermissionNotDetermined();
      if (!needsPrompt || !mounted) return;

      final accepted = await NotificationPermissionDialog.show(context);
      if (accepted) {
        await PushNotificationService.requestPermissionAndSync(
          isPro: _profile.isPro,
        );
      } else {
        await prefs.setInt(
          'notif_preprompt_dismissed_at',
          DateTime.now().millisecondsSinceEpoch,
        );
      }
    } catch (_) {}
  }

  void _handleIncomingNotification(
    Map<String, dynamic> notif, {
    bool fromFcmForeground = false,
  }) async {
    final notifId = notif['id']?.toString().trim() ?? '';
    // Deduplicate so Realtime INSERT + FCM onMessage never fire a double popup or unread count
    if (notifId.isNotEmpty && !_seenNotificationIds.add(notifId)) {
      return;
    }

    // Ignore stale rows created at or before the user's cross-device Clear All timestamp
    final createdAtStr = notif['created_at']?.toString();
    if (createdAtStr != null && _notificationsClearedAt != null) {
      final createdAt = DateTime.tryParse(createdAtStr)?.toUtc();
      if (createdAt != null && !createdAt.isAfter(_notificationsClearedAt!)) {
        return;
      }
    }

    setState(() {
      if (notifId.isNotEmpty) {
        _notificationsList.removeWhere((item) => item['id'] == notifId);
      }
      _notificationsList.insert(0, notif);
      _unreadNotifications++;
    });

    final shouldPresent = await _shouldPresentNotification(notif);
    if (!shouldPresent || !mounted) return;

    final title = notif['title']?.toString() ?? 'New Announcement';
    final message = notif['message']?.toString() ?? '';
    final actionUrl = notif['action_url']?.toString();
    final channel = (notif['channel'] ?? 'push').toString().toLowerCase();

    // Only fire browser desktop notification on Web (avoid duplicating native FCM heads-up)
    if (kIsWeb && !fromFcmForeground) {
      triggerBrowserNotification(title, message, actionUrl);
    }

    // If notification has image or is an in-app popup, show rich pop-up dialog!
    final hasImage = notif['image_url'] != null && notif['image_url'].toString().trim().isNotEmpty;
    if (hasImage || channel == 'inapp') {
      InAppNotificationDialog.show(
        context: context,
        notification: notif,
        onAction: (url) {
          if (notifId.isNotEmpty) {
            _notificationsRepo.markRead(notifId, userId: _profile.id);
            _notificationsRepo.recordClick(notifId);
          }
          _handleNotificationUrl(url);
        },
      );
    } else {
      // Trigger Floating In-App Banner on user screen
      _showInAppNotificationBanner(notif);
    }
  }

  void _showInAppNotificationBanner(Map<String, dynamic> notif) {
    final title = notif['title']?.toString() ?? 'Rankearn Alert';
    final message = notif['message']?.toString() ?? '';
    final actionUrl = notif['action_url']?.toString();
    final rawActionLabel = notif['action_label']?.toString().trim();
    final actionLabel = (rawActionLabel != null && rawActionLabel.isNotEmpty) ? rawActionLabel : 'Open';
    final notifId = notif['id']?.toString() ?? '';
    final imageUrl = notif['image_url']?.toString().trim();
    final hasImg = imageUrl != null && imageUrl.isNotEmpty;

    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        duration: const Duration(seconds: 7),
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        padding: const EdgeInsets.all(14),
        backgroundColor: Colors.white,
        elevation: 8,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: Color(0xFFE2E8F0)),
        ),
        content: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            if (hasImg) ...[
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.network(
                  imageUrl,
                  width: 44,
                  height: 44,
                  fit: BoxFit.cover,
                  errorBuilder: (ctx, err, stack) => Container(
                    width: 44,
                    height: 44,
                    color: const Color(0xFFF0FDF4),
                    child: const Icon(Icons.campaign_rounded, color: Color(0xFF059669), size: 22),
                  ),
                ),
              ),
              const SizedBox(width: 10),
            ] else ...[
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFFF0FDF4),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.notifications_active_rounded,
                  color: Color(0xFF059669),
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
            ],
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF0F172A),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (message.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      message,
                      style: const TextStyle(
                        fontSize: 12,
                        color: Color(0xFF475569),
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ],
              ),
            ),
            if (actionUrl != null && actionUrl.isNotEmpty) ...[
              const SizedBox(width: 8),
              ElevatedButton(
                onPressed: () {
                  ScaffoldMessenger.of(context).hideCurrentSnackBar();
                  _notificationsRepo.recordClick(notifId);
                  _handleNotificationUrl(actionUrl);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF059669),
                  foregroundColor: Colors.white,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: Text(
                  actionLabel,
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Future<void> _handleNotificationUrl(String rawUrl) async {
    final url = rawUrl.trim();
    if (url.isEmpty) return;

    final lower = url.toLowerCase();

    // 1. External Web & App URLs (http, https, www, mailto, tel, whatsapp, tg)
    if (lower.startsWith('http://') ||
        lower.startsWith('https://') ||
        lower.startsWith('www.') ||
        lower.startsWith('mailto:') ||
        lower.startsWith('tel:') ||
        lower.startsWith('whatsapp:') ||
        lower.startsWith('tg:')) {
      final launchUri = lower.startsWith('www.')
          ? Uri.parse('https://$url')
          : Uri.parse(url);
      try {
        if (await canLaunchUrl(launchUri)) {
          await launchUrl(launchUri, mode: LaunchMode.externalApplication);
          return;
        } else {
          await launchUrl(launchUri);
          return;
        }
      } catch (e) {
        debugPrint('Could not launch external URL: $e');
      }
      return;
    }

    // 2. Fallback check for domain without protocol (e.g. "google.com", "t.me/channel")
    if (lower.contains('.') && !lower.startsWith('/') && !lower.contains(' ')) {
      try {
        final uri = Uri.parse('https://$url');
        if (await canLaunchUrl(uri)) {
          await launchUrl(uri, mode: LaunchMode.externalApplication);
          return;
        }
      } catch (_) {}
    }

    // 3. Internal User App Tabs & Routes
    if (lower.contains('spin') || lower.contains('wheel')) {
      _navigateToTab(UserNavTab.spin);
    } else if (lower.contains('live') || lower.contains('contest')) {
      _navigateToTab(UserNavTab.live);
    } else if (lower.contains('test')) {
      _navigateToTab(UserNavTab.tests);
    } else if (lower.contains('battle')) {
      _navigateToTab(UserNavTab.battle);
    } else if (lower.contains('tournament')) {
      _navigateToTab(UserNavTab.tournament);
    } else if (lower.contains('reward') || lower.contains('earn')) {
      _navigateToTab(UserNavTab.rewards);
    } else if (lower.contains('leaderboard')) {
      _navigateToTab(UserNavTab.leaderboard);
    } else if (lower.contains('profile')) {
      _navigateToTab(UserNavTab.profile);
    } else if (lower.contains('wallet') || lower.contains('coin')) {
      _navigateToTab(UserNavTab.wallet);
    } else if (lower.contains('home')) {
      _navigateToTab(UserNavTab.home);
    }
  }

  Future<void> _syncPlatformConfigs() async {
    final client = SupabaseConfig.clientSafe;
    if (client == null) return;
    try {
      final flags = await _flagsRepo.getFeatureFlags();
      if (mounted) setState(() => _featureFlags = flags);

      final res = await client.from('app_configs').select();
      if (res.isNotEmpty) {
        for (final row in res) {
          final key = row['key']?.toString();
          final val = row['value'];
          if (val is Map && key == 'advanced_settings') {
            final isMaint = val['maintenance_mode'] == true;
            if (mounted) setState(() => _isUnderMaintenance = isMaint);
          } else if (val is Map && key == 'notification_settings') {
            final inApp = val['enable_in_app'];
            if (inApp is bool && mounted) {
              setState(() => _adminInAppEnabled = inApp);
            }
          }
        }
      }

      // Sync FCM segment topics using real user profile status
      final prefs = await SharedPreferences.getInstance();
      final pushPref = prefs.getBool('notif_pref_push') ?? true;
      await PushNotificationService.syncSegmentTopics(
        pushEnabled: pushPref,
        isPro: _profile.isPro,
      );
    } catch (_) {}
  }

  Future<void> _syncProfileWithDatabase({bool force = false}) async {
    final now = DateTime.now();
    if (!force &&
        _lastProfileSyncAt != null &&
        now.difference(_lastProfileSyncAt!) < const Duration(seconds: 15)) {
      return;
    }
    final client = SupabaseConfig.clientSafe;
    if (client == null) return;
    _lastProfileSyncAt = now;
    try {
      final currentAuthId = client.auth.currentUser?.id;
      final targetId = (currentAuthId != null && currentAuthId.isNotEmpty)
          ? currentAuthId
          : _profile.id;

      final data = await client
          .from('profiles')
          .select()
          .eq('id', targetId)
          .maybeSingle();

      if (data != null && mounted) {
        setState(() {
          _profile = _profile.copyWith(
            coins: (data['coins'] as num?)?.toInt() ?? _profile.coins,
            totalEarned: (data['total_earned'] as num?)?.toInt() ?? _profile.totalEarned,
            totalSpent: (data['total_spent'] as num?)?.toInt() ?? _profile.totalSpent,
            name: data['name']?.toString() ?? _profile.name,
          );
        });
      }
    } catch (_) {}
  }

  @override
  void didUpdateWidget(covariant UserAppShell oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialProfile != null &&
        widget.initialProfile != oldWidget.initialProfile) {
      setState(() {
        _profile = widget.initialProfile!;
      });
    }
  }

  int _unreadNotifications = 0;

  Future<void> _startQuiz(
    TestModel test, [
    List<QuestionModel>? customQuestions,
    Map<String, int>? initialAnswers,
    int? initialSecondsRemaining,
    int? initialIndex,
  ]) async {
    List<QuestionModel> questions = customQuestions ?? [];

    if (questions.isEmpty) {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (_) => const Center(
          child: Card(
            elevation: 8,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.all(Radius.circular(16)),
            ),
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 24, vertical: 20),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(strokeWidth: 2.5),
                  ),
                  SizedBox(width: 16),
                  Text(
                    'Loading questions...',
                    style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                  ),
                ],
              ),
            ),
          ),
        ),
      );

      try {
        final qRes = await TestsRepository().getQuestions(test.id);
        if (qRes is Success<List<QuestionModel>> && qRes.data.isNotEmpty) {
          questions = qRes.data;
        }
      } catch (e) {
        debugPrint('Error loading questions: $e');
      }

      if (mounted) {
        Navigator.of(context, rootNavigator: true).pop();
      }
    }

    if (!mounted) return;

    if (questions.isEmpty) {
      AppToast.error(
        context,
        'No questions are available for this test yet.',
      );
      return;
    }

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => QuizScreen(
          test: test,
          questions: questions,
          userProfile: _profile,
          initialAnswers: initialAnswers,
          initialSecondsRemaining: initialSecondsRemaining,
          initialIndex: initialIndex,
          onExit: () {
            Navigator.of(context).pop();
            if (mounted) setState(() {});
          },
          onSubmitted: (score, accuracy) {
            if (mounted) setState(() {});
          },
        ),
      ),
    );
  }

  void _openTestResult([TestResultModel? result]) {
    final res =
        result ??
        TestResultModel.sampleGeneralScienceMock(
          studentName: _profile.name,
          photoUrl: _profile.profilePhotoUrl,
        );

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => TestResultScreen(
          result: res,
          userProfile: _profile,
          userCoins: _profile.coins,
          onBackToTests: () => Navigator.of(context).pop(),
          onPracticeAgain: () {
            Navigator.of(context).pop();
            setState(() => _activeTab = UserNavTab.tests);
          },
          onMoreTests: () {
            Navigator.of(context).pop();
            setState(() => _activeTab = UserNavTab.tests);
          },
          onNavTabSelected: (tab) {
            Navigator.of(context).pop();
            setState(() => _activeTab = tab);
          },
        ),
      ),
    );
  }


  void _openNotificationsModal() {
    setState(() => _unreadNotifications = 0);
    AppBottomSheet.show(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return AppBottomSheet(
              showDragHandle: true,
              showCloseButton: false,
              scrollable: false,
              maxHeightRatio: 0.85,
              glossy: true,
              accentColor: const Color(0xFF7D22E8),
              title: 'Notifications',
              subtitle: _notificationsList.isNotEmpty
                  ? '${_notificationsList.length} updates & alerts'
                  : 'All caught up',
              leadingIcon: const GlossyIconPod(
                icon: Icons.notifications_active_rounded,
                gradient: AppGlossyGradients.purple,
                color: Color(0xFF7D22E8),
                size: 38,
                iconSize: 20,
                radius: 12,
              ),
              headerTrailing: _notificationsList.isNotEmpty
                  ? Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: () async {
                          await _clearAllNotifications();
                          setModalState(() {});
                        },
                        borderRadius: AppRadii.borderPill,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 7,
                          ),
                          decoration: BoxDecoration(
                            gradient: AppGlossyGradients.porcelainSurface,
                            borderRadius: AppRadii.borderPill,
                            border: Border.all(
                              color: Colors.white,
                              width: 1.5,
                            ),
                            boxShadow: const [
                              BoxShadow(
                                color: Color(0x1A2C3E78),
                                blurRadius: 8,
                                offset: Offset(0, 3),
                              ),
                            ],
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.cleaning_services_rounded,
                                size: 13.5,
                                color: AppGlossyColors.navyBody,
                              ),
                              SizedBox(width: 5),
                              Text(
                                'Clear All',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w800,
                                  color: AppGlossyColors.navyHeading,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    )
                  : null,
              bottomAction: null,
              child: _notificationsList.isEmpty
                  ? Padding(
                      padding: const EdgeInsets.symmetric(vertical: 48),
                      child: Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 88,
                              height: 88,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: AppGlossyGradients.tintedPorcelain(
                                  const Color(0xFF7D22E8),
                                  topAlpha: 28,
                                ),
                                border: Border.all(
                                  color: Colors.white,
                                  width: 2.5,
                                ),
                                boxShadow: AppGlossyShadows.accentedCard(
                                  const Color(0xFF7D22E8),
                                ),
                              ),
                              alignment: Alignment.center,
                              child: const GlossyIconPod(
                                icon: Icons.notifications_off_rounded,
                                gradient: AppGlossyGradients.purple,
                                color: Color(0xFF7D22E8),
                                size: 48,
                                iconSize: 25,
                                circle: true,
                              ),
                            ),
                            const SizedBox(height: 18),
                            const Text(
                              'No notifications',
                              style: TextStyle(
                                fontWeight: FontWeight.w900,
                                color: AppGlossyColors.navyHeading,
                                fontSize: 17,
                                letterSpacing: -0.2,
                              ),
                            ),
                            const SizedBox(height: 5),
                            const Text(
                              'You have cleared all alerts',
                              style: TextStyle(
                                color: AppGlossyColors.navyBody,
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                  : ListView.separated(
                      shrinkWrap: true,
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      physics: const BouncingScrollPhysics(),
                      itemCount: _notificationsList.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 10),
                      itemBuilder: (context, index) {
                    final n = _notificationsList[index];
                    final title = n['title']?.toString() ?? 'Announcement';
                    final message = n['message']?.toString() ?? '';
                    final actionUrl = n['action_url']?.toString();
                    final rawActionLabel = n['action_label']?.toString().trim();
                    final actionLabel = (rawActionLabel != null && rawActionLabel.isNotEmpty) ? rawActionLabel : 'View';
                    final imageUrl = n['image_url']?.toString();
                    final notifId = n['id']?.toString() ?? '';
                    final isRead = _isNotificationReadByUser(n, _profile.id);
                    final type = n['type']?.toString() ?? 'alert';

                    IconData icon = Icons.notifications_rounded;
                    Color iconColor = const Color(0xFF7D22E8);
                    Gradient iconGradient = AppGlossyGradients.purple;

                    if (type == 'alert' || type == 'high') {
                      icon = Icons.campaign_rounded;
                      iconColor = const Color(0xFFF57C08);
                      iconGradient = AppGlossyGradients.amber;
                    } else if (type == 'system') {
                      icon = Icons.info_outline_rounded;
                      iconColor = const Color(0xFF0677E8);
                      iconGradient = AppGlossyGradients.blue;
                    }

                    Widget leadingWidget;
                    if (imageUrl != null && imageUrl.isNotEmpty) {
                      leadingWidget = Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.white, width: 1.8),
                          boxShadow: const [
                            BoxShadow(
                              color: Color(0x1F2C3E78),
                              blurRadius: 8,
                              offset: Offset(0, 3),
                            ),
                          ],
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: Image.network(
                            imageUrl,
                            fit: BoxFit.cover,
                            errorBuilder: (ctx, err, stack) => GlossyIconPod(
                              icon: icon,
                              gradient: iconGradient,
                              color: iconColor,
                              size: 40,
                              iconSize: 20,
                              radius: 10,
                              showShadow: false,
                            ),
                          ),
                        ),
                      );
                    } else {
                      leadingWidget = GlossyIconPod(
                        icon: icon,
                        gradient: iconGradient,
                        color: iconColor,
                        size: 40,
                        iconSize: 20,
                        radius: 12,
                      );
                    }

                    return Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: () {
                          _notificationsRepo.markRead(notifId, userId: _profile.id);
                          Navigator.pop(context);
                          InAppNotificationDialog.show(
                            context: context,
                            notification: n,
                            onAction: (url) {
                              _notificationsRepo.recordClick(notifId);
                              _handleNotificationUrl(url);
                            },
                          );
                        },
                        borderRadius: BorderRadius.circular(16),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            vertical: 11,
                            horizontal: 12,
                          ),
                          decoration: BoxDecoration(
                            gradient: isRead
                                ? AppGlossyGradients.porcelainSurface
                                : AppGlossyGradients.tintedPorcelain(
                                    iconColor,
                                    topAlpha: 22,
                                  ),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: Colors.white,
                              width: 1.8,
                            ),
                            boxShadow: const [
                              BoxShadow(
                                color: Color(0x182C3E78),
                                blurRadius: 12,
                                offset: Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              leadingWidget,
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Row(
                                      children: [
                                        Expanded(
                                          child: Text(
                                            title,
                                            style: TextStyle(
                                              fontWeight: isRead
                                                  ? FontWeight.w700
                                                  : FontWeight.w900,
                                              fontSize: 14,
                                              color: AppGlossyColors.navyHeading,
                                              letterSpacing: -0.2,
                                            ),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                        if (!isRead) ...[
                                          const SizedBox(width: 6),
                                          Container(
                                            width: 8,
                                            height: 8,
                                            decoration: BoxDecoration(
                                              gradient: iconGradient,
                                              shape: BoxShape.circle,
                                              boxShadow: AppGlossyShadows.glow(
                                                iconColor,
                                                blur: 6,
                                                dy: 1,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ],
                                    ),
                                    if (message.isNotEmpty) ...[
                                      const SizedBox(height: 3),
                                      Text(
                                        message,
                                        style: const TextStyle(
                                          fontSize: 12,
                                          color: AppGlossyColors.navyBody,
                                          height: 1.35,
                                        ),
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                              if (actionUrl != null && actionUrl.isNotEmpty) ...[
                                const SizedBox(width: 10),
                                Material(
                                  color: Colors.transparent,
                                  child: InkWell(
                                    onTap: () {
                                      Navigator.pop(context);
                                      _notificationsRepo.recordClick(notifId);
                                      _handleNotificationUrl(actionUrl);
                                    },
                                    borderRadius: AppRadii.borderPill,
                                    child: Container(
                                      decoration: BoxDecoration(
                                        gradient: AppGlossyGradients.primaryCta,
                                        borderRadius: AppRadii.borderPill,
                                        border: Border.all(
                                          color: Colors.white.withValues(
                                            alpha: 0.55,
                                          ),
                                          width: 1.2,
                                        ),
                                        boxShadow: AppGlossyShadows.glow(
                                          const Color(0xFF7D22E8),
                                          blur: 8,
                                          dy: 3,
                                        ),
                                      ),
                                      child: ClipRRect(
                                        borderRadius: AppRadii.borderPill,
                                        child: Stack(
                                          children: [
                                            const Positioned.fill(
                                              child: GlossySheenOverlay(
                                                heightFraction: 0.5,
                                                opacity: 0.30,
                                              ),
                                            ),
                                            Padding(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: 13,
                                                    vertical: 7,
                                                  ),
                                              child: Text(
                                                actionLabel,
                                                style: const TextStyle(
                                                  fontSize: 12,
                                                  fontWeight: FontWeight.w800,
                                                  color: Colors.white,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
            );
          },
        );
      },
    );
  }

  void _openSupportDialog() {
    AppBottomSheet.show(
      context: context,
      builder: (sheetCtx) => _UserSupportChatSheet(profile: _profile),
    );
  }

  void _openFeedbackDialog() {
    int selectedRating = 5;
    final commentController = TextEditingController();

    showDialog(
      context: context,
      builder: (dialogCtx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              title: Row(
                children: const [
                  Icon(Icons.star_rounded, color: Color(0xFFF59E0B)),
                  SizedBox(width: 8),
                  Text(
                    'Rate Your Experience',
                    style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16),
                  ),
                ],
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'How would you rate your mock tests and study experience on Rankearn?',
                    style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(5, (index) {
                      final starNumber = index + 1;
                      final isSelected = starNumber <= selectedRating;
                      return IconButton(
                        icon: Icon(
                          isSelected ? Icons.star_rounded : Icons.star_outline_rounded,
                          color: const Color(0xFFF59E0B),
                          size: 32,
                        ),
                        onPressed: () => setModalState(() => selectedRating = starNumber),
                      );
                    }),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: commentController,
                    decoration: InputDecoration(
                      hintText: 'Share your suggestions or feature requests...',
                      hintStyle: const TextStyle(fontSize: 12),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    maxLines: 3,
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogCtx),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  onPressed: () async {
                    final comment = commentController.text.trim();
                    Navigator.pop(dialogCtx);

                    final client = SupabaseConfig.clientSafe;
                    if (client != null) {
                      final currentAuthId = client.auth.currentUser?.id;
                      final targetUserId = (currentAuthId != null && currentAuthId.isNotEmpty)
                          ? currentAuthId
                          : _profile.id;

                      try {
                        await client.from('feedbacks').insert({
                          'id': 'fb_${DateTime.now().millisecondsSinceEpoch}',
                          'user_id': targetUserId,
                          'user_name': _profile.name,
                          'rating': selectedRating,
                          'comment': comment.isNotEmpty ? comment : 'Rated $selectedRating stars on Rankearn platform.',
                          'created_at': DateTime.now().toIso8601String(),
                        });
                      } catch (_) {}
                    }

                    if (mounted) {
                      AppToast.success(
                        context,
                        'Thank you for rating us $selectedRating ⭐! Your feedback has been recorded.',
                      );
                    }
                  },
                  child: const Text('Submit Feedback', style: TextStyle(color: Colors.white)),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _openAuthScreen({AuthScreenMode mode = AuthScreenMode.login}) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => UserAuthScreen(
          initialMode: mode,
          onAuthSuccess: (profile) async {
            await AuthRepository().saveLocalProfile(profile);
            if (mounted) {
              setState(() {
                _profile = profile;
                _activeTab = UserNavTab.home;
              });
            }
            if (context.mounted) {
              Navigator.of(context).pop();
              AppToast.success(
                context,
                'Welcome back, ${profile.name}!',
              );
            }
          },
        ),
      ),
    );
  }

  void _handleLogout() {
    AppToast.error(
      context,
      'Signed out successfully. Session closed.',
    );
    if (widget.onLogout != null) {
      widget.onLogout!();
    } else {
      _openAuthScreen(mode: AuthScreenMode.login);
    }
  }

  void _openBuyCoinsModal() {
    BuyCoinsModal.show(
      context,
      profile: _profile,
      onTopUpSubmitted: () {
        AppToast.success(
          context,
          'Top-up request submitted! Your coins will be credited within 2-5 minutes once verified by admin.',
        );
      },
    );
  }

  void _navigateToTab(UserNavTab tab) {
    if (tab == UserNavTab.spin && !(_featureFlags['fortune_wheel'] ?? true)) {
      AppToast.warning(
        context,
        'Fortune Wheel is currently paused by administrator.',
      );
      return;
    }
    if (tab == UserNavTab.battle &&
        !(_featureFlags['1v1_battle'] ?? true) &&
        !(_featureFlags['multiplayer_battle'] ?? true)) {
      AppToast.warning(
        context,
        'Battle Arena is currently paused by administrator.',
      );
      return;
    }
    if ((tab == UserNavTab.tests || tab == UserNavTab.categories) &&
        !(_featureFlags['mock_test_series'] ?? true)) {
      AppToast.warning(
        context,
        'Mock Test Series are currently paused by administrator.',
      );
      return;
    }
    if ((tab == UserNavTab.live || tab == UserNavTab.tournament) &&
        !(_featureFlags['live_quiz'] ?? true)) {
      AppToast.warning(
        context,
        'Live Contests are currently paused by administrator.',
      );
      return;
    }
    if (tab == _activeTab) return;
    setState(() {
      _tabHistory.add(_activeTab);
      if (_tabHistory.length > 20) {
        _tabHistory.removeAt(0);
      }
      _activeTab = tab;
    });
    if (tab == UserNavTab.wallet || tab == UserNavTab.home) {
      _syncProfileWithDatabase();
    }
  }

  Future<void> _handleSystemBack() async {
    if (_scaffoldKey.currentState?.isDrawerOpen == true) {
      _scaffoldKey.currentState?.closeDrawer();
      return;
    }
    if (_tabHistory.isNotEmpty) {
      final previousTab = _tabHistory.removeLast();
      setState(() => _activeTab = previousTab);
      return;
    }
    if (_activeTab != UserNavTab.home) {
      setState(() => _activeTab = UserNavTab.home);
      return;
    }
    await _showExitConfirmationDialog();
  }

  Future<void> _showExitConfirmationDialog() async {
    if (_isExitDialogOpen || !mounted) return;
    _isExitDialogOpen = true;
    try {
      final shouldExit = await ExitAppModal.show(context);
      if (shouldExit == true) {
        await SystemNavigator.pop();
      }
    } finally {
      _isExitDialogOpen = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isPro = _profile.subscriptionStatus == 'premium';
    final isDesktop = AppBreakpoints.isDesktop(MediaQuery.of(context).size.width);

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        _handleSystemBack();
      },
      child: AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
              statusBarColor: Colors.white,
              statusBarIconBrightness: Brightness.dark,
              statusBarBrightness: Brightness.light,
              systemNavigationBarColor: Colors.white,
              systemNavigationBarIconBrightness: Brightness.dark,
            ),
      child: Scaffold(
        key: _scaffoldKey,
        drawer: _buildDrawer(),
        appBar: AppHeader(
                coins: _profile.coins,
                userName: _profile.name,
                userPhotoUrl: _profile.profilePhotoUrl,
                isPro: isPro,
                unreadNotifications: _unreadNotifications,
                showMenuButton: true,
                currentTab: _activeTab,
                onTabSelected: _navigateToTab,
                onMenuTap: () => _scaffoldKey.currentState?.openDrawer(),
                onNotificationTap: _openNotificationsModal,
                onSupportTap: _openSupportDialog,
                onCoinsTap: () {
                  _navigateToTab(UserNavTab.wallet);
                },
                onAddCoinsTap: _openBuyCoinsModal,
                onProfileTap: () =>
                    _navigateToTab(UserNavTab.profile),
              ),
        bottomNavigationBar: isDesktop
            ? null
            : AppBottomNav(
                currentTab: _activeTab,
                onTabSelected: _navigateToTab,
              ),
        body: Column(
          children: [
            if (_isUnderMaintenance)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                color: const Color(0xFFFEF3C7),
                child: Row(
                  children: const [
                    Icon(Icons.build_rounded, size: 16, color: Color(0xFFD97706)),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        '⚠️ Maintenance Notice: Platform upgrades in progress. Some features may be temporarily limited.',
                        style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF92400E)),
                      ),
                    ),
                  ],
                ),
              ),
            Expanded(
              child: SafeArea(
                top: false,
                child: Builder(
                  builder: (context) {
                    final activeCanonical = _canonicalTab(_activeTab);
                    _mountedTabs.add(activeCanonical);
                    final activeIndex = _keepAliveTabs.indexOf(activeCanonical);
                    return IndexedStack(
                      index: activeIndex >= 0 ? activeIndex : 0,
                      children: [
                        for (final tab in _keepAliveTabs)
                          _mountedTabs.contains(tab)
                              ? KeyedSubtree(
                                  key: ValueKey<UserNavTab>(tab),
                                  child: _buildTabScreen(tab),
                                )
                              : const SizedBox.shrink(),
                      ],
                    );
                  },
                ),
              ),
      ),
    ],
  ),
),
),
);
}

  Widget _buildTabScreen(UserNavTab tab) => switch (tab) {
          UserNavTab.home => DashboardScreen(
            profile: _profile,
            featureFlags: _featureFlags,
            onStartTest: () => setState(() => _activeTab = UserNavTab.tests),
            onStartTestModel: (test) => _startQuiz(test),
            onResumeTest: (
              test, {
              customQuestions,
              initialAnswers,
              initialSecondsRemaining,
              initialIndex,
            }) {
              _startQuiz(
                test,
                customQuestions,
                initialAnswers,
                initialSecondsRemaining,
                initialIndex,
              );
            },
            onExploreTests: () => _navigateToTab(UserNavTab.tests),
            onJoinContest: () => _navigateToTab(UserNavTab.live),
            onSpinWheel: () => _navigateToTab(UserNavTab.spin),
            onOpenWallet: () => _navigateToTab(UserNavTab.wallet),
            onOpenBattle: () => _navigateToTab(UserNavTab.battle),
            onOpenRefer: () => _navigateToTab(UserNavTab.rewards),
            onOpenScoreCard: () => ScoreCardPreviewModal.show(
              context: context,
              result: TestResultModel.sampleGeneralScienceMock(
                studentName: _profile.name,
                photoUrl: _profile.profilePhotoUrl,
              ),
              profile: _profile,
            ),
          ),
          UserNavTab.categories || UserNavTab.tests => TestSeriesScreen(
            userCoins: _profile.coins,
            userId: _profile.id,
            onStartTest: (test) => _startQuiz(test),
            initialTests: widget.initialTests,
            onOpenBattle: () => setState(() => _activeTab = UserNavTab.battle),
            onSpinWheel: () => setState(() => _activeTab = UserNavTab.spin),
            onOpenLive: () => setState(() => _activeTab = UserNavTab.live),
            onOpenWallet: () => setState(() => _activeTab = UserNavTab.wallet),
            onCoinDeducted: (fee) {
              setState(() {
                _profile = _profile.copyWith(
                  coins: (_profile.coins - fee).clamp(0, 999999999),
                );
              });
            },
            onOpenLeaderboard: () =>
                setState(() => _activeTab = UserNavTab.leaderboard),
            onViewLastResult: _openTestResult,
          ),
          UserNavTab.live || UserNavTab.earn => LiveTestsScreen(
            userCoins: _profile.coins,
            userId: _profile.id,
            onStartTest: (test) => _startQuiz(test),
            onOpenBattle: () => setState(() => _activeTab = UserNavTab.battle),
            onOpenLeaderboard: () =>
                setState(() => _activeTab = UserNavTab.leaderboard),
            onExploreSeries: () =>
                setState(() => _activeTab = UserNavTab.tests),
            onOpenWallet: () => setState(() => _activeTab = UserNavTab.wallet),
            onCoinDeducted: (fee) {
              setState(() {
                _profile = _profile.copyWith(coins: (_profile.coins - fee).clamp(0, 999999999));
              });
            },
          ),
          UserNavTab.leaderboard => LeaderboardScreen(
            profile: _profile,
            onOpenWallet: () => setState(() => _activeTab = UserNavTab.wallet),
            onOpenProfile: () =>
                setState(() => _activeTab = UserNavTab.profile),
            onOpenTests: () => setState(() => _activeTab = UserNavTab.tests),
            onOpenBattle: () => setState(() => _activeTab = UserNavTab.battle),
            onOpenRewards: () =>
                setState(() => _activeTab = UserNavTab.rewards),
          ),
          UserNavTab.battle => BattleHubScreen(
            userCoins: _profile.coins,
            profile: _profile,
            onCoinUpdate: (delta) {
              setState(() {
                _profile = _profile.copyWith(coins: _profile.coins + delta);
              });
            },
            onOpenWallet: () => setState(() => _activeTab = UserNavTab.wallet),
          ),
          UserNavTab.tournament => TournamentScreen(
            profile: _profile,
            onStartTest: (test) => _startQuiz(test),
            onOpenBattle: () => setState(() => _activeTab = UserNavTab.battle),
            onOpenLeaderboard: () =>
                setState(() => _activeTab = UserNavTab.leaderboard),
            onOpenRewards: () =>
                setState(() => _activeTab = UserNavTab.rewards),
            onCoinDeducted: (fee) {
              setState(() {
                _profile = _profile.copyWith(
                  coins: (_profile.coins - fee).clamp(0, 999999999),
                );
              });
            },
          ),
          UserNavTab.rewards => RewardsHubScreen(
            userCoins: _profile.coins,
            profile: _profile,
            onCoinUpdate: (delta) {
              setState(() {
                _profile = _profile.copyWith(coins: _profile.coins + delta);
              });
            },
            onOpenWallet: () => setState(() => _activeTab = UserNavTab.wallet),
            onOpenTests: () => setState(() => _activeTab = UserNavTab.tests),
            onOpenBattle: () => setState(() => _activeTab = UserNavTab.battle),
            onOpenSpinWheel: () => setState(() => _activeTab = UserNavTab.spin),
          ),
          UserNavTab.spin => LuckyWheelScreen(
            currentCoins: _profile.coins,
            userId: _profile.id,
            onBack: () => setState(() => _activeTab = UserNavTab.rewards),
            onRewardClaimed: (coinsWon) {
              setState(() {
                _profile = _profile.copyWith(coins: _profile.coins + coinsWon);
              });
            },
            onOpenWallet: () => setState(() => _activeTab = UserNavTab.wallet),
          ),
          UserNavTab.wallet => WalletScreen(
            profile: _profile,
            onCoinsUpdated: () => setState(() {}),
            onBuyCoins: _openBuyCoinsModal,
            onNavigateToTab: (tab) => setState(() => _activeTab = tab),
            onCoinUpdate: (delta) {
              setState(() {
                _profile = _profile.copyWith(coins: _profile.coins + delta);
              });
            },
          ),
          UserNavTab.profile => ProfileScreen(
            profile: _profile,
            onUpdateProfile: (updated) => setState(() => _profile = updated),
            onLogout: _handleLogout,
            onOpenSupport: _openSupportDialog,
            onOpenFeedback: _openFeedbackDialog,
            onNavigateToTab: _navigateToTab,
          ),
        };

  // --- Slide-out Navigation Drawer with centralized glossy porcelain styling ---
  Widget _buildDrawer() {
    return Drawer(
      elevation: 18,
      shadowColor: const Color(0x331E2A6E),
      backgroundColor: Colors.transparent,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topRight: Radius.circular(24),
          bottomRight: Radius.circular(24),
        ),
      ),
      child: Container(
        decoration: const BoxDecoration(
          borderRadius: BorderRadius.only(
            topRight: Radius.circular(24),
            bottomRight: Radius.circular(24),
          ),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFFFFFFFF),
              Color(0xFFF9FBFF),
              Color(0xFFEEF3FF),
            ],
            stops: [0.0, 0.55, 1.0],
          ),
          border: Border(
            right: BorderSide(color: Colors.white, width: 2.0),
          ),
        ),
        child: ClipRRect(
          borderRadius: const BorderRadius.only(
            topRight: Radius.circular(24),
            bottomRight: Radius.circular(24),
          ),
          child: SafeArea(
            child: Column(
              children: [
                // Glossy Emerald Drawer Header
                Container(
                  margin: const EdgeInsets.fromLTRB(12, 12, 12, 4),
                  decoration: AppGlossyDecorations.glossyButton(
                    color: const Color(0xFF059669),
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        Color(0xFF34D399),
                        Color(0xFF10B981),
                        Color(0xFF059669),
                        Color(0xFF047857),
                      ],
                      stops: [0.0, 0.30, 0.72, 1.0],
                    ),
                    radius: 20,
                    blur: 16,
                    dy: 6,
                    borderOpacity: 0.65,
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(19),
                    child: Stack(
                      children: [
                        // Ambient translucent glass orbs
                        const Positioned(
                          right: -20,
                          top: -24,
                          child: IgnorePointer(
                            child: SizedBox(
                              width: 96,
                              height: 96,
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: Color(0x28FFFFFF),
                                ),
                              ),
                            ),
                          ),
                        ),
                        const Positioned(
                          right: 42,
                          bottom: -26,
                          child: IgnorePointer(
                            child: SizedBox(
                              width: 68,
                              height: 68,
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: Color(0x1EFFFFFF),
                                ),
                              ),
                            ),
                          ),
                        ),
                        // Top softbox glass sheen
                        const Positioned.fill(
                          child: GlossySheenOverlay(
                            heightFraction: 0.50,
                            opacity: 0.34,
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 16,
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 46,
                                height: 46,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  gradient: const LinearGradient(
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                    colors: [
                                      Color(0xFFFFFFFF),
                                      Color(0xFFF3F6FF),
                                      Color(0xFFE5ECFF),
                                    ],
                                  ),
                                  border: Border.all(
                                    color: Colors.white,
                                    width: 2.0,
                                  ),
                                  boxShadow: const [
                                    BoxShadow(
                                      color: Color(0x38044E3B),
                                      blurRadius: 10,
                                      offset: Offset(0, 4),
                                    ),
                                  ],
                                ),
                                alignment: Alignment.center,
                                child: ShaderMask(
                                  blendMode: BlendMode.srcIn,
                                  shaderCallback: (bounds) =>
                                      AppGlossyGradients.primaryCta
                                          .createShader(bounds),
                                  child: const Text(
                                    'R',
                                    style: TextStyle(
                                      fontSize: 25,
                                      fontWeight: FontWeight.w900,
                                      color: Colors.white,
                                      height: 1.0,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      'Rankearn',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 19,
                                        fontWeight: FontWeight.w900,
                                        letterSpacing: -0.3,
                                        shadows: [
                                          Shadow(
                                            color: Color(0x38022C22),
                                            blurRadius: 6,
                                            offset: Offset(0, 2),
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(height: 3),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 2,
                                      ),
                                      decoration: BoxDecoration(
                                        color: const Color(0x30FFFFFF),
                                        borderRadius: BorderRadius.circular(10),
                                        border: Border.all(
                                          color: const Color(0x4DFFFFFF),
                                          width: 0.8,
                                        ),
                                      ),
                                      child: const Text(
                                        'Learning with Earning',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 9.5,
                                          fontWeight: FontWeight.w700,
                                          letterSpacing: 0.5,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // Scrollable List of Navigation items
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    children: [
                      _buildDrawerNavItem(
                        icon: Icons.home_rounded,
                        label: 'Home Dashboard',
                        tab: UserNavTab.home,
                        accent: const Color(0xFF10B981),
                        podGradient: AppGlossyGradients.emerald,
                      ),
                      if (_featureFlags['mock_test_series'] ?? true)
                        _buildDrawerNavItem(
                          icon: Icons.feed_outlined,
                          label: 'Test Series & Mocks',
                          tab: UserNavTab.tests,
                          accent: const Color(0xFF0677E8),
                          podGradient: AppGlossyGradients.blue,
                        ),
                      if (_featureFlags['live_quiz'] ?? true)
                        _buildDrawerNavItem(
                          icon: Icons.sensors_rounded,
                          label: 'Live Tests & Contests',
                          tab: UserNavTab.live,
                          accent: const Color(0xFFE11D48),
                          podGradient: AppGlossyGradients.crimson,
                        ),
                      if ((_featureFlags['1v1_battle'] ?? true) ||
                          (_featureFlags['multiplayer_battle'] ?? true))
                        _buildDrawerNavItem(
                          icon: Icons.sports_kabaddi_rounded,
                          label: '1v1 Quiz Battle',
                          tab: UserNavTab.battle,
                          accent: const Color(0xFF7D22E8),
                          podGradient: AppGlossyGradients.purple,
                        ),
                      if (_featureFlags['live_quiz'] ?? true)
                        _buildDrawerNavItem(
                          icon: Icons.emoji_events_rounded,
                          label: 'Live Contests',
                          tab: UserNavTab.tournament,
                          accent: const Color(0xFFF57C08),
                          podGradient: AppGlossyGradients.amber,
                        ),
                      _buildDrawerNavItem(
                        icon: Icons.emoji_events_outlined,
                        label: 'Leaderboard Rankings',
                        tab: UserNavTab.leaderboard,
                        accent: const Color(0xFFD97706),
                        podGradient: AppGlossyGradients.amber,
                      ),
                      if ((_featureFlags['fortune_wheel'] ?? true) ||
                          (_featureFlags['referral_earn'] ?? true))
                        _buildDrawerNavItem(
                          icon: Icons.card_giftcard_rounded,
                          label: 'Fortune Wheel & Rewards',
                          tab: UserNavTab.rewards,
                          accent: const Color(0xFF9333EA),
                          podGradient: AppGlossyGradients.primaryCta,
                        ),
                      _buildDrawerNavItem(
                        icon: Icons.account_balance_wallet_rounded,
                        label: 'Wallet & Coins',
                        tab: UserNavTab.wallet,
                        accent: const Color(0xFF059669),
                        podGradient: AppGlossyGradients.emerald,
                      ),
                      _buildDrawerNavItem(
                        icon: Icons.person_outline_rounded,
                        label: 'Candidate Profile',
                        tab: UserNavTab.profile,
                        accent: const Color(0xFF0677E8),
                        podGradient: AppGlossyGradients.blue,
                      ),

                      const SizedBox(height: 12),
                      Container(
                        height: 1.2,
                        margin: const EdgeInsets.symmetric(horizontal: 6),
                        decoration: const BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              Color(0x00DCE4F5),
                              Color(0xFFD5DDF0),
                              Color(0x00DCE4F5),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),

                      const Padding(
                        padding: EdgeInsets.only(left: 8, bottom: 8),
                        child: Text(
                          'HELP & SUPPORT',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w900,
                            color: Color(0xFF64748B),
                            letterSpacing: 1.1,
                          ),
                        ),
                      ),

                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 6,
                        ),
                        decoration: AppGlossyDecorations.porcelainCard(
                          radius: 18,
                          borderWidth: 1.6,
                        ),
                        child: Column(
                          children: [
                            _buildDrawerActionTile(
                              icon: Icons.chat_bubble_outline,
                              label: 'Support Chat',
                              accent: const Color(0xFF0677E8),
                              onTap: () {
                                Navigator.pop(context);
                                _openSupportDialog();
                              },
                            ),
                            _buildDrawerActionTile(
                              icon: Icons.star_outline,
                              label: 'Give Feedback',
                              accent: const Color(0xFFF59E0B),
                              onTap: () {
                                Navigator.pop(context);
                                _openFeedbackDialog();
                              },
                            ),
                            _buildDrawerActionTile(
                              icon: Icons.mail_outline,
                              label: 'Contact Us',
                              accent: const Color(0xFF10B981),
                              onTap: () {
                                Navigator.pop(context);
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) => const ContactUsScreen(),
                                  ),
                                );
                              },
                            ),
                            _buildDrawerActionTile(
                              icon: Icons.shield_outlined,
                              label: 'Privacy Policy',
                              accent: const Color(0xFF7C3AED),
                              onTap: () {
                                Navigator.pop(context);
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) => const PrivacyPolicyScreen(),
                                  ),
                                );
                              },
                            ),
                            _buildDrawerActionTile(
                              icon: Icons.description_outlined,
                              label: 'Terms of Use',
                              accent: const Color(0xFF4F46E5),
                              onTap: () {
                                Navigator.pop(context);
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) => const TermsOfUseScreen(),
                                  ),
                                );
                              },
                            ),
                            _buildDrawerActionTile(
                              icon: Icons.info_outline_rounded,
                              label: 'About Us',
                              accent: const Color(0xFF0EA5E9),
                              onTap: () {
                                Navigator.pop(context);
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) => const AboutUsScreen(),
                                  ),
                                );
                              },
                            ),
                            _buildDrawerActionTile(
                              icon: Icons.public_rounded,
                              label: 'Social Handles',
                              accent: const Color(0xFFEC4899),
                              onTap: () {
                                Navigator.pop(context);
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) => const SocialHandlesScreen(),
                                  ),
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                // Glossy Logout pill at drawer bottom
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 4, 12, 12),
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(16),
                      onTap: () {
                        Navigator.pop(context);
                        _handleLogout();
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 11,
                        ),
                        decoration: AppGlossyDecorations.porcelainCard(
                          radius: 16,
                          accent: const Color(0xFFE11D48),
                          borderWidth: 1.6,
                          topAlpha: 28,
                        ),
                        child: const Row(
                          children: [
                            GlossyIconPod(
                              icon: Icons.logout_rounded,
                              gradient: AppGlossyGradients.crimson,
                              color: Color(0xFFE11D48),
                              size: 30,
                              iconSize: 16,
                              radius: 9,
                              showShadow: false,
                            ),
                            SizedBox(width: 12),
                            Text(
                              'Logout',
                              style: TextStyle(
                                fontWeight: FontWeight.w800,
                                color: Color(0xFFE11D48),
                                fontSize: 13.5,
                              ),
                            ),
                            Spacer(),
                            Icon(
                              Icons.chevron_right_rounded,
                              size: 18,
                              color: Color(0xFFE11D48),
                            ),
                          ],
                        ),
                      ),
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

  Widget _buildDrawerNavItem({
    required IconData icon,
    required String label,
    required UserNavTab tab,
    Color accent = const Color(0xFF0677E8),
    Gradient? podGradient,
  }) {
    final isSelected = _activeTab == tab;

    return Padding(
      padding: const EdgeInsets.only(bottom: 5),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: () {
            Navigator.pop(context);
            _navigateToTab(tab);
          },
          child: isSelected
              ? Container(
                  decoration: AppGlossyDecorations.glossyButton(
                    color: const Color(0xFF10B981),
                    gradient: AppGlossyGradients.emerald,
                    radius: 14,
                    blur: 12,
                    dy: 4,
                    borderOpacity: 0.65,
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(13),
                    child: Stack(
                      children: [
                        const Positioned.fill(
                          child: GlossySheenOverlay(
                            heightFraction: 0.48,
                            opacity: 0.30,
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 8,
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 30,
                                height: 30,
                                decoration: BoxDecoration(
                                  color: const Color(0x3DFFFFFF),
                                  borderRadius: BorderRadius.circular(9),
                                  border: Border.all(
                                    color: const Color(0x66FFFFFF),
                                    width: 1.0,
                                  ),
                                ),
                                alignment: Alignment.center,
                                child: Icon(
                                  icon,
                                  color: Colors.white,
                                  size: 17,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  label,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w800,
                                    fontSize: 13,
                                    shadows: [
                                      Shadow(
                                        color: Color(0x33052E16),
                                        blurRadius: 4,
                                        offset: Offset(0, 1),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              const Icon(
                                Icons.chevron_right_rounded,
                                color: Colors.white,
                                size: 18,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              : Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(14),
                    color: Colors.transparent,
                  ),
                  child: Row(
                    children: [
                      GlossyIconPod(
                        icon: icon,
                        gradient: podGradient,
                        color: accent,
                        size: 30,
                        iconSize: 16,
                        radius: 9,
                        showShadow: false,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: AppGlossyColors.navyHeading,
                            fontWeight: FontWeight.w700,
                            fontSize: 13,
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

  Widget _buildDrawerActionTile({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    Color accent = const Color(0xFF64748B),
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 7),
          child: Row(
            children: [
              Container(
                width: 26,
                height: 26,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      accent.withValues(alpha: 0.16),
                      accent.withValues(alpha: 0.08),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: accent.withValues(alpha: 0.22),
                    width: 0.9,
                  ),
                ),
                alignment: Alignment.center,
                child: Icon(icon, color: accent, size: 15),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppGlossyColors.navyBody,
                    fontWeight: FontWeight.w600,
                    fontSize: 12.2,
                  ),
                ),
              ),
              Icon(
                Icons.chevron_right_rounded,
                size: 16,
                color: accent.withValues(alpha: 0.55),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _UserSupportChatSheet extends StatefulWidget {
  final UserProfile profile;
  const _UserSupportChatSheet({required this.profile});

  @override
  State<_UserSupportChatSheet> createState() => _UserSupportChatSheetState();
}

class _UserSupportChatSheetState extends State<_UserSupportChatSheet> {
  final _messageController = TextEditingController();
  final _scrollController = ScrollController();
  StreamSubscription<List<Map<String, dynamic>>>? _messagesSub;
  List<Map<String, dynamic>> _messages = [];
  String? _activeTicketId;
  bool _isLoading = true;
  late final String _targetUserId;

  @override
  void initState() {
    super.initState();
    final client = SupabaseConfig.clientSafe;
    final currentAuthId = client?.auth.currentUser?.id;
    _targetUserId = (currentAuthId != null && currentAuthId.isNotEmpty)
        ? currentAuthId
        : widget.profile.id;

    _initChat();
  }

  Future<void> _initChat() async {
    final client = SupabaseConfig.clientSafe;
    if (client == null) {
      if (mounted) setState(() => _isLoading = false);
      return;
    }

    try {
      final ticketRes = await client
          .from('support_tickets')
          .select()
          .eq('user_id', _targetUserId)
          .order('last_updated', ascending: false)
          .limit(1)
          .maybeSingle();

      if (ticketRes != null) {
        _activeTicketId = ticketRes['id']?.toString();
        if (_activeTicketId != null) {
          _subscribeToMessages(_activeTicketId!);
          return;
        }
      }
    } catch (e) {
      debugPrint('Support initChat error: $e');
    }

    if (mounted) setState(() => _isLoading = false);
  }

  String _formatLocalTime(DateTime dt) {
    final local = dt.toLocal();
    final hour12 = local.hour % 12 == 0 ? 12 : local.hour % 12;
    final minute = local.minute.toString().padLeft(2, '0');
    final period = local.hour >= 12 ? 'PM' : 'AM';
    return '$hour12:$minute $period';
  }

  String _parseMessageTime(dynamic rawCreatedAt) {
    if (rawCreatedAt == null) return '';
    var raw = rawCreatedAt.toString().trim();
    if (raw.isEmpty) return '';
    // Ensure timestamps without an explicit offset are treated as UTC
    final hasTz = raw.endsWith('Z') ||
        raw.endsWith('z') ||
        RegExp(r'[+-]\d{2}(:\d{2})?$').hasMatch(raw);
    if (!hasTz && raw.contains('T')) {
      raw = '${raw}Z';
    }
    final parsed = DateTime.tryParse(raw);
    if (parsed == null) return '';
    return _formatLocalTime(parsed);
  }

  void _subscribeToMessages(String ticketId) {
    _messagesSub?.cancel();
    final client = SupabaseConfig.clientSafe;
    if (client == null) {
      if (mounted) setState(() => _isLoading = false);
      return;
    }

    _messagesSub = client
        .from('support_messages')
        .stream(primaryKey: ['id'])
        .eq('ticket_id', ticketId)
        .order('created_at', ascending: true)
        .handleError((err) {
          debugPrint('User app support messages stream notice: $err');
        })
        .listen(
      (data) {
        if (!mounted) return;
        final updated = data.map<Map<String, dynamic>>((m) => <String, dynamic>{
          'isUser': m['role'] == 'user',
          'text': m['text']?.toString() ?? '',
          'time': _parseMessageTime(m['created_at']),
        }).toList();

        setState(() {
          _messages = updated;
          _isLoading = false;
        });

        _scrollToBottom();
      },
      onError: (err) {
        debugPrint('Support messages stream error: $err');
        if (mounted) setState(() => _isLoading = false);
      },
    );
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _scrollController.hasClients) {
        _scrollController.animateTo(
          0.0,
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _sendMessage() async {
    final text = _messageController.text.trim();
    if (text.isEmpty) return;

    final client = SupabaseConfig.clientSafe;
    final timeNow = _formatLocalTime(DateTime.now());

    setState(() {
      _messages = [
        ..._messages,
        <String, dynamic>{
          'isUser': true,
          'text': text,
          'time': timeNow,
        },
      ];
    });
    _messageController.clear();
    _scrollToBottom();

    if (client != null) {
      try {
        final nowIso = DateTime.now().toUtc().toIso8601String();
        final currentAuthId = client.auth.currentUser?.id;

        if (_activeTicketId == null) {
          _activeTicketId = 'tk_${DateTime.now().millisecondsSinceEpoch}';
          await client.from('support_tickets').insert({
            'id': _activeTicketId,
            'user_id': _targetUserId,
            'user_name': widget.profile.name,
            'user_email': widget.profile.email,
            'last_message': text,
            'status': 'open',
            'unread_count': 1,
            'created_at': nowIso,
            'last_updated': nowIso,
          });

          _subscribeToMessages(_activeTicketId!);
        } else {
          await client.from('support_tickets').update({
            'last_message': text,
            'status': 'open',
            'last_updated': nowIso,
          }).eq('id', _activeTicketId!);
        }

        await client.from('support_messages').insert({
          'id': 'msg_${DateTime.now().millisecondsSinceEpoch}',
          'ticket_id': _activeTicketId!,
          'sender_id': (currentAuthId != null && currentAuthId.isNotEmpty)
              ? currentAuthId
              : _targetUserId,
          'sender_name': widget.profile.name,
          'text': text,
          'role': 'user',
          'created_at': nowIso,
        });
      } catch (e) {
        debugPrint('Support sendMessage error: $e');
      }
    }
  }

  @override
  void dispose() {
    _messagesSub?.cancel();
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: AppBottomSheet(
        showDragHandle: true,
        showCloseButton: false,
        scrollable: false,
        maxHeightRatio: 0.85,
        glossy: true,
        accentColor: const Color(0xFF7C3AED),
        title: 'Live Support Chat',
        subtitle: 'Rankearn Helpdesk Online',
        leadingIcon: const GlossyIconPod(
          icon: Icons.support_agent_rounded,
          gradient: AppGlossyGradients.purple,
          color: Color(0xFF7C3AED),
          size: 40,
          iconSize: 21,
          radius: 12,
        ),
        headerTrailing: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFFECFDF5), Color(0xFFD1FAE5)],
            ),
            borderRadius: AppRadii.borderPill,
            border: Border.all(
              color: Colors.white,
              width: 1.3,
            ),
            boxShadow: const [
              BoxShadow(
                color: Color(0x2610B981),
                blurRadius: 7,
                offset: Offset(0, 2.5),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 7,
                height: 7,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0xFF34D399), Color(0xFF059669)],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Color(0x6610B981),
                      blurRadius: 4,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              const Text(
                'Online',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF047857),
                ),
              ),
            ],
          ),
        ),
        bottomAction: Row(
          children: [
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0xFFFFFFFF), Color(0xFFF3F6FD)],
                  ),
                  borderRadius: AppRadii.borderPill,
                  border: Border.all(
                    color: Colors.white,
                    width: 1.5,
                  ),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x161E293B),
                      blurRadius: 9,
                      offset: Offset(0, 3),
                    ),
                  ],
                ),
                child: TextField(
                  controller: _messageController,
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                    color: AppGlossyColors.navyHeading,
                  ),
                  decoration: const InputDecoration(
                    hintText: 'Type your message...',
                    hintStyle: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFF94A3B8),
                    ),
                    filled: false,
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 12,
                    ),
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                  ),
                  onSubmitted: (_) => _sendMessage(),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color(0xFFA855F7),
                    Color(0xFF7C3AED),
                    Color(0xFF5B21B6),
                  ],
                ),
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.65),
                  width: 1.4,
                ),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x4D6D28D9),
                    blurRadius: 12,
                    offset: Offset(0, 4),
                  ),
                ],
              ),
              child: Material(
                color: Colors.transparent,
                shape: const CircleBorder(),
                child: InkWell(
                  onTap: _sendMessage,
                  customBorder: const CircleBorder(),
                  child: ClipOval(
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        Positioned(
                          left: 0,
                          right: 0,
                          top: 0,
                          height: 20,
                          child: IgnorePointer(
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [
                                    Colors.white.withValues(alpha: 0.42),
                                    Colors.white.withValues(alpha: 0.0),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                        const Icon(
                          Icons.send_rounded,
                          color: Colors.white,
                          size: 19,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: (screenHeight * 0.56) < 240.0
                ? (screenHeight * 0.56).clamp(0.0, 240.0)
                : 240.0,
            maxHeight: (screenHeight * 0.56).clamp(0.0, 560.0),
          ),
          child: _isLoading
              ? const Center(
                  child: CircularProgressIndicator(color: Color(0xFF7C3AED)),
                )
              : _messages.isEmpty
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const GlossyIconPod(
                              icon: Icons.chat_bubble_rounded,
                              gradient: AppGlossyGradients.purple,
                              color: Color(0xFF7C3AED),
                              size: 52,
                              iconSize: 26,
                              circle: true,
                              showShadow: true,
                            ),
                            const SizedBox(height: 12),
                            Text(
                              'Hello ${widget.profile.name}! 👋',
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 15,
                                color: AppGlossyColors.navyHeading,
                              ),
                            ),
                            const SizedBox(height: 6),
                            const Text(
                              'Need help with tests, wallets, or payouts?\nSend a message below to start a live support ticket.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 12.5,
                                color: AppGlossyColors.navyBody,
                                height: 1.4,
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                  : ListView.builder(
                        controller: _scrollController,
                        reverse: true,
                        padding: const EdgeInsets.fromLTRB(6, 10, 6, 10),
                        itemCount: _messages.length,
                        itemBuilder: (context, idx) {
                          final m = _messages[_messages.length - 1 - idx];
                          final isUser = m['isUser'] == true;
                          final bubbleRadius = BorderRadius.only(
                            topLeft: const Radius.circular(18),
                            topRight: const Radius.circular(18),
                            bottomLeft: Radius.circular(isUser ? 18 : 5),
                            bottomRight: Radius.circular(isUser ? 5 : 18),
                          );
                          return Align(
                            alignment: isUser
                                ? Alignment.centerRight
                                : Alignment.centerLeft,
                            child: Container(
                              margin: const EdgeInsets.symmetric(vertical: 4),
                              constraints: const BoxConstraints(maxWidth: 300),
                              decoration: BoxDecoration(
                                gradient: isUser
                                    ? const LinearGradient(
                                        begin: Alignment.topCenter,
                                        end: Alignment.bottomCenter,
                                        colors: [
                                          Color(0xFF10D981),
                                          Color(0xFF05B36E),
                                          Color(0xFF04925A),
                                        ],
                                      )
                                    : const LinearGradient(
                                        begin: Alignment.topLeft,
                                        end: Alignment.bottomRight,
                                        colors: [
                                          Color(0xFFFFFFFF),
                                          Color(0xFFF1F5FF),
                                        ],
                                      ),
                                borderRadius: bubbleRadius,
                                border: Border.all(
                                  color: isUser
                                      ? Colors.white.withValues(alpha: 0.42)
                                      : Colors.white,
                                  width: 1.2,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: isUser
                                        ? const Color(0x33059669)
                                        : const Color(0x141E293B),
                                    blurRadius: 8,
                                    offset: const Offset(0, 3),
                                  ),
                                ],
                              ),
                              child: ClipRRect(
                                borderRadius: bubbleRadius,
                                child: Stack(
                                  children: [
                                    if (isUser)
                                      Positioned(
                                        left: 0,
                                        right: 0,
                                        top: 0,
                                        height: 18,
                                        child: IgnorePointer(
                                          child: DecoratedBox(
                                            decoration: BoxDecoration(
                                              gradient: LinearGradient(
                                                begin: Alignment.topCenter,
                                                end: Alignment.bottomCenter,
                                                colors: [
                                                  Colors.white
                                                      .withValues(alpha: 0.28),
                                                  Colors.white
                                                      .withValues(alpha: 0.0),
                                                ],
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 14,
                                        vertical: 9.5,
                                      ),
                                      child: Column(
                                        crossAxisAlignment: isUser
                                            ? CrossAxisAlignment.end
                                            : CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            m['text'] ?? '',
                                            style: TextStyle(
                                              color: isUser
                                                  ? Colors.white
                                                  : AppGlossyColors.navyHeading,
                                              fontSize: 13.5,
                                              fontWeight: FontWeight.w600,
                                              height: 1.35,
                                            ),
                                          ),
                                          if ((m['time'] ?? '').isNotEmpty) ...[
                                            const SizedBox(height: 3),
                                            Text(
                                              m['time'] ?? '',
                                              style: TextStyle(
                                                color: isUser
                                                    ? Colors.white
                                                        .withValues(alpha: 0.85)
                                                    : const Color(0xFF64748B),
                                                fontSize: 10,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                          ],
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
        ),
      ),
    );
  }
}
