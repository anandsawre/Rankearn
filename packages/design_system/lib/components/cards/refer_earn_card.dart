import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../tokens/glossy_theme.dart';

/// Refer & Earn Banner Card styled in glossy emerald-porcelain for Rewards tab.
class ReferEarnCard extends StatelessWidget {
  final String referralCode;
  final VoidCallback? onInviteNow;
  final String? mascotAssetPath;

  const ReferEarnCard({
    super.key,
    this.referralCode = 'RANK123',
    this.onInviteNow,
    this.mascotAssetPath = 'assets/images/refer_earn_mascot.jpg',
  });

  void _copyReferralCode(BuildContext context) {
    Clipboard.setData(ClipboardData(text: referralCode));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(
              Icons.check_circle_rounded,
              color: Colors.white,
              size: 18,
            ),
            const SizedBox(width: 8),
            Text('Referral code "$referralCode" copied to clipboard!'),
          ],
        ),
        backgroundColor: const Color(0xFF00B96B),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFECFDF5), Color(0xFFD1FAE5), Color(0xFFE6FFFA)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: Colors.white, width: 2.0),
        boxShadow: AppGlossyShadows.accentedCard(const Color(0xFF10B981)),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Stack(
          children: [
            const Positioned.fill(
              child: GlossySheenOverlay(
                heightFraction: 0.42,
                opacity: 0.34,
              ),
            ),
            LayoutBuilder(
              builder: (context, constraints) {
                final isCompact = constraints.maxWidth < 620;
                final isVeryNarrow = constraints.maxWidth < 460;

                if (isCompact) {
                  return Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            _buildMascot(),
                            const SizedBox(width: 12),
                            Expanded(child: _buildTextContent()),
                          ],
                        ),
                        const SizedBox(height: 14),
                        if (isVeryNarrow) ...[
                          _buildReferralCodeBox(context, isFullWidth: true),
                          const SizedBox(height: 10),
                          _buildInviteButton(isFullWidth: true),
                        ] else ...[
                          Row(
                            children: [
                              Expanded(
                                child: _buildReferralCodeBox(
                                  context,
                                  isFullWidth: true,
                                ),
                              ),
                              const SizedBox(width: 10),
                              _buildInviteButton(),
                            ],
                          ),
                        ],
                      ],
                    ),
                  );
                }

                return Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 14,
                  ),
                  child: Row(
                    children: [
                      _buildMascot(),
                      const SizedBox(width: 16),
                      Expanded(child: _buildTextContent()),
                      const SizedBox(width: 14),
                      _buildReferralCodeBox(context),
                      const SizedBox(width: 12),
                      _buildInviteButton(),
                    ],
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMascot() {
    return const GlossyIconPod(
      icon: Icons.campaign_rounded,
      gradient: AppGlossyGradients.emerald,
      color: Color(0xFF10B981),
      size: 56,
      iconSize: 30,
      radius: 16,
      showShadow: true,
    );
  }

  Widget _buildTextContent() {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          'Refer & Earn',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w900,
            color: Color(0xFF064E3B),
            letterSpacing: -0.4,
          ),
        ),
        SizedBox(height: 2),
        Text(
          'Invite your friends and earn 100 coins for each successful signup!',
          style: TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w600,
            color: Color(0xFF047857),
            height: 1.25,
          ),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }

  Widget _buildReferralCodeBox(
    BuildContext context, {
    bool isFullWidth = false,
  }) {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 7, 8, 7),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFFFFFFF), Color(0xFFF0FDF4)],
        ),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFF86EFAC), width: 1.4),
        boxShadow: const [
          BoxShadow(
            color: Color(0x14059669),
            blurRadius: 8,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: isFullWidth ? MainAxisSize.max : MainAxisSize.min,
        mainAxisAlignment: isFullWidth
            ? MainAxisAlignment.spaceBetween
            : MainAxisAlignment.start,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Your Referral Code',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 9.5,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF047857),
                ),
              ),
              const SizedBox(height: 1),
              Text(
                referralCode,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w900,
                  color: AppGlossyColors.navyHeading,
                  letterSpacing: 0.6,
                ),
              ),
            ],
          ),
          if (!isFullWidth) const SizedBox(width: 10),
          Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: () => _copyReferralCode(context),
              borderRadius: BorderRadius.circular(10),
              child: const GlossyIconPod(
                icon: Icons.copy_rounded,
                gradient: AppGlossyGradients.emerald,
                color: Color(0xFF10B981),
                size: 30,
                iconSize: 15,
                radius: 9,
                showShadow: false,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInviteButton({bool isFullWidth = false}) {
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onInviteNow,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          decoration: BoxDecoration(
            gradient: AppGlossyGradients.emerald,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.78),
              width: 1.3,
            ),
            boxShadow: AppGlossyShadows.glow(
              const Color(0xFF19960B),
              blur: 12,
              dy: 4,
            ),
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
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 12,
                  ),
                  child: Row(
                    mainAxisSize:
                        isFullWidth ? MainAxisSize.max : MainAxisSize.min,
                    mainAxisAlignment: isFullWidth
                        ? MainAxisAlignment.center
                        : MainAxisAlignment.start,
                    children: const [
                      Text(
                        'Invite Now',
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                      SizedBox(width: 5),
                      Icon(
                        Icons.arrow_forward_rounded,
                        size: 16,
                        color: Colors.white,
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
}
