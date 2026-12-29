import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:design_system/design_system.dart';
import 'package:data_layer/data_layer.dart';
import '../about/about_us_screen.dart';
import '../about/contact_us_screen.dart';
import '../about/privacy_policy_screen.dart';
import '../about/social_handles_screen.dart';
import '../about/terms_of_use_screen.dart';
import '../spin/components/spin_wheel_vector_art.dart';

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
      AppToast.show(
        context,
        'Welcome, ${profile.name}! Authentication successful.',
        type: AppToastType.success,
        headerHeight: 0,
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
                                        AppToast.show(
                                          context,
                                          'Please enter a valid registered email address',
                                          type: AppToastType.error,
                                          headerHeight: 0,
                                        );
                                        return;
                                      }
                                      setSheetState(() => isSending = true);
                                      final res = await _authRepository
                                          .sendPasswordResetEmail(email);
                                      if (ctx.mounted) {
                                        Navigator.pop(ctx);
                                        if (res is Success) {
                                          AppToast.show(
                                            ctx,
                                            'Password recovery instructions sent to your email!',
                                            type: AppToastType.success,
                                            headerHeight: 0,
                                          );
                                        } else {
                                          final err = (res as Failure).message;
                                          AppToast.show(
                                            ctx,
                                            err,
                                            type: AppToastType.error,
                                            headerHeight: 0,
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
        const statusBarBgColor = Color(0xFFEFE6FF);

        return AnnotatedRegion<SystemUiOverlayStyle>(
          value: const SystemUiOverlayStyle(
            statusBarColor: Colors.transparent,
            statusBarIconBrightness: Brightness.dark,
            statusBarBrightness: Brightness.light,
            systemNavigationBarColor: Color(0xFFEFE6FF),
            systemNavigationBarIconBrightness: Brightness.dark,
          ),
          child: Scaffold(
            backgroundColor: statusBarBgColor,
            body: Stack(
              children: [
                // Background: Unified Spin Wheel pastel lavender-violet glossy backdrop
                const Positioned.fill(
                  child: IgnorePointer(
                    child: RepaintBoundary(
                      child: CustomPaint(
                        painter: SpinBackdropPainter(),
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
                                constraints.maxWidth < 1180 ? 820.0 : 560.0,
                              ),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  // Left Hero & Educational Feature Column (Spacious Full Width)
                                  Expanded(
                                    flex: 12,
                                    child: _buildHeroColumn(
                                      isDesktop: true,
                                      availableHeight: (constraints.maxHeight - 32)
                                          .clamp(0.0, double.infinity),
                                    ),
                                  ),
                                  SizedBox(width: constraints.maxWidth > 1400 ? 56 : 36),

                                  // Right Authentication Card Column (Admin Styled, Brand Green Theme)
                                  ConstrainedBox(
                                    constraints: BoxConstraints(
                                      maxWidth: (constraints.maxWidth * 0.44).clamp(440.0, 520.0),
                                    ),
                                    child: _buildAuthCard(
                                      fillHeight: true,
                                      isMobile: false,
                                      availableHeight: (constraints.maxHeight - 32)
                                          .clamp(0.0, double.infinity),
                                    ),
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
        icon: Icons.description_rounded,
        label: 'Terms & Conditions',
        screen: const TermsOfUseScreen(),
        gradient: AppGlossyGradients.blue,
        color: const Color(0xFF2563EB),
      ),
      (
        icon: Icons.shield_rounded,
        label: 'Privacy Policy',
        screen: const PrivacyPolicyScreen(),
        gradient: AppGlossyGradients.emerald,
        color: const Color(0xFF10B981),
      ),
      (
        icon: Icons.contact_mail_rounded,
        label: 'Contact Us',
        screen: const ContactUsScreen(),
        gradient: AppGlossyGradients.amber,
        color: const Color(0xFFF59E0B),
      ),
      (
        icon: Icons.public_rounded,
        label: 'Social Handles',
        screen: const SocialHandlesScreen(),
        gradient: AppGlossyGradients.glossyFromColor(const Color(0xFFEC4899)),
        color: const Color(0xFFEC4899),
      ),
      (
        icon: Icons.info_rounded,
        label: 'About Rankearn',
        screen: const AboutUsScreen(),
        gradient: AppGlossyGradients.purple,
        color: const Color(0xFF7C3AED),
      ),
    ];

    return Wrap(
      alignment: WrapAlignment.start,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 8,
      runSpacing: 6,
      children: [
        for (int i = 0; i < links.length; i++) ...[
          InkWell(
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => links[i].screen),
            ),
            borderRadius: BorderRadius.circular(10),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  GlossyIconPod(
                    icon: links[i].icon,
                    gradient: links[i].gradient,
                    color: links[i].color,
                    size: 26,
                    iconSize: 14,
                    radius: 8,
                  ),
                  const SizedBox(width: 7),
                  Text(
                    links[i].label,
                    style: const TextStyle(
                      fontSize: 12.2,
                      fontWeight: FontWeight.w700,
                      color: AppGlossyColors.navyHeading,
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (i < links.length - 1)
            Container(
              width: 1,
              height: 14,
              color: const Color(0xFF7C3AED).withValues(alpha: 0.18),
            ),
        ],
      ],
    );
  }

  Widget _buildGlossyBrandWordmark({required double fontSize}) {
    final style = TextStyle(
      color: Colors.white,
      fontSize: fontSize,
      fontWeight: FontWeight.w900,
      letterSpacing: -0.5,
      fontFamily: 'Inter',
      height: 1.05,
    );
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: [
        ShaderMask(
          blendMode: BlendMode.srcIn,
          shaderCallback: (bounds) => const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF28D158),
              Color(0xFF00A83F),
              Color(0xFF007530),
            ],
            stops: [0.0, 0.48, 1.0],
          ).createShader(bounds),
          child: Text('Rank', maxLines: 1, softWrap: false, style: style),
        ),
        ShaderMask(
          blendMode: BlendMode.srcIn,
          shaderCallback: (bounds) => const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFFFFC21A),
              Color(0xFFFF7A00),
              Color(0xFFE64A00),
            ],
            stops: [0.0, 0.48, 1.0],
          ).createShader(bounds),
          child: Text('earn', maxLines: 1, softWrap: false, style: style),
        ),
      ],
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
              _buildGlossyBrandWordmark(fontSize: 22),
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

          // Glossy Heading with desktop-matched Raspberry Pink gradient accent
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  isLogin ? 'Welcome ' : 'Create Your Account ',
                  style: (isVeryNarrow
                          ? AppTypography.authMobileHeroHeadingNarrow
                          : AppTypography.authMobileHeroHeading)
                      .copyWith(
                    color: AppGlossyColors.navyHeading,
                    letterSpacing: -0.4,
                  ),
                ),
                ShaderMask(
                  blendMode: BlendMode.srcIn,
                  shaderCallback: (bounds) => const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Color(0xFFFF4088),
                      Color(0xFFD81B60),
                    ],
                  ).createShader(bounds),
                  child: Text(
                    isLogin ? 'Back!' : 'Today!',
                    style: (isVeryNarrow
                            ? AppTypography.authMobileHeroAccentNarrow
                            : AppTypography.authMobileHeroAccent)
                        .copyWith(
                      color: Colors.white,
                      letterSpacing: -0.4,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 5),
          Text(
            isLogin
                ? 'Login to continue learning & earn rewards.'
                : 'Join Rankearn and start earning rewards today!',
            style: AppTypography.authSubtitle.copyWith(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AppGlossyColors.navyBody,
            ),
          ),
        ],
      ),
    );
  }

  // =========================================================================
  // LEFT COLUMN: STUDENT HERO, FEATURES, MASCOT, AND STATISTICS
  // =========================================================================
  Widget _buildHeroColumn({
    required bool isDesktop,
    double availableHeight = 760,
  }) {
    final isLogin = _mode == AuthScreenMode.login;
    final compact = isDesktop && availableHeight < 710;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: isDesktop ? MainAxisSize.max : MainAxisSize.min,
      children: [
        // 0. Clean Brand Logo (Desktop)
        if (isDesktop) ...[
          _buildBrandLogo(),
          SizedBox(height: compact ? 10 : 16),
        ],

        // 2. Main Large Glossy Heading with Clean Raspberry Pink Accent
        Text(
          isLogin ? 'Login to\nContinue Your' : 'Learn\nPractice',
          style: AppTypography.authHeroHeading.copyWith(
            color: const Color(0xFF0D1B3E),
            fontSize: isDesktop ? (compact ? 30 : 36) : 31,
            fontWeight: FontWeight.w900,
            letterSpacing: 0.4,
            height: compact ? 1.1 : 1.14,
          ),
        ),
        SizedBox(height: compact ? 1 : 2),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: ShaderMask(
            blendMode: BlendMode.srcIn,
            shaderCallback: (bounds) => const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Color(0xFFFF4088),
                Color(0xFFD81B60),
              ],
            ).createShader(bounds),
            child: Text(
              isLogin ? 'Learning Journey' : 'Earn Rewards',
              style: AppTypography.authHeroAccent.copyWith(
                color: Colors.white,
                fontSize: isDesktop ? (compact ? 30 : 36) : 31,
                fontWeight: FontWeight.w900,
                letterSpacing: 0.4,
                height: compact ? 1.1 : 1.14,
              ),
            ),
          ),
        ),
        SizedBox(height: compact ? 5 : 8),

        // 3. Subtitle / Supporting text
        if (isLogin) ...[
          Text(
            'Practice Tests • Compete Live • Earn Coins',
            style: AppTypography.titleSmall.copyWith(
              fontSize: compact ? 12 : 13,
              fontWeight: FontWeight.w800,
              color: AppGlossyColors.navyHeading,
              letterSpacing: -0.2,
            ),
          ),
          SizedBox(height: compact ? 4 : 5),
          Wrap(
            spacing: 6,
            runSpacing: 4,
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
              fontSize: compact ? 12 : 12.5,
              fontWeight: FontWeight.w600,
              color: AppGlossyColors.navyBody,
            ),
          ),
        ],
        SizedBox(height: compact ? 8 : 10),

        // 4. Feature List & Mascot Layout (flexible on desktop so it fits viewport without scroll)
        if (isDesktop)
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final heroMaxH = constraints.maxHeight.clamp(160.0, 320.0);
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    // Feature items bullet list (scales down cleanly only on very short screens)
                    Expanded(
                      flex: 8,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: SizedBox(
                          width: (constraints.maxWidth * 0.36).clamp(240.0, 340.0),
                          child: _buildFeaturesList(compact: compact),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),

                    // Zoomed high-resolution Mascot Artwork
                    Expanded(
                      flex: 14,
                      child: _buildMascotArtwork(
                        maxHeight: heroMaxH,
                        scale: compact ? 1.32 : 1.50,
                        offsetY: compact ? -32.0 : -76.0,
                      ),
                    ),
                  ],
                );
              },
            ),
          )
        else
          LayoutBuilder(
            builder: (context, constraints) {
              final isWideHero = constraints.maxWidth >= 380;

              if (isWideHero) {
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      flex: 8,
                      child: _buildFeaturesList(),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      flex: 14,
                      child: _buildMascotArtwork(
                        maxHeight: 262,
                        scale: 1.24,
                        offsetY: -36.0,
                      ),
                    ),
                  ],
                );
              }

              // Narrow / Mobile layout: Mascot + Features stacked
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: _buildMascotArtwork(
                      maxHeight: 278,
                      scale: 1.25,
                      offsetY: -32.0,
                    ),
                  ),
                  const SizedBox(height: 14),
                  _buildFeaturesList(),
                ],
              );
            },
          ),
        SizedBox(height: compact ? 8 : 14),

        // 5. Desktop Quick Links Bar + Bottom 3-Metric Statistics Card (aligned with AuthCard bottom)
        if (isDesktop) ...[
          _buildDesktopFooterLinks(context),
          SizedBox(height: compact ? 6 : 10),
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

  Widget _buildFeaturesList({bool compact = false}) {
    final gap = compact ? 5.0 : 8.0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const AuthFeatureItem(
          icon: Icons.description_rounded,
          iconBgColor: Color(0xFF1677FF), // Blue
          title: 'Mock Tests & PYQs',
          description: 'Practice with real exam pattern',
        ),
        SizedBox(height: gap),
        const AuthFeatureItem(
          icon: Icons.bar_chart_rounded,
          iconBgColor: Color(0xFF8B5CF6), // Purple
          title: 'Live Tests',
          description: 'Compete with students across India',
        ),
        SizedBox(height: gap),
        const AuthFeatureItem(
          icon: Icons.military_tech_rounded,
          iconBgColor: Color(0xFFF59E0B), // Amber / Gold
          title: '1v1 Quiz Battle',
          description: 'Challenge real players',
        ),
        SizedBox(height: gap),
        const AuthFeatureItem(
          icon: Icons.card_giftcard_rounded,
          iconBgColor: Color(0xFF00B96B), // Green
          title: 'Earn Coins',
          description: 'Complete tests, tasks and more',
        ),
        SizedBox(height: gap),
        const AuthFeatureItem(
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
            child: Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.center,
              children: [
                // True silhouette-hugging blurred purple drop shadow
                Positioned.fill(
                  child: IgnorePointer(
                    child: Transform.translate(
                      offset: const Offset(0, 12),
                      child: ImageFiltered(
                        imageFilter: ui.ImageFilter.blur(
                          sigmaX: 16,
                          sigmaY: 16,
                        ),
                        child: ColorFiltered(
                          colorFilter: const ColorFilter.mode(
                            Color(0x6E7C3AED),
                            BlendMode.srcIn,
                          ),
                          child: Image.asset(
                            'assets/images/user_auth_mascot.png',
                            fit: BoxFit.contain,
                            alignment: Alignment.center,
                            errorBuilder: (_, _, _) => const SizedBox.shrink(),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                // Crisp foreground mascot PNG
                Image.asset(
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
              ],
            ),
          ),
        ),
      ),
    );
  }

  // =========================================================================
  // AUTHENTICATION CONTENT (CARD ON DESKTOP, FULL-SCREEN ON MOBILE)
  // =========================================================================
  Widget _buildAuthCard({
    bool fillHeight = false,
    bool isMobile = false,
    double availableHeight = 760,
  }) {
    final isLogin = _mode == AuthScreenMode.login;
    final isDesktop = !isMobile && MediaQuery.of(context).size.width >= 990;
    final compactDesktop = isDesktop && availableHeight < 710;

    final cardContent = AutofillGroup(
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          physics: isDesktop ? const ClampingScrollPhysics() : const NeverScrollableScrollPhysics(),
          padding: isDesktop
              ? EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: compactDesktop ? (isLogin ? 12 : 10) : (isLogin ? 18 : 14),
                )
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
                  _buildGlossyBrandWordmark(fontSize: 24),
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
      prefixText: (isPhoneInput && !text.startsWith('+')) ? '+91 ' : null,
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
