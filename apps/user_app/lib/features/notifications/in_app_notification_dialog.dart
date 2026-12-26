import 'package:flutter/material.dart';
import 'package:design_system/design_system.dart';

/// Modal dialog for rich in-app pop-up notifications:
/// - Card roundness tokenized to AppRadii.card (matching all app cards)
/// - Tokenized AppButton (Dismiss & Primary CTA) with no arrow icons
/// - Supports Image-Only popups (no title, no description, no badge)
/// - Clean corner (no corner X button; dismissed via Dismiss button or backdrop tap)
class InAppNotificationDialog extends StatelessWidget {
  final Map<String, dynamic> notification;
  final ValueChanged<String>? onAction;

  const InAppNotificationDialog({
    super.key,
    required this.notification,
    this.onAction,
  });

  /// Displays the in-app notification dialog centered on screen.
  /// [barrierDismissible] is true so users can easily tap outside to close.
  static Future<void> show({
    required BuildContext context,
    required Map<String, dynamic> notification,
    ValueChanged<String>? onAction,
    bool barrierDismissible = true,
  }) {
    return showDialog(
      context: context,
      barrierDismissible: barrierDismissible,
      barrierColor: Colors.black.withValues(alpha: 0.65),
      builder: (ctx) => InAppNotificationDialog(
        notification: notification,
        onAction: onAction,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final rawTitle = notification['title']?.toString().trim() ?? '';
    final message = notification['message']?.toString().trim() ?? '';
    final imageUrl = notification['image_url']?.toString().trim();
    final actionUrl = notification['action_url']?.toString().trim();
    final type = notification['type']?.toString().toLowerCase() ?? 'alert';
    final hasImage = imageUrl != null && imageUrl.isNotEmpty;

    final rawActionLabel = notification['action_label']?.toString().trim();
    final actionLabel = (rawActionLabel != null && rawActionLabel.isNotEmpty)
        ? rawActionLabel
        : 'View Details';

    // Detect if this is an image-only notification (no custom title or description)
    final bool isTitleProvided = rawTitle.isNotEmpty &&
        rawTitle != 'Announcement' &&
        rawTitle != 'Image Announcement';
    final bool isMessageProvided = message.isNotEmpty;
    final bool isImageOnly = hasImage && !isTitleProvided && !isMessageProvided;

    IconData badgeIcon = Icons.campaign_rounded;
    Color badgeColor = const Color(0xFF7D22E8);
    Gradient badgeGradient = AppGlossyGradients.purple;
    String typeLabel = 'Announcement';

    if (type == 'alert' || type == 'high') {
      badgeIcon = Icons.warning_amber_rounded;
      badgeColor = const Color(0xFFF57C08);
      badgeGradient = AppGlossyGradients.amber;
      typeLabel = 'Important Alert';
    } else if (type == 'quiz' || type == 'contest') {
      badgeIcon = Icons.emoji_events_rounded;
      badgeColor = const Color(0xFF7D22E8);
      badgeGradient = AppGlossyGradients.purple;
      typeLabel = 'Contest / Quiz';
    } else if (type == 'offer' || type == 'reward') {
      badgeIcon = Icons.card_giftcard_rounded;
      badgeColor = const Color(0xFFF57C08);
      badgeGradient = AppGlossyGradients.amber;
      typeLabel = 'Special Offer';
    }

    return Dialog(
      alignment: Alignment.center,
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      elevation: 0,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 400),
          child: Container(
            decoration: AppGlossyDecorations.porcelainCard(
              radius: 22,
              accent: badgeColor,
              borderWidth: 2.0,
              topAlpha: 20,
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Full Image Banner (preserves complete aspect ratio without cropping)
                    if (hasImage)
                      GestureDetector(
                        onTap: (actionUrl != null && actionUrl.isNotEmpty)
                            ? () {
                                Navigator.of(context).pop();
                                if (onAction != null) {
                                  onAction!(actionUrl);
                                }
                              }
                            : null,
                        child: Container(
                          width: double.infinity,
                          constraints: const BoxConstraints(
                            maxHeight: 340,
                            minHeight: 120,
                          ),
                          color: const Color(0xFF0F172A).withValues(alpha: 0.04),
                          child: Image.network(
                            imageUrl,
                            fit: BoxFit.contain, // Full image preserved completely
                            alignment: Alignment.center,
                            loadingBuilder: (ctx, child, progress) {
                              if (progress == null) return child;
                              return const SizedBox(
                                height: 180,
                                child: Center(
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2.5,
                                    valueColor: AlwaysStoppedAnimation<Color>(
                                      Color(0xFF7D22E8),
                                    ),
                                  ),
                                ),
                              );
                            },
                            errorBuilder: (ctx, err, stack) => Container(
                              height: 140,
                              color: const Color(0xFFF1F5F9),
                              child: const Center(
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.broken_image_rounded,
                                      color: Color(0xFF94A3B8),
                                      size: 36,
                                    ),
                                    SizedBox(height: 6),
                                    Text(
                                      'Image preview unavailable',
                                      style: TextStyle(
                                        color: Color(0xFF94A3B8),
                                        fontSize: 12,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),

                    // Content Body (Title, Message, Badge) - Hidden if Image-Only
                    Padding(
                      padding: EdgeInsets.fromLTRB(
                        18,
                        isImageOnly ? 14 : 16,
                        18,
                        16,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Glossy Badge Tag (Only shown if title/content is provided)
                          if (!isImageOnly && isTitleProvided) ...[
                            Row(
                              children: [
                                Container(
                                  decoration: BoxDecoration(
                                    gradient: badgeGradient,
                                    borderRadius: AppRadii.borderPill,
                                    border: Border.all(
                                      color: Colors.white.withValues(alpha: 0.65),
                                      width: 1.2,
                                    ),
                                    boxShadow: AppGlossyShadows.glow(
                                      badgeColor,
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
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 11,
                                            vertical: 5,
                                          ),
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Icon(
                                                badgeIcon,
                                                color: Colors.white,
                                                size: 14,
                                              ),
                                              const SizedBox(width: 5),
                                              Text(
                                                typeLabel,
                                                style: const TextStyle(
                                                  fontSize: 12,
                                                  fontWeight: FontWeight.w800,
                                                  color: Colors.white,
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
                            ),
                            const SizedBox(height: 12),
                          ],

                          // Title (Only if provided)
                          if (!isImageOnly && isTitleProvided) ...[
                            Text(
                              rawTitle,
                              style: const TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.w900,
                                color: AppGlossyColors.navyHeading,
                                height: 1.3,
                                letterSpacing: -0.25,
                              ),
                            ),
                          ],

                          // Message (Only if provided)
                          if (!isImageOnly && isMessageProvided) ...[
                            const SizedBox(height: 6),
                            Text(
                              message,
                              style: const TextStyle(
                                fontSize: 13,
                                color: AppGlossyColors.navyBody,
                                height: 1.45,
                              ),
                            ),
                          ],

                          if (!isImageOnly &&
                              (isTitleProvided || isMessageProvided))
                            const SizedBox(height: 16),

                          // Glossy Action Buttons (No arrow icons)
                          Row(
                            children: [
                              Expanded(
                                child: Material(
                                  color: Colors.transparent,
                                  child: InkWell(
                                    onTap: () => Navigator.of(context).pop(),
                                    borderRadius: BorderRadius.circular(14),
                                    child: Container(
                                      height: 44,
                                      decoration: BoxDecoration(
                                        gradient:
                                            AppGlossyGradients.porcelainSurface,
                                        borderRadius: BorderRadius.circular(14),
                                        border: Border.all(
                                          color: Colors.white,
                                          width: 1.6,
                                        ),
                                        boxShadow: const [
                                          BoxShadow(
                                            color: Color(0x1C2C3E78),
                                            blurRadius: 10,
                                            offset: Offset(0, 4),
                                          ),
                                        ],
                                      ),
                                      alignment: Alignment.center,
                                      child: const Text(
                                        'Dismiss',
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
                              if (actionUrl != null && actionUrl.isNotEmpty) ...[
                                const SizedBox(width: 10),
                                Expanded(
                                  flex: 2,
                                  child: Material(
                                    color: Colors.transparent,
                                    child: InkWell(
                                      onTap: () {
                                        Navigator.of(context).pop();
                                        if (onAction != null) {
                                          onAction!(actionUrl);
                                        }
                                      },
                                      borderRadius: BorderRadius.circular(14),
                                      child: Container(
                                        height: 44,
                                        decoration: BoxDecoration(
                                          gradient: AppGlossyGradients.primaryCta,
                                          borderRadius:
                                              BorderRadius.circular(14),
                                          border: Border.all(
                                            color: Colors.white.withValues(
                                              alpha: 0.6,
                                            ),
                                            width: 1.4,
                                          ),
                                          boxShadow: AppGlossyShadows.glow(
                                            const Color(0xFF7D22E8),
                                            blur: 12,
                                            dy: 4,
                                          ),
                                        ),
                                        child: ClipRRect(
                                          borderRadius:
                                              BorderRadius.circular(13),
                                          child: Stack(
                                            alignment: Alignment.center,
                                            children: [
                                              const Positioned.fill(
                                                child: GlossySheenOverlay(
                                                  heightFraction: 0.48,
                                                  opacity: 0.30,
                                                ),
                                              ),
                                              Padding(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                      horizontal: 12,
                                                    ),
                                                child: Text(
                                                  actionLabel,
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: const TextStyle(
                                                    fontSize: 13.5,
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
                                ),
                              ],
                            ],
                          ),
                        ],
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
}
