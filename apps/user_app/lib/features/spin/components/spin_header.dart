import 'package:flutter/material.dart';
import 'package:design_system/design_system.dart';

/// Top App Bar styled with the glossy emerald porcelain theme.
/// - Left: Frosted glass back arrow button + glossy icon pod + "Spin & Win"
/// - Right: Frosted glass coin balance chip with 3D coin emblem + glossy (+) button
class SpinHeader extends StatelessWidget {
  final int coinBalance;
  final VoidCallback onBack;
  final VoidCallback? onOpenWallet;

  const SpinHeader({
    super.key,
    required this.coinBalance,
    required this.onBack,
    this.onOpenWallet,
  });

  String _formatCoins(int amount) {
    if (amount >= 1000) {
      final s = amount.toString();
      final lastThree = s.substring(s.length - 3);
      final otherNumbers = s.substring(0, s.length - 3);
      return otherNumbers.isNotEmpty ? '$otherNumbers,$lastThree' : lastThree;
    }
    return amount.toString();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF06CE78), Color(0xFF00A864), Color(0xFF007E4A)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
        border: Border(
          bottom: BorderSide(
            color: Colors.white.withValues(alpha: 0.35),
            width: 1.0,
          ),
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x30007E4A),
            blurRadius: 14,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Stack(
        children: [
          const Positioned.fill(
            child: GlossySheenOverlay(heightFraction: 0.48, opacity: 0.22),
          ),
          SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
              child: Row(
                children: [
                  // Left side: Glass Back Button + Glossy Icon Pod + "Spin & Win"
                  Expanded(
                    child: Row(
                      children: [
                        Material(
                          color: Colors.transparent,
                          shape: const CircleBorder(),
                          child: InkWell(
                            onTap: onBack,
                            customBorder: const CircleBorder(),
                            child: Container(
                              width: 34,
                              height: 34,
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.18),
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: Colors.white.withValues(alpha: 0.42),
                                  width: 1.1,
                                ),
                              ),
                              alignment: Alignment.center,
                              child: const Icon(
                                Icons.arrow_back_ios_new_rounded,
                                color: Colors.white,
                                size: 17,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        const GlossyIconPod(
                          icon: Icons.casino_rounded,
                          gradient: AppGlossyGradients.amber,
                          color: Color(0xFFF59E0B),
                          size: 32,
                          iconSize: 18,
                          radius: 10,
                          showShadow: false,
                        ),
                        const SizedBox(width: 9),
                        const Flexible(
                          child: Text.rich(
                            TextSpan(
                              style: TextStyle(
                                fontSize: 18.5,
                                fontWeight: FontWeight.w900,
                                letterSpacing: -0.3,
                              ),
                              children: [
                                TextSpan(
                                  text: 'Spin & ',
                                  style: TextStyle(
                                    color: Colors.white,
                                    shadows: [
                                      Shadow(
                                        color: Color(0x33004D2C),
                                        offset: Offset(0, 1),
                                        blurRadius: 2,
                                      ),
                                    ],
                                  ),
                                ),
                                TextSpan(
                                  text: 'Win',
                                  style: TextStyle(
                                    color: Color(0xFFFFE566),
                                    shadows: [
                                      Shadow(
                                        color: Color(0x445C2E00),
                                        offset: Offset(0, 1),
                                        blurRadius: 2,
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),

                  // Right side: Glossy Glass Coin Balance Chip + Add (+) Pod
                  Material(
                    color: Colors.transparent,
                    borderRadius: BorderRadius.circular(22),
                    child: InkWell(
                      onTap: onOpenWallet,
                      borderRadius: BorderRadius.circular(22),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(22),
                        child: Stack(
                          children: [
                            Container(
                              padding: const EdgeInsets.fromLTRB(5, 4, 4, 4),
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [
                                    const Color(0xFF005C36).withValues(alpha: 0.72),
                                    const Color(0xFF00472A).withValues(alpha: 0.80),
                                  ],
                                ),
                                borderRadius: BorderRadius.circular(22),
                                border: Border.all(
                                  color: Colors.white.withValues(alpha: 0.45),
                                  width: 1.1,
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  // 3D Gold Coin Emblem
                                  Container(
                                    width: 22,
                                    height: 22,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      gradient: const LinearGradient(
                                        begin: Alignment.topLeft,
                                        end: Alignment.bottomRight,
                                        colors: [
                                          Color(0xFFFFF39C),
                                          Color(0xFFFFC718),
                                          Color(0xFFE68A00),
                                        ],
                                      ),
                                      border: Border.all(
                                        color: Colors.white.withValues(alpha: 0.85),
                                        width: 1.0,
                                      ),
                                      boxShadow: const [
                                        BoxShadow(
                                          color: Color(0x40F59E0B),
                                          blurRadius: 6,
                                          offset: Offset(0, 1),
                                        ),
                                      ],
                                    ),
                                    child: const Center(
                                      child: Icon(
                                        Icons.star_rounded,
                                        size: 13.5,
                                        color: Color(0xFF6E3304),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 6),

                                  // Balance Text
                                  Text(
                                    _formatCoins(coinBalance),
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w900,
                                      fontSize: 13.5,
                                    ),
                                  ),
                                  const SizedBox(width: 7),

                                  // Glossy Green Plus (+) Circle
                                  const GlossyIconPod(
                                    icon: Icons.add_rounded,
                                    gradient: AppGlossyGradients.emerald,
                                    color: Color(0xFF19960B),
                                    size: 22,
                                    iconSize: 15,
                                    circle: true,
                                    showShadow: false,
                                  ),
                                ],
                              ),
                            ),
                            const Positioned.fill(
                              child: GlossySheenOverlay(
                                heightFraction: 0.45,
                                opacity: 0.22,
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
          ),
        ],
      ),
    );
  }
}
