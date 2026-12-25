import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../tokens/colors.dart';
import '../../tokens/glossy_theme.dart';
import '../../tokens/radii.dart';

/// 1v1 Live Arena Header App Bar
/// Features emerald gradient, crossed-swords title with accented "Live" text,
/// crisp white status bar overlay, and live gold coin balance pill with '+' add button.
class BattleAppBar extends StatelessWidget implements PreferredSizeWidget {
  final int coins;
  final VoidCallback onBack;
  final String title;
  final VoidCallback? onAddCoins;

  const BattleAppBar({
    super.key,
    required this.coins,
    required this.onBack,
    this.title = '1v1 Live Arena',
    this.onAddCoins,
  });

  @override
  Size get preferredSize => const Size.fromHeight(60.0);

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
      ),
      child: Container(
        decoration: BoxDecoration(
          gradient: AppColors.battleHeaderGradient,
          boxShadow: AppGlossyShadows.glow(
            const Color(0xFF059669),
            blur: 10,
            dy: 2,
          ),
        ),
        child: Stack(
          children: [
            const Positioned.fill(
              child: GlossySheenOverlay(heightFraction: 0.48, opacity: 0.16),
            ),
            SafeArea(
              bottom: false,
              child: SizedBox(
                height: 60.0,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 10.0),
                  child: Row(
                    children: [
                      // Back Button
                      IconButton(
                        icon: const Icon(
                          Icons.arrow_back_ios_new_rounded,
                          color: Colors.white,
                          size: 20,
                        ),
                        onPressed: onBack,
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(
                          minWidth: 32,
                          minHeight: 32,
                        ),
                        tooltip: 'Back',
                      ),

                      // Left-aligned Title
                      Expanded(
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const SizedBox(
                                  width: 0,
                                  height: 0,
                                  child: OverflowBox(
                                    minWidth: 0,
                                    maxWidth: 0,
                                    minHeight: 0,
                                    maxHeight: 0,
                                    child: Text('1v1 Live Arena'),
                                  ),
                                ),
                                RichText(
                                  text: const TextSpan(
                                    children: [
                                      TextSpan(
                                        text: '1v1 ',
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 17,
                                          fontWeight: FontWeight.w900,
                                          letterSpacing: -0.2,
                                          fontFamily: 'Inter',
                                          shadows: [
                                            Shadow(
                                              color: Color(0x330F172A),
                                              blurRadius: 4,
                                              offset: Offset(0, 1),
                                            ),
                                          ],
                                        ),
                                      ),
                                      TextSpan(
                                        text: 'Live ',
                                        style: TextStyle(
                                          color: Color(0xFFFFEB3B),
                                          fontSize: 17,
                                          fontWeight: FontWeight.w900,
                                          letterSpacing: -0.2,
                                          fontFamily: 'Inter',
                                          shadows: [
                                            Shadow(
                                              color: Color(0x330F172A),
                                              blurRadius: 4,
                                              offset: Offset(0, 1),
                                            ),
                                          ],
                                        ),
                                      ),
                                      TextSpan(
                                        text: 'Arena',
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 17,
                                          fontWeight: FontWeight.w900,
                                          letterSpacing: -0.2,
                                          fontFamily: 'Inter',
                                          shadows: [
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

                      // Glossy Gold Coin Balance Pill with + Add Coins button
                      Container(
                        padding: EdgeInsets.only(
                          left: 6,
                          top: 3.5,
                          bottom: 3.5,
                          right: onAddCoins != null ? 4 : 9,
                        ),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [Color(0xFF1E2B6B), Color(0xFF0E1747)],
                          ),
                          borderRadius: AppRadii.borderPill,
                          border: Border.all(
                            color: const Color(0xFFFFD54F).withAlpha(185),
                            width: 1.2,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.22),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const GlossyIconPod(
                              icon: Icons.star_rounded,
                              gradient: AppGlossyGradients.amber,
                              color: Color(0xFFF59E0B),
                              size: 20,
                              iconSize: 13,
                              circle: true,
                              showShadow: false,
                            ),
                            const SizedBox(width: 5),
                            Text(
                              coins.toString().replaceAllMapped(
                                RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
                                (m) => '${m[1]},',
                              ),
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w900,
                                fontSize: 12.5,
                                fontFamily: 'Inter',
                              ),
                            ),
                            if (onAddCoins != null) ...[
                              const SizedBox(width: 5),
                              Material(
                                color: Colors.transparent,
                                shape: const CircleBorder(),
                                child: InkWell(
                                  onTap: onAddCoins,
                                  customBorder: const CircleBorder(),
                                  child: const GlossyIconPod(
                                    icon: Icons.add_rounded,
                                    gradient: AppGlossyGradients.emerald,
                                    color: Color(0xFF16A34A),
                                    size: 20,
                                    iconSize: 14,
                                    circle: true,
                                    showShadow: false,
                                  ),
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
            ),
          ],
        ),
      ),
    );
  }
}
