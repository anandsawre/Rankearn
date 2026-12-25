import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:design_system/design_system.dart';
import 'package:data_layer/data_layer.dart';
import '../about/about_us_screen.dart';
import '../about/contact_us_screen.dart';
import '../about/privacy_policy_screen.dart';
import '../about/social_handles_screen.dart';
import '../about/terms_of_use_screen.dart';

enum AuthScreenMode { login, signUp }

/// Complete Responsive Production-Ready Rankearn User Authentication Screen
/// Direct visual parity with Student Learning Hero on the left,
/// and modern admin-style structured Auth Card on the right with brand green theme.
class UserAuthScreen extends StatefulWidget {
  final AuthScreenMode initialMode;
  final void Function(UserProfile profile)? onAuthSuccess;
  final VoidCallback? onBackToHome;
  final VoidCallback? onNavigateToTests;
  final VoidCallback? onNavigateToLive;
  final VoidCallback? onNavigateToBattle;
  final VoidCallback? onNavigateToRewards;

  const UserAuthScreen({
    super.key,
    this.initialMode = AuthScreenMode.login,
    this.onAuthSuccess,
    this.onBackToHome,
    this.onNavigateToTests,
    this.onNavigateToLive,
    this.onNavigateToBattle,
    this.onNavigateToRewards,
  });

  @override
  State<UserAuthScreen> createState() => _UserAuthScreenState();
}

class _UserAuthScreenState extends State<UserAuthScreen> {
  final AuthRepository _authRepository = AuthRepository();
  final _formKey = GlobalKey<FormState>();
  StreamSubscription<dynamic>? _authSubscription;

  late AuthScreenMode _mode;

  // Form Controllers & Focus Nodes
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _referralController = TextEditingController();
  final _phoneFocusNode = FocusNode();
  String? _selectedExamGoal;

  bool _rememberMe = true;
  bool _agreeToTerms = true;
  bool _isLoading = false;
  bool _needsEmailVerification = false;
  bool _isResendingVerification = false;
  String? _errorMessage;
  String? _infoMessage;
  final ScrollController _scrollController = ScrollController();

  final List<String> _examGoals = const [
    '70th BPSC Prelims & Mains',
    'UPSC Civil Services',
    'SSC CGL & CHSL',
    'Railway RRB NTPC',
    'Banking & Insurance (IBPS/SBI)',
    'Class 11-12 Boards & Foundation',
    'Class 9-10 Foundation',
    'Teaching Exams (CTET/STET)',
  ];

  @override
  void initState() {
    super.initState();
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    _mode = widget.initialMode;
    _phoneFocusNode.addListener(() {
      if (mounted) setState(() {});
    });
    _authSubscription = _authRepository.authStateChanges.listen((authState) async {
      final session = authState.session;
      if (session != null &&
          (authState.event.name == 'signedIn' ||
           authState.event.name == 'tokenRefreshed')) {
        final res = await _authRepository.getProfile(session.user.id);
        if (res is Success<UserProfile> && mounted) {
          _handleSuccess(res.data);
        }
      }
    });
  }

  @override
  void dispose() {
    _authSubscription?.cancel();
    _scrollController.dispose();
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _referralController.dispose();
    _phoneFocusNode.dispose();
    super.dispose();
  }

  void _switchMode(AuthScreenMode newMode) {
    setState(() {
      _mode = newMode;
      _errorMessage = null;
      _infoMessage = null;
      _needsEmailVerification = false;
    });
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        0,
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOut,
      );
    }
  }

  // --- Submission Logic ---
  Future<void> _handleSubmit() async {
    if (!_formKey.currentState!.validate()) return;

    if (_mode == AuthScreenMode.signUp && !_agreeToTerms) {
      setState(() {
        _errorMessage = 'Please accept the Terms of Service and Privacy Policy to continue.';
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
      _infoMessage = null;
      _needsEmailVerification = false;
    });

    final email = _emailController.text.trim();
    final phone = _phoneController.text.trim();
    final password = _passwordController.text.trim();
    final name = _nameController.text.trim().isNotEmpty ? _nameController.text.trim() : 'Rankearn Aspirant';

    try {
      if (_mode == AuthScreenMode.login) {
        final identifier = email;

        final res = await _authRepository.signInWithIdentifier(
          identifier: identifier,
          password: password,
          rememberMe: _rememberMe,
        );

        if (!mounted) return;
        if (res is Success<UserProfile>) {
          _handleSuccess(res.data);
          return;
        } else if (res is Failure<UserProfile>) {
          final rawMsg = res.message;
          setState(() {
            _needsEmailVerification = rawMsg.toLowerCase().contains('email not confirmed');
            _errorMessage = _formatAuthError(rawMsg);
          });
        }
      } else {
        // Sign Up Mode
        final referralCode = _referralController.text.trim();
        final res = await _authRepository.signUp(
          email: email,
          password: password,
          name: name,
          phone: phone,
          examGoal: _selectedExamGoal,
          referralCode: referralCode.isNotEmpty ? referralCode.toUpperCase() : null,
        );

        if (!mounted) return;
        if (res is Success<UserProfile>) {
          _handleSuccess(res.data);
          return;
        } else if (res is Failure<UserProfile>) {
          final rawMsg = res.message;
          setState(() {
            _needsEmailVerification = rawMsg.toLowerCase().contains('email not confirmed');
            _errorMessage = _formatAuthError(rawMsg);
          });
        }
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = _formatAuthError(e.toString());
      });
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _handleResendVerification() async {
    final email = _emailController.text.trim();
    if (email.isEmpty || !email.contains('@')) {
      setState(() {
        _errorMessage = 'Please enter a valid email address to resend verification.';
      });
      return;
    }

    setState(() {
      _isResendingVerification = true;
      _infoMessage = null;
    });

    try {
      final res = await _authRepository.resendVerificationEmail(email);
      if (!mounted) return;
      if (res is Success<bool>) {
        setState(() {
          _errorMessage = null;
          _needsEmailVerification = false;
          _infoMessage =
              'Verification link sent to $email. Please check your inbox and spam folder.';
        });
      } else if (res is Failure) {
        setState(() {
          _errorMessage = _formatAuthError((res as Failure).message);
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _errorMessage = _formatAuthError(e.toString()));
      }
    } finally {
      if (mounted) {
        setState(() => _isResendingVerification = false);
      }
    }
  }

  String _formatAuthError(String? raw) {
    if (raw == null || raw.trim().isEmpty) {
      return 'Authentication failed. Please verify your credentials.';
    }
    final lower = raw.toLowerCase();
    if (lower.contains('timeout') || lower.contains('timeoutexception') || lower.contains('504')) {
      return 'Server connection timed out (Supabase is not responding). Please verify if your Supabase project is active or unpaused in your Supabase dashboard.';
    }
    if (lower.contains('invalid login credentials') || lower.contains('invalid_credentials')) {
      return 'Invalid email/phone or password. Please verify and try again.';
    }
    if (lower.contains('user already registered') || lower.contains('already in use') || lower.contains('duplicate key') || lower.contains('already registered')) {
      return 'An account with this email or mobile number already exists. Please login.';
    }
    if (lower.contains('email not confirmed')) {
      return 'Please verify your email address before logging in.';
    }
    if (lower.contains('password should be at least 6 characters') || lower.contains('weak_password')) {
      return 'Password must be at least 6 characters.';
    }
    if (lower.contains('rate limit')) {
      return 'Too many login attempts. Please wait a minute and try again.';
    }
    if (lower.contains('database not connected') || lower.contains('socketexception') || lower.contains('failed host lookup')) {
      return 'Unable to connect to server. Please check your internet connection.';
    }
    return raw;
  }

  void _handleSuccess(UserProfile profile) {
    _authRepository.saveLocalProfile(profile, rememberMe: _rememberMe);
    if (widget.onAuthSuccess != null) {
      widget.onAuthSuccess!(profile);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Welcome, ${profile.name}! Authentication successful.'),
          backgroundColor: const Color(0xFF00B96B),
        ),
      );
    }
  }

  // --- Social Logins ---
  Future<void> _handleGoogleLogin() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
      _infoMessage = null;
      _needsEmailVerification = false;
    });
    try {
      final success = await _authRepository.signInWithGoogleOAuth();
      if (!success && mounted) {
        setState(() {
          _errorMessage = 'Google sign in could not be initiated. Please verify your connection.';
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = 'Google sign in error: $e';
        });
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _handlePhoneLogin() {
    _openPhoneAuthModal();
  }

  // --- Phone OTP Modal Flow ---
  void _openPhoneAuthModal() {
    final phoneController = TextEditingController(text: '+91 ');
    final otpController = TextEditingController();
    bool otpSent = false;
    bool isSubmitting = false;
    String? modalError;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setModalState) {
          return AlertDialog(
            scrollable: true,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            title: Row(
              children: [
                const Icon(Icons.phone_iphone_rounded, color: Color(0xFF00B96B)),
                const SizedBox(width: 8),
                Text('Continue with Phone', style: AppTypography.authModalTitle),
              ],
            ),
            content: SizedBox(
              width: 340,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    otpSent
                        ? 'Enter the 6-digit OTP sent to ${phoneController.text}'
                        : 'Enter your mobile number to receive a secure login OTP.',
                    style: AppTypography.authModalBody,
                  ),
                  const SizedBox(height: 16),
                  if (modalError != null) ...[
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      margin: const EdgeInsets.only(bottom: 12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFEF2F2),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: const Color(0xFFFECACA)),
                      ),
                      child: Text(
                        modalError!,
                        style: AppTypography.authModalError,
                      ),
                    ),
                  ],
                  if (!otpSent)
                    AppTextField.floating(
                      controller: phoneController,
                      label: 'Mobile Number',
                      glossy: true,
                      keyboardType: TextInputType.phone,
                      focusedBorderColor: const Color(0xFF059669),
                      cursorColor: const Color(0xFF059669),
                      prefixIcon: _buildGlossyFieldIcon(
                        Icons.phone_rounded,
                        color: const Color(0xFF059669),
                        gradient: AppGlossyGradients.emerald,
                      ),
                    )
                  else
                    AppTextField.floating(
                      controller: otpController,
                      label: '6-Digit OTP',
                      glossy: true,
                      keyboardType: TextInputType.number,
                      maxLength: 6,
                      focusedBorderColor: const Color(0xFF7C3AED),
                      cursorColor: const Color(0xFF7C3AED),
                      prefixIcon: _buildGlossyFieldIcon(
                        Icons.security_rounded,
                        color: const Color(0xFF7C3AED),
                        gradient: AppGlossyGradients.purple,
                      ),
                    ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: Text('Cancel', style: AppTypography.labelLarge.copyWith(color: AppColors.textMuted)),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF00B96B),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                onPressed: isSubmitting
                    ? null
                    : () async {
                        final rawPhone = phoneController.text.trim();
                        final digits = rawPhone.replaceAll(RegExp(r'\D'), '');
                        if (!otpSent) {
                          if (digits.length < 10) {
                            setModalState(() => modalError = 'Please enter a valid 10-digit mobile number');
                            return;
                          }
                          setModalState(() {
                            isSubmitting = true;
                            modalError = null;
                          });
                          final res = await _authRepository.sendPhoneOtp(rawPhone);
                          if (!ctx.mounted) return;
                          setModalState(() => isSubmitting = false);
                          if (res is Success) {
                            setModalState(() => otpSent = true);
                          } else {
                            setModalState(() => modalError = (res as Failure).message);
                          }
                        } else {
                          final otp = otpController.text.trim();
                          if (otp.length < 6) {
                            setModalState(() => modalError = 'Enter the 6-digit OTP code');
                            return;
                          }
                          setModalState(() {
                            isSubmitting = true;
                            modalError = null;
                          });
                          final verifyRes = await _authRepository.verifyPhoneOtp(phone: rawPhone, token: otp);
                          if (!ctx.mounted) return;
                          setModalState(() => isSubmitting = false);
                          if (verifyRes is Success<UserProfile>) {
                            Navigator.pop(ctx);
                            _handleSuccess(verifyRes.data);
                          } else {
                            setModalState(() => modalError = (verifyRes as Failure).message);
                          }
                        }
                      },
                child: isSubmitting
                    ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                    : Text(otpSent ? 'Verify OTP' : 'Send OTP'),
              ),
            ],
          );
        },
      ),
    );
  }

  // --- Forgot Password Flow ---
  void _openForgotPasswordModal() {
    final resetEmailController = TextEditingController(text: _emailController.text);
    bool isSending = false;

    AppBottomSheet.show(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setSheetState) {
          return Padding(
            padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
            child: AppBottomSheet(
              glossy: true,
              accentColor: const Color(0xFF8B5CF6),
              title: 'Reset Your Password',
              subtitle:
                  'Enter your registered email address. We will send you a password recovery link.',
              leadingIcon: const GlossyIconPod(
                icon: Icons.lock_reset_rounded,
                gradient: AppGlossyGradients.emerald,
                color: Color(0xFF059669),
                size: 40,
                iconSize: 22,
                radius: 12,
              ),
              showCloseButton: true,
              onClose: () => Navigator.pop(ctx),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AppTextField.floating(
                    controller: resetEmailController,
                    label: 'Registered Email Address',
                    glossy: true,
                    keyboardType: TextInputType.emailAddress,
                    focusedBorderColor: const Color(0xFF7C3AED),
                    cursorColor: const Color(0xFF7C3AED),
                    prefixIcon: _buildGlossyFieldIcon(
                      Icons.mail_outline_rounded,
                      color: const Color(0xFF7C3AED),
                      gradient: AppGlossyGradients.purple,
                    ),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    height: AppSpacing.adminControlHeight,
                    child: Container(
                      decoration: AppGlossyDecorations.glossyButton(
                        color: const Color(0xFF059669),
                        gradient: AppGlossyGradients.emerald,
                        radius: 14,
                        blur: 12,
                        dy: 4,
                        borderOpacity: 0.62,
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(13),
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            const GlossySheenOverlay(
                              heightFraction: 0.48,
                              opacity: 0.34,
                            ),
                            ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.transparent,
                                shadowColor: Colors.transparent,
                                foregroundColor: Colors.white,
                                padding: EdgeInsets.zero,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(13),
                                ),
                              ),
                              onPressed: isSending
                                  ? null
                                  : () async {
                                      final email = resetEmailController.text.trim();
                                      if (email.isEmpty ||
                                          !email.contains('@') ||
                                          !email.contains('.')) {
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          const SnackBar(
                                            content: Text(
                                              'Please enter a valid registered email address',
                                            ),
                                            backgroundColor: Color(0xFFDC2626),
                                          ),
                                        );
                                        return;
                                      }
                                      final messenger = ScaffoldMessenger.of(context);
                                      setSheetState(() => isSending = true);
                                      final res = await _authRepository
                                          .sendPasswordResetEmail(email);
                                      if (ctx.mounted) {
                                        Navigator.pop(ctx);
                                        if (res is Success) {
                                          messenger.showSnackBar(
                                            const SnackBar(
                                              content: Text(
                                                'Password recovery instructions sent to your email!',
                                              ),
                                              backgroundColor: Color(0xFF00B96B),
                                            ),
                                          );
                                        } else {
                                          final err = (res as Failure).message;
                                          messenger.showSnackBar(
                                            SnackBar(
                                              content: Text(err),
                                              backgroundColor:
                                                  const Color(0xFFDC2626),
                                            ),
                                          );
                                        }
                                      }
                                    },
                              child: isSending
                                  ? const SizedBox(
                                      width: 20,
                                      height: 20,
                                      child: CircularProgressIndicator(
                                        color: Colors.white,
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : Row(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        const Icon(Icons.send_rounded, size: 17),
                                        const SizedBox(width: 8),
                                        Text(
                                          'Send Reset Link',
                                          style: AppTypography.buttonText.copyWith(
                                            fontWeight: FontWeight.w800,
                                            shadows: const [
                                              Shadow(
                                                color: Color(0x330F172A),
                                                blurRadius: 4,
                                                offset: Offset(0, 1),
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
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  // --- Legal Policy Modal ---
  void _openLegalModal(String title, String content) {
    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.transparent,
        elevation: 0,
        insetPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 24),
        child: Container(
          width: double.infinity,
          constraints: const BoxConstraints(maxWidth: 400),
          decoration: AppGlossyDecorations.porcelainCard(
            radius: 22,
            accent: const Color(0xFF8B5CF6),
            borderWidth: 2.0,
            topAlpha: 16,
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: Stack(
              children: [
                const Positioned.fill(
                  child: GlossySheenOverlay(heightFraction: 0.28, opacity: 0.32),
                ),
                Padding(
                  padding: const EdgeInsets.all(22),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const GlossyIconPod(
                            icon: Icons.policy_rounded,
                            gradient: AppGlossyGradients.emerald,
                            color: Color(0xFF059669),
                            size: 36,
                            iconSize: 19,
                            radius: 11,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              title,
                              style: AppTypography.authModalTitle.copyWith(
                                color: AppGlossyColors.navyHeading,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Flexible(
                        child: SingleChildScrollView(
                          physics: const BouncingScrollPhysics(),
                          child: Text(
                            content,
                            style: AppTypography.authModalBody.copyWith(
                              color: AppGlossyColors.navyBody,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 18),
                      AppButton(
                        label: 'Close',
                        variant: AppButtonVariant.primary,
                        fullWidth: true,
                        glossy: true,
                        height: 44,
                        backgroundColor: const Color(0xFF059669),
                        foregroundColor: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        onPressed: () => Navigator.pop(ctx),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isDesktop = constraints.maxWidth >= 990;
        final isTablet = constraints.maxWidth >= 640 && constraints.maxWidth < 990;
        final statusBarBgColor =
            isDesktop ? const Color(0xFFF7F4FF) : const Color(0xFFFAF8FF);

        return AnnotatedRegion<SystemUiOverlayStyle>(
          value: const SystemUiOverlayStyle(
            statusBarColor: Colors.transparent,
            statusBarIconBrightness: Brightness.dark,
            statusBarBrightness: Brightness.light,
            systemNavigationBarColor: Color(0xFFFAF8FF),
            systemNavigationBarIconBrightness: Brightness.dark,
          ),
          child: Scaffold(
            backgroundColor: statusBarBgColor,
            body: Stack(
              children: [
                // Background: Desktop Wave or Mobile Ambient Diffused Aura & Arcs (Fixed to Viewport)
                if (isDesktop)
                  const Positioned.fill(
                    child: IgnorePointer(
                      child: WaveBackground(
                        glossy: true,
                        primaryColor: Color(0xFF8B5CF6),
                        secondaryColor: Color(0xFF6366F1),
                        accentColor: Color(0xFFE879F9),
                      ),
                    ),
                  )
                else
                  const Positioned.fill(
                    child: IgnorePointer(
                      child: RepaintBoundary(
                        child: CustomPaint(
                          painter: _MobileCornerBlendedWavesPainter(),
                        ),
                      ),
                    ),
                  ),

                // Top-Right Corner SVG Artwork (Brand Liquid Accent)
                Positioned(
                  top: 0,
                  right: 0,
                  child: IgnorePointer(
                    child: SvgPicture.string(
                      _cornerSvgData,
                      width: isDesktop
                          ? 460.0
                          : (isTablet
                              ? 360.0
                              : (constraints.maxWidth * 0.70).clamp(220.0, 290.0)),
                      alignment: Alignment.topRight,
                      fit: BoxFit.contain,
                    ),
                  ),
                ),

                // Bottom-Left Corner SVG Artwork (Rotated 180° for Perfect Corner Fit)
                Positioned(
                  bottom: 0,
                  left: 0,
                  child: IgnorePointer(
                    child: RotatedBox(
                      quarterTurns: 2,
                      child: SvgPicture.string(
                        _cornerSvgData,
                        width: isDesktop
                            ? 460.0
                            : (isTablet
                                ? 360.0
                                : (constraints.maxWidth * 0.70).clamp(220.0, 290.0)),
                        alignment: Alignment.topRight,
                        fit: BoxFit.contain,
                      ),
                    ),
                  ),
                ),

                // Main Content Viewport
                SafeArea(
                  child: ScrollConfiguration(
                    behavior: ScrollConfiguration.of(context).copyWith(scrollbars: false),
                    child: SingleChildScrollView(
                    controller: _scrollController,
                    physics: const ClampingScrollPhysics(),
                    padding: EdgeInsets.symmetric(
                      horizontal: isDesktop
                          ? (constraints.maxWidth > 1400 ? 56 : 36)
                          : 0,
                      vertical: isDesktop ? 16 : 0,
                    ),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minWidth: (constraints.maxWidth -
                                (isDesktop
                                    ? (constraints.maxWidth > 1400 ? 112 : 72)
                                    : 0))
                            .clamp(0.0, double.infinity),
                        minHeight: (constraints.maxHeight - (isDesktop ? 32 : 0)).clamp(0.0, double.infinity),
                      ),
                      child: isDesktop
                          ? SizedBox(
                              height: math.max(
                                (constraints.maxHeight - 32).clamp(0.0, double.infinity),
                                constraints.maxWidth < 1180 ? 820.0 : 630.0,
                              ),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  // Left Hero & Educational Feature Column (Spacious Full Width)
                                  Expanded(
                                    flex: 12,
                                    child: _buildHeroColumn(isDesktop: true),
                                  ),
                                  SizedBox(width: constraints.maxWidth > 1400 ? 56 : 36),

                                  // Right Authentication Card Column (Admin Styled, Brand Green Theme)
                                  ConstrainedBox(
                                    constraints: BoxConstraints(
                                      maxWidth: (constraints.maxWidth * 0.44).clamp(440.0, 520.0),
                                    ),
                                    child: _buildAuthCard(fillHeight: true, isMobile: false),
                                  ),
                                ],
                              ),
                            )
                          : _buildMobileNativeLayout(
                              isTablet: isTablet,
                              maxWidth: constraints.maxWidth,
                              minHeight: constraints.maxHeight,
                            ),
                    ),
                  ),
                ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildDesktopFooterLinks(BuildContext context) {
    final links = [
      (
        icon: Icons.description_outlined,
        label: 'Terms & Conditions',
        screen: const TermsOfUseScreen(),
      ),
      (
        icon: Icons.shield_outlined,
        label: 'Privacy Policy',
        screen: const PrivacyPolicyScreen(),
      ),
      (
        icon: Icons.contact_mail_outlined,
        label: 'Contact Us',
        screen: const ContactUsScreen(),
      ),
      (
        icon: Icons.public_rounded,
        label: 'Social Handles',
        screen: const SocialHandlesScreen(),
      ),
      (
        icon: Icons.info_outline_rounded,
        label: 'About Rankearn',
        screen: const AboutUsScreen(),
      ),
    ];

    return Wrap(
      alignment: WrapAlignment.start,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 6,
      runSpacing: 4,
      children: links.map((item) {
          return TextButton.icon(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => item.screen),
            ),
            style: TextButton.styleFrom(
              foregroundColor: const Color(0xFF334155),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            icon: Icon(item.icon, size: 15, color: const Color(0xFF059669)),
            label: Text(
              item.label,
              style: const TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: Color(0xFF1E293B),
              ),
            ),
          );
        }).toList(),
    );
  }

  Widget _buildBrandLogo() {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const GlossyIconPod(
          icon: Icons.emoji_events_rounded,
          gradient: AppGlossyGradients.amber,
          color: Color(0xFFF59E0B),
          size: 38,
          iconSize: 21,
          radius: 11,
        ),
        const SizedBox(width: 9),
        Flexible(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              RichText(
                text: TextSpan(
                  style: AppTypography.displaySmall.copyWith(
                    fontSize: 21,
                    fontWeight: FontWeight.w900,
                    color: AppColors.textPrimary,
                    letterSpacing: -0.5,
                  ),
                  children: const [
                    TextSpan(text: 'Rank'),
                    TextSpan(
                      text: 'earn',
                      style: TextStyle(color: Color(0xFF00B96B)),
                    ),
                  ],
                ),
              ),
              Text(
                'Learn • Practice • Play • Earn',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.microTag.copyWith(
                  fontSize: 9.5,
                  fontWeight: FontWeight.w800,
                  color: Colors.black,
                  letterSpacing: 0.1,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // =========================================================================
  // MOBILE & TABLET NATIVE AUTH LAYOUT
  // Matches user reference design: Hero illustration on top, rounded white
  // bottom sheet card with fields, and 4-pillar features strip at the bottom.
  // =========================================================================
  Widget _buildMobileNativeLayout({
    required bool isTablet,
    required double maxWidth,
    required double minHeight,
  }) {
    final isLogin = _mode == AuthScreenMode.login;

    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: isTablet ? 500 : double.infinity,
          minHeight: minHeight,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            // 1. Top Hero Section with Brand, Heading & Subtitle
            _buildMobileHeroHeader(isLogin: isLogin, maxWidth: maxWidth),

            // 2. Mobile Form Content (Seamless on fixed ambient background)
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
              child: _buildAuthCard(fillHeight: false, isMobile: true),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMobileHeroHeader({required bool isLogin, required double maxWidth}) {
    final isVeryNarrow = maxWidth < 340;

    return Padding(
      padding: EdgeInsets.fromLTRB(isVeryNarrow ? 14 : 20, 16, isVeryNarrow ? 14 : 20, 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (widget.onBackToHome != null || Navigator.canPop(context)) ...[
                InkWell(
                  onTap: widget.onBackToHome ?? () {
                    if (Navigator.canPop(context)) Navigator.pop(context);
                  },
                  borderRadius: BorderRadius.circular(10),
                  child: Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: const Color(0xFFE2E8F0)),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x06000000),
                          blurRadius: 4,
                          offset: Offset(0, 1),
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.arrow_back_rounded,
                      size: 18,
                      color: Color(0xFF10194F),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
              ],
              Expanded(
                child: _buildBrandLogo(),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Header Text above form
          RichText(
            text: TextSpan(
              style: isVeryNarrow
                  ? AppTypography.authMobileHeroHeadingNarrow
                  : AppTypography.authMobileHeroHeading,
              children: isLogin
                  ? [
                      const TextSpan(text: 'Welcome '),
                      TextSpan(
                        text: 'Back!',
                        style: isVeryNarrow
                            ? AppTypography.authMobileHeroAccentNarrow
                            : AppTypography.authMobileHeroAccent,
                      ),
                    ]
                  : [
                      const TextSpan(text: 'Create Your Account '),
                      TextSpan(
                        text: 'Today!',
                        style: isVeryNarrow
                            ? AppTypography.authMobileHeroAccentNarrow
                            : AppTypography.authMobileHeroAccent,
                      ),
                    ],
            ),
          ),
          const SizedBox(height: 4),
          Text(
            isLogin
                ? 'Login to continue your learning journey and keep earning rewards.'
                : 'Join Rankearn and start your learning journey today!',
            style: AppTypography.authSubtitle.copyWith(
              fontSize: 12.5,
              color: const Color(0xFF64748B),
            ),
          ),
        ],
      ),
    );
  }

  // =========================================================================
  // LEFT COLUMN: STUDENT HERO, FEATURES, MASCOT, AND STATISTICS
  // =========================================================================
  Widget _buildHeroColumn({required bool isDesktop}) {
    final isLogin = _mode == AuthScreenMode.login;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: isDesktop ? MainAxisSize.max : MainAxisSize.min,
      children: [
        // 0. Clean Brand Logo (Desktop)
        if (isDesktop) ...[
          _buildBrandLogo(),
          const SizedBox(height: 16),
        ],

        // 2. Main Large Heading with Raspberry Pink Accent
        Text(
          isLogin ? 'Login to\nContinue Your' : 'Learn\nPractice',
          style: AppTypography.authHeroHeading.copyWith(
            color: AppGlossyColors.navyHeading,
            fontSize: isDesktop ? 36 : 31,
            height: 1.08,
          ),
        ),
        const SizedBox(height: 2),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            isLogin ? 'Learning Journey' : 'Earn Rewards',
            style: AppTypography.authHeroAccent.copyWith(
              color: const Color(0xFFD81B60), // Raspberry Pink
              fontSize: isDesktop ? 36 : 31,
              height: 1.10,
            ),
          ),
        ),
        const SizedBox(height: 8),

        // 3. Subtitle / Supporting text
        if (isLogin) ...[
          Text(
            'Practice Tests • Compete Live • Earn Coins',
            style: AppTypography.titleSmall.copyWith(
              fontSize: 13,
              fontWeight: FontWeight.w800,
              color: AppGlossyColors.navyHeading,
              letterSpacing: -0.2,
            ),
          ),
          const SizedBox(height: 5),
          Wrap(
            spacing: 6,
            runSpacing: 5,
            children: [
              _buildGlossyTagChip(
                label: 'Same account',
                color: const Color(0xFF0677E8),
                bgTint: const Color(0xFFDBEAFE),
              ),
              _buildGlossyTagChip(
                label: 'More learning',
                color: const Color(0xFF059669),
                bgTint: const Color(0xFFDCFCE7),
              ),
              _buildGlossyTagChip(
                label: 'Bigger rewards',
                color: const Color(0xFFD97706),
                bgTint: const Color(0xFFFEF3C7),
              ),
            ],
          ),
        ] else ...[
          Text(
            'Take tests, improve your skills and earn real coins with Rankearn.',
            style: AppTypography.authSubtitle.copyWith(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: AppGlossyColors.navyBody,
            ),
          ),
        ],
        const SizedBox(height: 10),

        // 4. Feature List & Mascot Layout
        LayoutBuilder(
          builder: (context, constraints) {
            final isWideHero = isDesktop || constraints.maxWidth >= 380;

            if (isWideHero) {
              return Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // Feature items bullet list
                  Expanded(
                    flex: 8,
                    child: _buildFeaturesList(),
                  ),
                  const SizedBox(width: 8),

                  // Zoomed high-resolution Mascot Artwork (Prominent & Shifted Upwards)
                  Expanded(
                    flex: 14,
                    child: _buildMascotArtwork(
                      maxHeight: isDesktop ? 295 : 240,
                      scale: isDesktop ? 1.38 : 1.15,
                      offsetY: isDesktop ? -30.0 : -6.0,
                    ),
                  ),
                ],
              );
            }

            // Narrow / Mobile layout: Mascot + Features stacked
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(child: _buildMascotArtwork(maxHeight: 250, scale: 1.15, offsetY: -6.0)),
                const SizedBox(height: 14),
                _buildFeaturesList(),
              ],
            );
          },
        ),
        const SizedBox(height: 14),

        // 5. Desktop Quick Links Bar + Bottom 3-Metric Statistics Card (aligned with AuthCard bottom)
        if (isDesktop) ...[
          const Spacer(),
          _buildDesktopFooterLinks(context),
          const SizedBox(height: 10),
        ],
        const AuthStatsCard(),
      ],
    );
  }

  Widget _buildGlossyTagChip({
    required String label,
    required Color color,
    required Color bgTint,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Colors.white.withValues(alpha: 0.94), bgTint],
        ),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: color.withValues(alpha: 0.28),
          width: 1.0,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 5),
          Text(
            label,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w800,
              color: color,
              letterSpacing: -0.1,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFeaturesList() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: const [
        AuthFeatureItem(
          icon: Icons.description_rounded,
          iconBgColor: Color(0xFF1677FF), // Blue
          title: 'Mock Tests & PYQs',
          description: 'Practice with real exam pattern',
        ),
        SizedBox(height: 8),
        AuthFeatureItem(
          icon: Icons.bar_chart_rounded,
          iconBgColor: Color(0xFF8B5CF6), // Purple
          title: 'Live Tests',
          description: 'Compete with students across India',
        ),
        SizedBox(height: 8),
        AuthFeatureItem(
          icon: Icons.military_tech_rounded,
          iconBgColor: Color(0xFFF59E0B), // Amber / Gold
          title: '1v1 Quiz Battle',
          description: 'Challenge real players',
        ),
        SizedBox(height: 8),
        AuthFeatureItem(
          icon: Icons.card_giftcard_rounded,
          iconBgColor: Color(0xFF00B96B), // Green
          title: 'Earn Coins',
          description: 'Complete tests, tasks and more',
        ),
        SizedBox(height: 8),
        AuthFeatureItem(
          icon: Icons.emoji_events_rounded,
          iconBgColor: Color(0xFFEF4444), // Coral Red
          title: 'Win Exciting Rewards',
          description: 'Redeem coins and get rewards',
        ),
      ],
    );
  }

  Widget _buildMascotArtwork({
    double maxHeight = 350,
    double scale = 1.0,
    double offsetY = 0.0,
  }) {
    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: maxHeight),
        child: Transform.translate(
          offset: Offset(0, offsetY),
          child: Transform.scale(
            scale: scale,
            child: Image.asset(
              'assets/images/user_auth_mascot.png',
              fit: BoxFit.contain,
              alignment: Alignment.center,
              errorBuilder: (context, error, stackTrace) => Container(
                height: 240,
                width: 220,
                decoration: BoxDecoration(
                  color: const Color(0xFFE4FFF0),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFF86EFAC)),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.school_rounded, color: Color(0xFF00B96B), size: 48),
                    const SizedBox(height: 8),
                    Text(
                      'Small Steps\nBig Results!',
                      textAlign: TextAlign.center,
                      style: AppTypography.titleMedium.copyWith(
                        fontWeight: FontWeight.w900,
                        color: const Color(0xFF064E3B),
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // =========================================================================
  // AUTHENTICATION CONTENT (CARD ON DESKTOP, FULL-SCREEN ON MOBILE)
  // =========================================================================
  Widget _buildAuthCard({bool fillHeight = false, bool isMobile = false}) {
    final isLogin = _mode == AuthScreenMode.login;
    final isDesktop = !isMobile && MediaQuery.of(context).size.width >= 990;

    final cardContent = AutofillGroup(
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          physics: isDesktop ? const ClampingScrollPhysics() : const NeverScrollableScrollPhysics(),
          padding: isDesktop
              ? EdgeInsets.symmetric(horizontal: 24, vertical: isLogin ? 18 : 14)
              : EdgeInsets.zero,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
            // 1. Desktop Header (Shown in Desktop Right Card only; on Mobile shown in Hero Banner)
            if (isDesktop) ...[
              // Centered Brand Logo
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  const GlossyIconPod(
                    icon: Icons.emoji_events_rounded,
                    gradient: AppGlossyGradients.amber,
                    color: Color(0xFFF59E0B),
                    size: 34,
                    iconSize: 19,
                    circle: true,
                  ),
                  const SizedBox(width: 8),
                  Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: 'Rank',
                          style: AppTypography.displaySmall.copyWith(
                            fontSize: 22,
                            fontWeight: FontWeight.w900,
                            color: AppGlossyColors.navyHeading,
                            letterSpacing: -0.4,
                          ),
                        ),
                        const TextSpan(
                          text: 'earn',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w900,
                            color: Color(0xFF00B96B),
                            letterSpacing: -0.4,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),

              // Centered Glossy Pill Badge (Shown on Login only; removed from Sign Up per user request)
              if (isLogin) ...[
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 4),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Color(0xFFFFFFFF), Color(0xFFDCFCE7)],
                    ),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: const Color(0xFF16A34A).withValues(alpha: 0.32),
                      width: 1.0,
                    ),
                  ),
                  child: const Text(
                    'Good To See You Again!',
                    style: AppTypography.authPillBadge,
                  ),
                ),
                const SizedBox(height: 10),
              ] else ...[
                const SizedBox(height: 4),
              ],

              // Centered Heading
              Text(
                isLogin ? 'Welcome Back!' : 'Create Your Account',
                style: AppTypography.authCardHeading,
              ),
              const SizedBox(height: 3),

              // Subtitle
              Text(
                isLogin
                    ? 'Login to your Rankearn account and continue\nlearning, practicing & earning.'
                    : 'Join Rankearn and start your learning journey today!',
                textAlign: TextAlign.center,
                style: AppTypography.authSubtitle,
              ),
              const SizedBox(height: 12),
            ],

            // Verification Sent Success Notice Banner
            if (_infoMessage != null) ...[
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                decoration: BoxDecoration(
                  color: const Color(0xFFECFDF5),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: const Color(0xFFA7F3D0)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.mark_email_read_outlined, color: Color(0xFF059669), size: 16),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        _infoMessage!,
                        style: AppTypography.formError.copyWith(color: const Color(0xFF047857)),
                      ),
                    ),
                    InkWell(
                      onTap: () => setState(() => _infoMessage = null),
                      child: const Icon(Icons.close_rounded, size: 15, color: Color(0xFF059669)),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
            ],

            // Error Notice Banner
            if (_errorMessage != null) ...[
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                decoration: BoxDecoration(
                  color: const Color(0xFFFEF2F2),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: const Color(0xFFFECACA)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.error_outline_rounded, color: Color(0xFFDC2626), size: 15),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            _errorMessage!,
                            style: AppTypography.formError.copyWith(color: const Color(0xFFB91C1C)),
                          ),
                        ),
                        InkWell(
                          onTap: () => setState(() {
                            _errorMessage = null;
                            _needsEmailVerification = false;
                          }),
                          child: const Icon(Icons.close_rounded, size: 15, color: Color(0xFFDC2626)),
                        ),
                      ],
                    ),
                    if (_needsEmailVerification) ...[
                      const SizedBox(height: 6),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: TextButton.icon(
                          onPressed: _isResendingVerification ? null : _handleResendVerification,
                          style: TextButton.styleFrom(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            minimumSize: Size.zero,
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            foregroundColor: const Color(0xFF00B96B),
                          ),
                          icon: _isResendingVerification
                              ? const SizedBox(
                                  width: 12,
                                  height: 12,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Color(0xFF00B96B),
                                  ),
                                )
                              : const Icon(Icons.mark_email_unread_outlined, size: 14),
                          label: Text(
                            _isResendingVerification
                                ? 'Sending verification email...'
                                : 'Resend Verification Email',
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              decoration: TextDecoration.underline,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 8),
            ],

            // Sign Up Fields: Full Name, Mobile Number, Email, Password, Exam Goal (Single Column Stack)
            if (!isLogin) ...[
              if (isMobile) const SizedBox(height: 6),
              _buildNameFieldSection(),
              SizedBox(height: isDesktop ? 10 : 18),
              _buildPhoneFieldSection(isLogin: false),
              SizedBox(height: isDesktop ? 10 : 18),
              _buildEmailFieldSection(isLogin: false),
              SizedBox(height: isDesktop ? 10 : 18),
              _buildPasswordFieldSection(isLogin: false),
              SizedBox(height: isDesktop ? 10 : 18),

              // Class / Exam Goal (Sign Up only)
              AppDropdown<String>.simple(
                value: _selectedExamGoal,
                hint: 'Class / Exam Goal (Optional)',
                prefixIcon: _buildGlossyFieldIcon(
                  Icons.school_outlined,
                  withPadding: false,
                  color: const Color(0xFFF59E0B),
                  gradient: AppGlossyGradients.amber,
                ),
                items: _examGoals,
                isDense: true,
                borderRadius: BorderRadius.circular(13),
                contentPadding: const EdgeInsets.fromLTRB(10, 6, 14, 6),
                style: AppTypography.authDropdownValue.copyWith(
                  color: AppGlossyColors.navyHeading,
                  fontWeight: FontWeight.w600,
                ),
                hintStyle: AppTypography.authDropdownHint.copyWith(
                  color: AppGlossyColors.navyBody.withValues(alpha: 0.78),
                  fontWeight: FontWeight.w600,
                ),
                fillColor: const Color(0xFFF5F8FF),
                borderColor: AppGlossyColors.divider,
                focusedBorderColor: const Color(0xFFF59E0B),
                onChanged: (val) => setState(() => _selectedExamGoal = val),
              ),
              SizedBox(height: isDesktop ? 10 : 18),

              // Referral Code (Optional)
              _buildReferralFieldSection(),
              SizedBox(height: isDesktop ? 10 : 14),

              // Sign Up Terms Checkbox (aligned with input icon pods & labels)
              Padding(
                padding: const EdgeInsets.only(left: 11.5),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildGlossyCheckbox(
                      value: _agreeToTerms,
                      onTap: () => setState(() => _agreeToTerms = !_agreeToTerms),
                    ),
                    const SizedBox(width: 13),
                  Expanded(
                    child: Wrap(
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          'I agree to the ',
                          style: AppTypography.authTermsText,
                        ),
                        InkWell(
                          onTap: () => _openLegalModal('Terms of Service', 'Welcome to Rankearn. By accessing our mock tests, quiz battles, and reward system, you agree to our standard terms of use, fair play policies, and academic integrity guidelines.'),
                          child: Text(
                            'Terms of Service',
                            style: AppTypography.authTermsLink,
                          ),
                        ),
                        Text(
                          ' and ',
                          style: AppTypography.authTermsText,
                        ),
                        InkWell(
                          onTap: () => _openLegalModal('Privacy Policy', 'At Rankearn, your personal data and test analytics are encrypted and securely safeguarded. We never sell your personal information.'),
                          child: Text(
                            'Privacy Policy',
                            style: AppTypography.authTermsLink,
                          ),
                        ),
                      ],
                    ),
                  ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
            ],

            // Login Mode: Unified Email or Mobile with Password
            if (isLogin) ...[
              if (isMobile) const SizedBox(height: 6),
              _buildUnifiedLoginField(),
              const SizedBox(height: 20),

              _buildPasswordFieldSection(isLogin: true),
              const SizedBox(height: 14),

              // Login Extra Row: Keep me logged in (left edge) + Forgot Password? (right edge)
              SizedBox(
                width: double.infinity,
                child: Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  runSpacing: 4,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(left: 11.5),
                      child: InkWell(
                        onTap: () => setState(() => _rememberMe = !_rememberMe),
                        borderRadius: BorderRadius.circular(6),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 2),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              _buildGlossyCheckbox(
                                value: _rememberMe,
                                onTap: () =>
                                    setState(() => _rememberMe = !_rememberMe),
                              ),
                              const SizedBox(width: 13),
                              Text(
                                'Keep me logged in',
                                style: AppTypography.authRememberMe.copyWith(
                                  color: AppGlossyColors.navyBody,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(right: 11.5),
                      child: InkWell(
                        onTap: _openForgotPasswordModal,
                        borderRadius: BorderRadius.circular(6),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 2),
                          child: Text(
                            'Forgot Password?',
                            style: AppTypography.authForgotPassword,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
            ],

            // Glossy Primary Action Button (Login / Register)
            SizedBox(
              width: double.infinity,
              height: AppSpacing.adminControlHeight,
              child: Container(
                decoration: AppGlossyDecorations.glossyButton(
                  color: const Color(0xFF7C3AED),
                  gradient: AppGlossyGradients.purple,
                  radius: 14,
                  blur: 12,
                  dy: 4,
                  borderOpacity: 0.62,
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(13),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      const GlossySheenOverlay(
                        heightFraction: 0.48,
                        opacity: 0.34,
                      ),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.transparent,
                          shadowColor: Colors.transparent,
                          foregroundColor: Colors.white,
                          padding: EdgeInsets.zero,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(13),
                          ),
                        ),
                        onPressed: _isLoading ? null : _handleSubmit,
                        child: _isLoading
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 2,
                                ),
                              )
                            : Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  Icon(
                                    isLogin
                                        ? Icons.login_rounded
                                        : Icons.person_add_alt_1_rounded,
                                    size: 19,
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    isLogin ? 'Login' : 'Register',
                                    style: AppTypography.authButton.copyWith(
                                      shadows: const [
                                        Shadow(
                                          color: Color(0x330F172A),
                                          blurRadius: 4,
                                          offset: Offset(0, 1),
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
            ),
            const SizedBox(height: 10),

            // Mode Switcher (Placed above OR divider)
            Center(
              child: Wrap(
                alignment: WrapAlignment.center,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    isLogin ? "Don't have an account? " : "Already have an account? ",
                    style: AppTypography.authModeSwitchPrompt,
                  ),
                  InkWell(
                    onTap: () => _switchMode(isLogin ? AuthScreenMode.signUp : AuthScreenMode.login),
                    borderRadius: BorderRadius.circular(4),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            isLogin ? 'Register' : 'Login',
                            style: AppTypography.authModeSwitchAction,
                          ),
                          if (isMobile) ...[
                            const SizedBox(width: 2),
                            const Icon(
                              Icons.chevron_right_rounded,
                              size: 16,
                              color: Color(0xFF00B96B),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // Divider With Label "OR"
            Row(
              children: [
                const Expanded(child: Divider(color: Color(0xFFE2E8F0), thickness: 1)),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  child: const Text(
                    'OR',
                    style: AppTypography.authDividerText,
                  ),
                ),
                const Expanded(child: Divider(color: Color(0xFFE2E8F0), thickness: 1)),
              ],
            ),
            const SizedBox(height: 12),

            // Social Logins (Google & Phone) - Side by Side
            Row(
              children: [
                Expanded(
                  child: SocialAuthButton.google(
                    label: isMobile ? 'Google' : 'Continue with Google',
                    onPressed: _handleGoogleLogin,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: SocialAuthButton.phone(
                    label: isMobile ? 'Phone' : 'Continue with Phone',
                    onPressed: _handlePhoneLogin,
                  ),
                ),
              ],
            ),

            // Security Notice Box (Shown on Desktop Card only; removed on Mobile Screen)
            if (isDesktop) ...[
              const SizedBox(height: 12),
              const AuthSecurityNotice(
                iconColor: Color(0xFF00B96B),
                title: '100% Safe & Secure Authentication',
                description: 'Rankearn SafeAuth keeps your learning progress, test data and coins completely protected.',
              ),
              const SizedBox(height: 6),
            ],
          ],
        ),
      ),
    ),
  );

    if (!isDesktop) {
      return cardContent;
    }

    return Container(
      height: fillHeight ? double.infinity : null,
      decoration: AppGlossyDecorations.porcelainCard(
        radius: 24,
        accent: const Color(0xFF8B5CF6),
        borderWidth: 2.0,
        topAlpha: 16,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(22),
        child: Stack(
          children: [
            const Positioned.fill(
              child: GlossySheenOverlay(heightFraction: 0.16, opacity: 0.30),
            ),
            cardContent,
          ],
        ),
      ),
    );
}

  Widget _buildGlossyCheckbox({
    required bool value,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 140),
        width: 21,
        height: 21,
        decoration: BoxDecoration(
          gradient: value
              ? AppGlossyGradients.emerald
              : const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0xFFFFFFFF), Color(0xFFF1F5FF)],
                ),
          borderRadius: BorderRadius.circular(6),
          border: Border.all(
            color: value
                ? Colors.white.withValues(alpha: 0.72)
                : AppGlossyColors.divider,
            width: 1.2,
          ),
          boxShadow: value
              ? AppGlossyShadows.glow(
                  const Color(0xFF059669),
                  blur: 6,
                  dy: 2,
                )
              : null,
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(5),
          child: Stack(
            alignment: Alignment.center,
            children: [
              if (value)
                const Positioned.fill(
                  child: GlossySheenOverlay(
                    heightFraction: 0.48,
                    opacity: 0.36,
                  ),
                ),
              if (value)
                const Icon(
                  Icons.check_rounded,
                  size: 14.5,
                  color: Colors.white,
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGlossyFieldIcon(
    IconData icon, {
    bool withPadding = true,
    Color color = const Color(0xFF059669),
    Gradient? gradient,
  }) {
    final pod = Center(
      widthFactor: 1.0,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: GlossyIconPod(
          icon: icon,
          gradient: gradient,
          color: color,
          size: 26,
          iconSize: 14,
          radius: 8,
          showShadow: false,
        ),
      ),
    );
    if (!withPadding) return pod;
    return Padding(
      padding: const EdgeInsets.only(left: 10, right: 8),
      child: pod,
    );
  }

  Widget _buildUnifiedLoginField() {
    final text = _emailController.text.trim();
    final isPhoneInput = text.isNotEmpty && RegExp(r'^[+0-9\s\-]+$').hasMatch(text);

    final accentColor =
        isPhoneInput ? const Color(0xFF059669) : const Color(0xFF7C3AED);

    return AppTextField.floating(
      key: const ValueKey('auth_login_identifier'),
      controller: _emailController,
      label: 'Email Address or Mobile Number',
      glossy: true,
      keyboardType: TextInputType.emailAddress,
      autofillHints: const [AutofillHints.username, AutofillHints.email, AutofillHints.telephoneNumber],
      focusedBorderColor: accentColor,
      cursorColor: accentColor,
      onChanged: (_) => setState(() {}),
      prefixIcon: _buildGlossyFieldIcon(
        isPhoneInput ? Icons.phone_android_rounded : Icons.mail_outline_rounded,
        color: accentColor,
        gradient: isPhoneInput
            ? AppGlossyGradients.emerald
            : AppGlossyGradients.purple,
      ),
      validator: (val) {
        if (val == null || val.trim().isEmpty) {
          return 'Please enter your email or mobile number';
        }
        final clean = val.trim();
        final isPhone = RegExp(r'^[+0-9\s\-]+$').hasMatch(clean);
        if (isPhone) {
          final digits = clean.replaceAll(RegExp(r'\D'), '');
          if (digits.length < 10) {
            return 'Enter a valid 10-digit mobile number';
          }
        } else {
          if (!clean.contains('@') || !clean.contains('.')) {
            return 'Enter a valid email address';
          }
        }
        return null;
      },
    );
  }

  Widget _buildEmailFieldSection({required bool isLogin}) {
    return AppTextField.floating(
      key: const ValueKey('auth_signup_email'),
      controller: _emailController,
      label: 'Email Address',
      glossy: true,
      keyboardType: TextInputType.emailAddress,
      autofillHints: const [AutofillHints.email],
      focusedBorderColor: const Color(0xFF7C3AED),
      cursorColor: const Color(0xFF7C3AED),
      prefixIcon: _buildGlossyFieldIcon(
                      Icons.mail_outline_rounded,
                      color: const Color(0xFF7C3AED),
                      gradient: AppGlossyGradients.purple,
                    ),
      validator: (val) {
        if (val == null || val.trim().isEmpty) return 'Please enter your email address';
        if (!val.contains('@') || !val.contains('.')) return 'Please enter a valid email address';
        return null;
      },
    );
  }

  Widget _buildPasswordFieldSection({required bool isLogin}) {
    return AppTextField.floating(
      key: ValueKey(isLogin ? 'auth_login_password' : 'auth_signup_password'),
      controller: _passwordController,
      label: 'Password',
      glossy: true,
      isPassword: true,
      autofillHints: [isLogin ? AutofillHints.password : AutofillHints.newPassword],
      fillColor: Colors.white,
      focusedBorderColor: const Color(0xFFE11D48),
      cursorColor: const Color(0xFFE11D48),
      prefixIcon: _buildGlossyFieldIcon(
        Icons.lock_outline_rounded,
        color: const Color(0xFFE11D48),
        gradient: AppGlossyGradients.crimson,
      ),
      validator: (val) {
        if (val == null || val.trim().isEmpty) return 'Please enter your password';
        if (val.length < 6) return 'Password must be at least 6 characters';
        return null;
      },
    );
  }

  Widget _buildNameFieldSection() {
    return AppTextField.floating(
      key: const ValueKey('auth_signup_name'),
      controller: _nameController,
      label: 'Full Name',
      glossy: true,
      autofillHints: const [AutofillHints.name],
      focusedBorderColor: const Color(0xFF0677E8),
      cursorColor: const Color(0xFF0677E8),
      prefixIcon: _buildGlossyFieldIcon(
        Icons.person_outline_rounded,
        color: const Color(0xFF0677E8),
        gradient: AppGlossyGradients.blue,
      ),
      validator: (val) {
        if (val == null || val.trim().isEmpty) return 'Please enter your full name';
        return null;
      },
    );
  }

  Widget _buildPhoneFieldSection({required bool isLogin}) {
    final showPrefix = _phoneFocusNode.hasFocus || _phoneController.text.isNotEmpty;
    return AppTextField.floating(
      key: const ValueKey('auth_signup_phone'),
      controller: _phoneController,
      focusNode: _phoneFocusNode,
      label: 'Mobile Number',
      glossy: true,
      keyboardType: TextInputType.phone,
      autofillHints: const [AutofillHints.telephoneNumber],
      focusedBorderColor: const Color(0xFF059669),
      cursorColor: const Color(0xFF059669),
      prefixIcon: _buildGlossyFieldIcon(
        Icons.phone_android_rounded,
        color: const Color(0xFF059669),
        gradient: AppGlossyGradients.emerald,
      ),
      prefixText: showPrefix ? '+91 ' : null,
      validator: (val) {
        if (val == null || val.trim().isEmpty) return 'Please enter your mobile number';
        final digits = val.replaceAll(RegExp(r'\D'), '');
        if (digits.length < 10) return 'Enter a valid 10-digit mobile number';
        return null;
      },
    );
  }

  Widget _buildReferralFieldSection() {
    return AppTextField.floating(
      key: const ValueKey('auth_signup_referral'),
      controller: _referralController,
      label: 'Referral Code (Optional)',
      glossy: true,
      focusedBorderColor: const Color(0xFFEC4899),
      cursorColor: const Color(0xFFEC4899),
      prefixIcon: _buildGlossyFieldIcon(
        Icons.card_giftcard_rounded,
        color: const Color(0xFFEC4899),
      ),
      fillColor: Colors.white,
      textCapitalization: TextCapitalization.characters,
      inputFormatters: [
        LengthLimitingTextInputFormatter(12),
        FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z0-9]')),
      ],
    );
  }
}

/// Inlined brand liquid corner vector artwork (100% immune to asset manifest bundling delays on Web).
const String _cornerSvgData = r'''<svg xmlns="http://www.w3.org/2000/svg" width="1536" height="1024" viewBox="0 0 1536 1024">
  <defs>
    <linearGradient id="lime" x1="0" y1="0" x2="1" y2="1">
      <stop offset="0" stop-color="#F5A3FF"/>
      <stop offset=".38" stop-color="#C084FC"/>
      <stop offset=".75" stop-color="#8B5CF6"/>
      <stop offset="1" stop-color="#6D28D9"/>
    </linearGradient>
    <linearGradient id="emerald" x1="0" y1="0" x2="1" y2="1">
      <stop offset="0" stop-color="#A855F7"/>
      <stop offset=".5" stop-color="#7C3AED"/>
      <stop offset="1" stop-color="#4C1D95"/>
    </linearGradient>
    <linearGradient id="mint" x1="0" y1="0" x2="1" y2="1">
      <stop offset="0" stop-color="#F3E8FF" stop-opacity=".82"/>
      <stop offset=".55" stop-color="#DDD6FE" stop-opacity=".58"/>
      <stop offset="1" stop-color="#EDE9FE" stop-opacity=".18"/>
    </linearGradient>
    <linearGradient id="highlight" x1="0" y1="0" x2="1" y2="0">
      <stop offset="0" stop-color="#FDE6FF"/>
      <stop offset=".55" stop-color="#E879F9"/>
      <stop offset="1" stop-color="#C084FC"/>
    </linearGradient>
    <linearGradient id="glassSheen" x1="0" y1="0" x2="0" y2="1">
      <stop offset="0" stop-color="#FFFFFF" stop-opacity=".62"/>
      <stop offset=".45" stop-color="#FFFFFF" stop-opacity=".18"/>
      <stop offset="1" stop-color="#FFFFFF" stop-opacity="0"/>
    </linearGradient>
    <linearGradient id="specRim" x1="0" y1="0" x2="1" y2="0">
      <stop offset="0" stop-color="#FFFFFF" stop-opacity=".15"/>
      <stop offset=".45" stop-color="#FFFFFF" stop-opacity=".82"/>
      <stop offset="1" stop-color="#FFFFFF" stop-opacity=".28"/>
    </linearGradient>
    <radialGradient id="glow" cx=".78" cy=".3" r=".75">
      <stop offset="0" stop-color="#C084FC" stop-opacity=".34"/>
      <stop offset="1" stop-color="#7C3AED" stop-opacity="0"/>
    </radialGradient>
    <radialGradient id="dot" cx=".3" cy=".25" r=".8">
      <stop offset="0" stop-color="#F0ABFC"/>
      <stop offset="1" stop-color="#7C3AED"/>
    </radialGradient>
  </defs>

  <!-- Soft ambient lavender-violet glow, kept transparent outside the artwork -->
  <path d="M760 0H1536V540C1440 510 1385 463 1320 398C1245 323 1185 282 1090 275C975 267 900 305 820 275C740 245 700 172 760 0Z"
        fill="url(#glow)"/>

  <!-- Back lime ribbon -->
  <path d="M770 0H1536V250C1480 206 1435 190 1385 205C1320 224 1275 275 1190 286C1095 299 1018 255 960 198C900 139 845 65 770 0Z"
        fill="url(#lime)"/>

  <!-- Main upper flowing layer -->
  <path d="M855 0H1536V180C1490 137 1450 125 1402 137C1338 154 1295 202 1220 211C1130 222 1065 185 1008 130C952 76 915 25 855 0Z"
        fill="url(#emerald)" opacity=".95"/>

  <!-- Deep emerald wave flowing down the right edge -->
  <path d="M1060 0H1536V470C1490 438 1458 398 1435 350C1400 278 1370 225 1300 205C1225 184 1160 220 1090 250C1010 284 935 300 865 267C800 236 775 180 735 125C700 76 660 40 610 0Z"
        fill="url(#emerald)"/>

  <!-- Soft mint translucent layer under the main ribbon -->
  <path d="M760 0C850 42 900 108 965 167C1030 226 1090 256 1175 248C1265 239 1330 192 1390 235C1450 278 1445 358 1480 405C1498 430 1518 445 1536 455V0Z"
        fill="url(#mint)"/>

  <!-- Foreground lime/emerald liquid sweep -->
  <path d="M620 0H1536V350C1485 330 1445 300 1405 263C1350 211 1300 178 1235 188C1160 200 1100 255 1020 278C935 302 865 283 805 235C735 179 700 90 620 0Z"
        fill="url(#lime)" opacity=".96"/>

  <!-- Dark green lower ribbon -->
  <path d="M1010 0H1536V470C1490 440 1455 395 1430 345C1390 265 1350 218 1280 210C1205 202 1145 245 1070 275C990 307 910 320 840 285C785 258 750 205 710 150C675 102 640 55 590 0Z"
        fill="url(#emerald)" opacity=".92"/>

  <!-- Fine luminous contour -->
  <path d="M770 0C850 38 905 105 970 165C1035 225 1095 260 1180 250C1260 241 1325 195 1385 235"
        fill="none" stroke="url(#highlight)" stroke-width="4" stroke-linecap="round" opacity=".95"/>

  <!-- Glossy top glass sheen ribbon overlay -->
  <path d="M840 0H1536V195C1480 155 1438 142 1388 158C1322 178 1280 220 1205 228C1118 238 1052 198 996 142C940 86 900 32 840 0Z"
        fill="url(#glassSheen)"/>

  <!-- Crisp white specular rim highlight strokes -->
  <path d="M620 0C700 90 735 179 805 235C865 283 935 302 1020 278C1100 255 1160 200 1235 188C1300 178 1350 211 1405 263"
        fill="none" stroke="url(#specRim)" stroke-width="5.5" stroke-linecap="round"/>
  <path d="M855 0C915 25 952 76 1008 130C1065 185 1130 222 1220 211C1295 202 1338 154 1402 137"
        fill="none" stroke="#FFFFFF" stroke-width="3.2" stroke-linecap="round" opacity=".55"/>

  <!-- Soft translucent lower edge -->
  <path d="M735 0C820 60 860 130 920 190C990 260 1060 282 1145 270C1235 258 1300 225 1365 270C1430 315 1420 390 1475 450C1495 472 1515 485 1536 495"
        fill="none" stroke="#E9D5FF" stroke-width="34" stroke-linecap="round" opacity=".28"/>

  <!-- Glossy 3D dew droplets with white specular glints -->
  <circle cx="940" cy="132" r="13" fill="url(#dot)" opacity=".92"/>
  <circle cx="935" cy="127" r="4.2" fill="#FFFFFF" opacity=".82"/>
  <circle cx="970" cy="170" r="7" fill="url(#dot)" opacity=".88"/>
  <circle cx="967.5" cy="167.5" r="2.3" fill="#FFFFFF" opacity=".8"/>
  <circle cx="1345" cy="335" r="16" fill="url(#dot)" opacity=".88"/>
  <circle cx="1339" cy="329" r="5" fill="#FFFFFF" opacity=".82"/>
  <circle cx="1385" cy="370" r="8" fill="url(#dot)" opacity=".82"/>
  <circle cx="1382" cy="367" r="2.6" fill="#FFFFFF" opacity=".78"/>
</svg>''';

/// Modern blended harmonic wave background painter for mobile auth screen.
/// Uses the exact brand lime, emerald, and mint color palette from corner.svg
/// to create softly diffused waves and glowing crests that connect the corners seamlessly.
class _MobileCornerBlendedWavesPainter extends CustomPainter {
  const _MobileCornerBlendedWavesPainter();

  // Light lavender-purple color tokens matching corner ribbons & HeroPromoBanner
  static const Color _lime = Color(0xFFF0ABFC);
  static const Color _limeBright = Color(0xFFC084FC);
  static const Color _emerald = Color(0xFF8B5CF6);
  static const Color _mintBright = Color(0xFFA78BFA);
  static const Color _mintSoft = Color(0xFFF3E8FF);
  static const Color _mintPastel = Color(0xFFDDD6FE);
  static const Color _highlight = Color(0xFFE879F9);

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // 1. Soft Light Lavender Porcelain Base Canvas
    canvas.drawRect(
      Rect.fromLTWH(0, 0, w, h),
      Paint()..color = const Color(0xFFFAF8FF),
    );

    // 2. Top-Right Soft Ambient Mint Glow (Blends seamlessly with top corner SVG)
    final topGlowRect = Rect.fromCircle(
      center: Offset(w * 0.85, h * 0.12),
      radius: (w * 0.65).clamp(180.0, 320.0),
    );
    final topGlowPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          _mintSoft.withValues(alpha: 0.32),
          _mintBright.withValues(alpha: 0.08),
          Colors.transparent,
        ],
        stops: const [0.0, 0.50, 1.0],
      ).createShader(topGlowRect);
    canvas.drawCircle(topGlowRect.center, topGlowRect.width / 2, topGlowPaint);

    // 3. Bottom-Left Soft Ambient Lime Glow (Blends seamlessly with bottom corner SVG)
    final bottomGlowRect = Rect.fromCircle(
      center: Offset(w * 0.15, h * 0.88),
      radius: (w * 0.65).clamp(180.0, 320.0),
    );
    final bottomGlowPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          _lime.withValues(alpha: 0.22),
          _emerald.withValues(alpha: 0.06),
          Colors.transparent,
        ],
        stops: const [0.0, 0.50, 1.0],
      ).createShader(bottomGlowRect);
    canvas.drawCircle(bottomGlowRect.center, bottomGlowRect.width / 2, bottomGlowPaint);

    // 4. Upper Organic Blended Wave (Soft mint wash flowing diagonally from top-right)
    final upperWave = Path();
    upperWave.moveTo(0, h * 0.38);
    upperWave.cubicTo(w * 0.35, h * 0.28, w * 0.65, h * 0.44, w, h * 0.20);
    upperWave.lineTo(w, 0);
    upperWave.lineTo(0, 0);
    upperWave.close();

    final upperShader = LinearGradient(
      begin: Alignment.topRight,
      end: Alignment.bottomLeft,
      colors: [
        _mintSoft.withValues(alpha: 0.28),
        _mintPastel.withValues(alpha: 0.12),
        Colors.transparent,
      ],
      stops: const [0.0, 0.60, 1.0],
    ).createShader(Rect.fromLTWH(0, 0, w, h * 0.45));

    canvas.drawPath(
      upperWave,
      Paint()
        ..shader = upperShader
        ..style = PaintingStyle.fill
        ..isAntiAlias = true,
    );

    // 5. Mid-Diagonal Harmonic Liquid Wave (Translucent lime-emerald ribbon)
    final midWave = Path();
    midWave.moveTo(0, h * 0.68);
    midWave.cubicTo(w * 0.30, h * 0.58, w * 0.60, h * 0.76, w, h * 0.52);
    midWave.lineTo(w, h * 0.38);
    midWave.cubicTo(w * 0.65, h * 0.58, w * 0.30, h * 0.44, 0, h * 0.54);
    midWave.close();

    final midShader = LinearGradient(
      begin: Alignment.topRight,
      end: Alignment.bottomLeft,
      colors: [
        _lime.withValues(alpha: 0.12),
        _emerald.withValues(alpha: 0.08),
        _mintBright.withValues(alpha: 0.04),
        Colors.transparent,
      ],
      stops: const [0.0, 0.40, 0.70, 1.0],
    ).createShader(Rect.fromLTWH(0, h * 0.35, w, h * 0.45));

    canvas.drawPath(
      midWave,
      Paint()
        ..shader = midShader
        ..style = PaintingStyle.fill
        ..isAntiAlias = true,
    );

    // 6. Lower Organic Blended Wave (Soft mint/lime wash rising from bottom-left)
    final lowerWave = Path();
    lowerWave.moveTo(0, h * 0.72);
    lowerWave.cubicTo(w * 0.32, h * 0.84, w * 0.68, h * 0.68, w, h * 0.86);
    lowerWave.lineTo(w, h);
    lowerWave.lineTo(0, h);
    lowerWave.close();

    final lowerShader = LinearGradient(
      begin: Alignment.bottomLeft,
      end: Alignment.topRight,
      colors: [
        _mintBright.withValues(alpha: 0.10),
        _limeBright.withValues(alpha: 0.06),
        Colors.transparent,
      ],
      stops: const [0.0, 0.55, 1.0],
    ).createShader(Rect.fromLTWH(0, h * 0.65, w, h * 0.35));

    canvas.drawPath(
      lowerWave,
      Paint()
        ..shader = lowerShader
        ..style = PaintingStyle.fill
        ..isAntiAlias = true,
    );

    // 7. Fine Luminous Crest Contour Ribbons + Glossy White Specular Highlights
    final crestPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round
      ..isAntiAlias = true;

    final whiteRimPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.4
      ..strokeCap = StrokeCap.round
      ..isAntiAlias = true;

    // Upper crest line + white glossy rim
    final crest1 = Path();
    crest1.moveTo(0, h * 0.38);
    crest1.cubicTo(w * 0.35, h * 0.28, w * 0.65, h * 0.44, w, h * 0.20);
    whiteRimPaint.shader = LinearGradient(
      begin: Alignment.topRight,
      end: Alignment.bottomLeft,
      colors: [
        Colors.white.withValues(alpha: 0.85),
        Colors.white.withValues(alpha: 0.35),
        Colors.transparent,
      ],
      stops: const [0.0, 0.65, 1.0],
    ).createShader(Rect.fromLTWH(0, h * 0.18, w, h * 0.28));
    canvas.drawPath(crest1, whiteRimPaint);

    crestPaint.shader = LinearGradient(
      begin: Alignment.topRight,
      end: Alignment.bottomLeft,
      colors: [
        _highlight.withValues(alpha: 0.38),
        _mintBright.withValues(alpha: 0.18),
        Colors.transparent,
      ],
      stops: const [0.0, 0.60, 1.0],
    ).createShader(Rect.fromLTWH(0, h * 0.18, w, h * 0.28));
    canvas.drawPath(crest1, crestPaint);

    // Lower crest line + white glossy rim
    final crest2 = Path();
    crest2.moveTo(0, h * 0.72);
    crest2.cubicTo(w * 0.32, h * 0.84, w * 0.68, h * 0.68, w, h * 0.86);
    whiteRimPaint.shader = LinearGradient(
      begin: Alignment.bottomLeft,
      end: Alignment.topRight,
      colors: [
        Colors.white.withValues(alpha: 0.82),
        Colors.white.withValues(alpha: 0.30),
        Colors.transparent,
      ],
      stops: const [0.0, 0.65, 1.0],
    ).createShader(Rect.fromLTWH(0, h * 0.65, w, h * 0.25));
    canvas.drawPath(crest2, whiteRimPaint);

    crestPaint.shader = LinearGradient(
      begin: Alignment.bottomLeft,
      end: Alignment.topRight,
      colors: [
        _highlight.withValues(alpha: 0.34),
        _emerald.withValues(alpha: 0.14),
        Colors.transparent,
      ],
      stops: const [0.0, 0.60, 1.0],
    ).createShader(Rect.fromLTWH(0, h * 0.65, w, h * 0.25));
    canvas.drawPath(crest2, crestPaint);

    // Soft glass specular top wash
    canvas.drawRect(
      Rect.fromLTWH(0, 0, w, h * 0.32),
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.white.withValues(alpha: 0.42),
            Colors.white.withValues(alpha: 0.0),
          ],
        ).createShader(Rect.fromLTWH(0, 0, w, h * 0.32)),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
