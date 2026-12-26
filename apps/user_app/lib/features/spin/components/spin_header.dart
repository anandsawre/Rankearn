import 'package:flutter/material.dart';
import 'spin_wheel_vector_art.dart';

/// Clean white top navbar matching the 1600×700 Rankearn Spin & Win design:
/// - Left: Back chevron `<`, 3D mini gift box + "Spin & Win" (purple + pink italic)
/// - Center (wide screens): Rankearn R-Cap logo + wordmark + "India's 1st Learning with [Earning] Platform"
/// - Right: Gold-bordered coin balance pill with 3D star coin + purple "+" circle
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
    final s = amount.toString();
    if (s.length <= 3) return s;
    final lastThree = s.substring(s.length - 3);
    final rest = s.substring(0, s.length - 3);
    return '$rest,$lastThree';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Color(0x1E4C1D95),
            blurRadius: 12,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: SafeArea(
        bottom: false,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final showBrandCenter = constraints.maxWidth >= 980;
            final showCompactLogo =
                constraints.maxWidth >= 680 && !showBrandCenter;

            return SizedBox(
              height: 60,
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: constraints.maxWidth >= 700 ? 18 : 10,
                ),
                child: Row(
                  children: [
                    // Left: Back Chevron + Mini Gift Box + "Spin & Win"
                    Material(
                      color: Colors.transparent,
                      borderRadius: BorderRadius.circular(12),
                      child: InkWell(
                        onTap: onBack,
                        borderRadius: BorderRadius.circular(12),
                        child: const SizedBox(
                          width: 38,
                          height: 38,
                          child: Icon(
                            Icons.arrow_back_ios_new_rounded,
                            color: Color(0xFF180A4A),
                            size: 20,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 4),
                    const SpinMiniGiftWidget(size: 32),
                    const SizedBox(width: 7),
                    Flexible(
                      flex: showBrandCenter ? 0 : 1,
                      child: const Text.rich(
                        TextSpan(
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w900,
                            letterSpacing: -0.5,
                          ),
                          children: [
                            TextSpan(
                              text: 'Spin & ',
                              style: TextStyle(color: Color(0xFF430A9E)),
                            ),
                            TextSpan(
                              text: 'Win',
                              style: TextStyle(
                                color: Color(0xFFD9086E),
                                fontStyle: FontStyle.italic,
                              ),
                            ),
                          ],
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),

                    // Center Brand Strip (Desktop >= 980px)
                    if (showBrandCenter)
                      Expanded(
                        child: Center(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const SpinRankearnLogoMark(size: 36),
                                const SizedBox(width: 6),
                                const Text.rich(
                                  TextSpan(
                                    style: TextStyle(
                                      fontSize: 24,
                                      fontWeight: FontWeight.w900,
                                      letterSpacing: -0.7,
                                    ),
                                    children: [
                                      TextSpan(
                                        text: 'Rank',
                                        style: TextStyle(
                                          color: Color(0xFF180A54),
                                        ),
                                      ),
                                      TextSpan(
                                        text: 'earn',
                                        style: TextStyle(
                                          color: Color(0xFFE00874),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Container(
                                  width: 1.5,
                                  height: 28,
                                  margin: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                  ),
                                  color: const Color(0xFFD8C8F5),
                                ),
                                const Text(
                                  "India's 1st Learning with ",
                                  style: TextStyle(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w800,
                                    color: Color(0xFF180A4A),
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 3,
                                  ),
                                  decoration: BoxDecoration(
                                    gradient: const LinearGradient(
                                      begin: Alignment.topCenter,
                                      end: Alignment.bottomCenter,
                                      colors: [
                                        Color(0xFFFFF35C),
                                        Color(0xFFFFCF12),
                                        Color(0xFFF59E00),
                                      ],
                                    ),
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(
                                      color: const Color(0xFFF59E0B),
                                      width: 1,
                                    ),
                                  ),
                                  child: const Text(
                                    'Earning',
                                    style: TextStyle(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w900,
                                      color: Color(0xFF140B42),
                                    ),
                                  ),
                                ),
                                const Text(
                                  ' Platform',
                                  style: TextStyle(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w800,
                                    color: Color(0xFF180A4A),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      )
                    else if (showCompactLogo)
                      const Expanded(
                        child: Center(
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              SpinRankearnLogoMark(size: 30),
                              SizedBox(width: 5),
                              Text.rich(
                                TextSpan(
                                  style: TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.w900,
                                    letterSpacing: -0.6,
                                  ),
                                  children: [
                                    TextSpan(
                                      text: 'Rank',
                                      style: TextStyle(
                                        color: Color(0xFF180A54),
                                      ),
                                    ),
                                    TextSpan(
                                      text: 'earn',
                                      style: TextStyle(
                                        color: Color(0xFFE00874),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                    else
                      const SizedBox(width: 8),

                    // Right: Gold-bordered Coin Balance Pill + Purple (+) Button
                    Material(
                      color: Colors.transparent,
                      borderRadius: BorderRadius.circular(22),
                      child: InkWell(
                        onTap: onOpenWallet,
                        borderRadius: BorderRadius.circular(22),
                        child: Container(
                          padding: const EdgeInsets.fromLTRB(5, 4, 4, 4),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF8F5FF),
                            borderRadius: BorderRadius.circular(22),
                            border: Border.all(
                              color: const Color(0xFFF5C214),
                              width: 2.2,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const SpinStarCoinWidget(size: 26),
                              const SizedBox(width: 7),
                              Text(
                                _formatCoins(coinBalance),
                                style: const TextStyle(
                                  color: Color(0xFF140B42),
                                  fontWeight: FontWeight.w900,
                                  fontSize: 15.5,
                                  letterSpacing: -0.3,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Container(
                                width: 28,
                                height: 28,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  gradient: const LinearGradient(
                                    begin: Alignment(-0.7, -1.0),
                                    end: Alignment(0.7, 1.0),
                                    colors: [
                                      Color(0xFFC054FF),
                                      Color(0xFF7C1CF0),
                                      Color(0xFF4C0CB8),
                                    ],
                                  ),
                                  border: Border.all(
                                    color: Colors.white,
                                    width: 1.4,
                                  ),
                                ),
                                child: const Icon(
                                  Icons.add_rounded,
                                  size: 18,
                                  color: Colors.white,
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
      ),
    );
  }
}
