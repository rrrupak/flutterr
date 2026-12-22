import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

/// Light-only Bento Grid + Glassmorphism brand theme for The Mobile Chapter.
class BrandColors {
  // Light surfaces & high-contrast readable inks
  static const Color bg = Color(0xFFEEF3FA);
  static const Color bg2 = Color(0xFFE4ECF8);
  static const Color bgLight = Color(0xFFEEF3FA);
  static const Color surfaceLight = Color(0xFFFFFFFF);
  static const Color surfaceDark = Color(0xFFFFFFFF);
  static const Color surfaceElevated = Color(0xFFF6F9FE);
  static const Color borderLight = Color(0xFFD9E2F0);
  static const Color borderDark = Color(0xFFD9E2F0);

  static const Color textPrimary = Color(0xFF0F172A);
  static const Color textMuted = Color(0xFF475569);
  static const Color textDim = Color(0xFF64748B);

  // Brand accents tuned for crisp contrast on light frosted Bento cards
  static const Color blue = Color(0xFF2563EB);
  static const Color sky = Color(0xFF0284C7);
  static const Color indigo = Color(0xFF4F46E5);
  static const Color deepBlue = Color(0xFF1D4ED8);
  static const Color mint = Color(0xFF059669);
  static const Color whatsapp = Color(0xFF16A34A);
  static const Color warning = Color(0xFFD97706);
  static const Color danger = Color(0xFFDC2626);

  static const LinearGradient brandGradient = LinearGradient(
    colors: [Color(0xFF0EA5E9), Color(0xFF2563EB), Color(0xFF4F46E5)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient bannerGradient = LinearGradient(
    colors: [Color(0xFF1D4ED8), Color(0xFF2563EB), Color(0xFF4F46E5)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient instagramGradient = LinearGradient(
    colors: [Color(0xFFF9A33B), Color(0xFFE1306C), Color(0xFF833AB4)],
    begin: Alignment.bottomLeft,
    end: Alignment.topRight,
  );
}

class BrandInfo {
  static const String name = 'The Mobile Chapter';
  static const String tagline = 'Second-hand phones. First-class quality.';
  static const String phoneDisplay = '+91 80079 31662';
  static const String phoneRaw = '+918007931662';
  static const String whatsappUrl = 'https://wa.me/918007931662';
  static const String instagramHandle = '@the_mobile_chapter';
  static const String instagramUrl =
      'https://www.instagram.com/the_mobile_chapter/';
  static const String website = 'themobilechapter.com';
  static const String websiteUrl = 'https://themobilechapter.com/';
}

final NumberFormat _inrFormat = NumberFormat.currency(
  locale: 'en_IN',
  symbol: '₹',
  decimalDigits: 0,
);
final DateFormat _shortDateFormat = DateFormat('d MMM, h:mm a');

/// Indian Rupee formatting (e.g., ₹1,19,999).
String money(num v) => _inrFormat.format(v.round());

String shortDate(DateTime dt) => _shortDateFormat.format(dt);

Future<void> launchExternalLink(
  BuildContext context,
  String url, {
  String? fallbackCopyValue,
  String? label,
}) async {
  final uri = Uri.tryParse(url);
  bool launched = false;
  if (uri != null) {
    try {
      launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      launched = false;
    }
  }
  if (!launched && context.mounted) {
    final copyVal = fallbackCopyValue ?? url;
    await Clipboard.setData(ClipboardData(text: copyVal));
    if (context.mounted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text('${label ?? 'Link'} copied: $copyVal')),
        );
    }
  }
}

Future<void> shareContent(
  BuildContext context, {
  required String text,
  String? subject,
}) async {
  try {
    await SharePlus.instance.share(
      ShareParams(text: text, subject: subject),
    );
  } catch (_) {
    await Clipboard.setData(ClipboardData(text: text));
    if (context.mounted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(content: Text('Copied share details to clipboard!')),
        );
    }
  }
}

ThemeData buildBrandTheme() {
  final colorScheme = ColorScheme.fromSeed(
    seedColor: BrandColors.blue,
    brightness: Brightness.light,
    primary: BrandColors.blue,
    secondary: BrandColors.sky,
    tertiary: BrandColors.mint,
    surface: BrandColors.surfaceLight,
    onSurface: BrandColors.textPrimary,
  );

  return ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    colorScheme: colorScheme,
    scaffoldBackgroundColor: BrandColors.bgLight,
    appBarTheme: const AppBarTheme(
      centerTitle: false,
      backgroundColor: Colors.transparent,
      foregroundColor: BrandColors.textPrimary,
      elevation: 0,
      scrolledUnderElevation: 0,
    ),
    cardTheme: CardThemeData(
      color: Colors.white.withValues(alpha: 0.85),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: BorderSide(
          color: Colors.white.withValues(alpha: 0.92),
        ),
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: Colors.transparent,
      elevation: 0,
      indicatorColor: BrandColors.blue.withValues(alpha: 0.14),
      labelTextStyle: WidgetStateProperty.resolveWith((states) {
        final selected = states.contains(WidgetState.selected);
        return TextStyle(
          fontSize: 11.5,
          fontWeight: selected ? FontWeight.w800 : FontWeight.w500,
          color: selected ? BrandColors.blue : BrandColors.textDim,
        );
      }),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white.withValues(alpha: 0.86),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: const BorderSide(color: BrandColors.borderLight),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: const BorderSide(color: BrandColors.borderLight),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: const BorderSide(color: BrandColors.blue, width: 1.6),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: BrandColors.blue,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        textStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14.5),
      ),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: Colors.white.withValues(alpha: 0.86),
      selectedColor: BrandColors.blue.withValues(alpha: 0.14),
      side: const BorderSide(color: BrandColors.borderLight),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      labelStyle: const TextStyle(
        fontSize: 12.5,
        fontWeight: FontWeight.w600,
        color: BrandColors.textPrimary,
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: BrandColors.textPrimary,
      contentTextStyle: const TextStyle(color: Colors.white),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    ),
  );
}

/// Luminous ambient glow mesh behind screens so frosted white Bento tiles refract color.
class BentoBackdrop extends StatelessWidget {
  final Widget child;
  final Color primaryGlow;
  final Color secondaryGlow;

  const BentoBackdrop({
    super.key,
    required this.child,
    this.primaryGlow = BrandColors.blue,
    this.secondaryGlow = BrandColors.mint,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Color(0xFFF3F7FD),
                Color(0xFFE6EEF9),
                Color(0xFFF5F8FE),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
        Positioned(
          top: -110,
          left: -90,
          child: _GlowOrb(
            size: 360,
            color: primaryGlow.withValues(alpha: 0.16),
          ),
        ),
        Positioned(
          top: 240,
          right: -130,
          child: _GlowOrb(
            size: 330,
            color: const Color(0xFF38BDF8).withValues(alpha: 0.14),
          ),
        ),
        Positioned(
          bottom: -120,
          left: -80,
          child: _GlowOrb(
            size: 320,
            color: secondaryGlow.withValues(alpha: 0.12),
          ),
        ),
        child,
      ],
    );
  }
}

class _GlowOrb extends StatelessWidget {
  final double size;
  final Color color;
  const _GlowOrb({required this.size, required this.color});

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: [color, color.withValues(alpha: 0)],
            radius: 0.55,
          ),
        ),
      ),
    );
  }
}

/// Core Light glassmorphic Bento tile with frosted fill, specular border,
/// soft shadow, and subtle tactile press morphism.
class BentoCard extends StatefulWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final VoidCallback? onTap;
  final BorderRadius? borderRadius;
  final Color? tint;
  final bool enableBlur;
  final Gradient? gradient;

  const BentoCard({
    super.key,
    required this.child,
    this.padding,
    this.margin,
    this.onTap,
    this.borderRadius,
    this.tint,
    this.enableBlur = false,
    this.gradient,
  });

  @override
  State<BentoCard> createState() => _BentoCardState();
}

class _BentoCardState extends State<BentoCard> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final radius = widget.borderRadius ?? BorderRadius.circular(24);
    final baseTint = widget.tint;

    final fillGradient = widget.gradient ??
        LinearGradient(
          colors: [
            baseTint != null
                ? Color.alphaBlend(
                    baseTint.withValues(alpha: 0.10),
                    Colors.white.withValues(alpha: 0.90),
                  )
                : Colors.white.withValues(alpha: 0.90),
            Colors.white.withValues(alpha: 0.76),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        );

    final borderColor = baseTint != null
        ? baseTint.withValues(alpha: 0.24)
        : Colors.white.withValues(alpha: 0.95);

    Widget surface = Container(
      decoration: BoxDecoration(
        gradient: fillGradient,
        borderRadius: radius,
        border: Border.all(color: borderColor, width: 1.1),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: radius,
        clipBehavior: Clip.antiAlias,
        child: widget.onTap == null
            ? Padding(
                padding: widget.padding ?? EdgeInsets.zero,
                child: widget.child,
              )
            : InkWell(
                onTap: widget.onTap,
                onHighlightChanged: (v) {
                  if (mounted && _pressed != v) {
                    setState(() => _pressed = v);
                  }
                },
                splashColor:
                    (baseTint ?? BrandColors.blue).withValues(alpha: 0.12),
                highlightColor:
                    (baseTint ?? BrandColors.blue).withValues(alpha: 0.06),
                child: Padding(
                  padding: widget.padding ?? EdgeInsets.zero,
                  child: widget.child,
                ),
              ),
      ),
    );

    if (widget.enableBlur) {
      surface = ClipRRect(
        borderRadius: radius,
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
          child: surface,
        ),
      );
    }

    return AnimatedScale(
      scale: _pressed ? 0.98 : 1.0,
      duration: const Duration(milliseconds: 120),
      curve: Curves.easeOut,
      child: Container(
        margin: widget.margin,
        decoration: BoxDecoration(
          borderRadius: radius,
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF1E3A8A).withValues(alpha: 0.07),
              blurRadius: 18,
              offset: const Offset(0, 8),
            ),
            BoxShadow(
              color: Colors.white.withValues(alpha: 0.70),
              blurRadius: 1,
              offset: const Offset(0, -1),
            ),
          ],
        ),
        child: surface,
      ),
    );
  }
}

/// Alias so every screen adopts Light glassmorphic Bento styling.
class BrandCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final VoidCallback? onTap;
  final BorderRadius? borderRadius;
  final Color? tint;
  final bool enableBlur;

  const BrandCard({
    super.key,
    required this.child,
    this.padding,
    this.margin,
    this.onTap,
    this.borderRadius,
    this.tint,
    this.enableBlur = false,
  });

  @override
  Widget build(BuildContext context) {
    return BentoCard(
      padding: padding,
      margin: margin,
      onTap: onTap,
      borderRadius: borderRadius,
      tint: tint,
      enableBlur: enableBlur,
      child: child,
    );
  }
}

/// Responsive layout breakpoints so Mobile & Desktop feel genuinely tailored.
bool isDesktopLayout(BuildContext context) =>
    MediaQuery.sizeOf(context).width >= 900;

bool isTabletLayout(BuildContext context) =>
    MediaQuery.sizeOf(context).width >= 640;

class BentoSideNavItem {
  final IconData icon;
  final IconData selectedIcon;
  final String label;
  final int badgeCount;

  const BentoSideNavItem({
    required this.icon,
    required this.selectedIcon,
    required this.label,
    this.badgeCount = 0,
  });
}

/// Frosted light left sidebar used on Desktop (>= 900px).
class BentoSideRail extends StatelessWidget {
  final String title;
  final String subtitle;
  final List<BentoSideNavItem> items;
  final int selectedIndex;
  final ValueChanged<int> onSelect;
  final VoidCallback? onSignOut;
  final Widget? footer;
  final Color accent;

  const BentoSideRail({
    super.key,
    required this.title,
    required this.subtitle,
    required this.items,
    required this.selectedIndex,
    required this.onSelect,
    this.onSignOut,
    this.footer,
    this.accent = BrandColors.blue,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 0, 16),
      child: SizedBox(
        width: 248,
        child: BentoCard(
          enableBlur: true,
          borderRadius: BorderRadius.circular(28),
          padding: const EdgeInsets.fromLTRB(16, 20, 16, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  const BrandLogoMark(size: 42),
                  const SizedBox(width: 11),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        Text(
                          subtitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 11,
                            color: cs.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              const LiveStatusPill(label: 'DESKTOP WORKSPACE'),
              const SizedBox(height: 20),
              ...List.generate(items.length, (i) {
                final item = items[i];
                final sel = i == selectedIndex;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Material(
                    color: Colors.transparent,
                    borderRadius: BorderRadius.circular(16),
                    child: InkWell(
                      onTap: () => onSelect(i),
                      borderRadius: BorderRadius.circular(16),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          color: sel
                              ? accent.withValues(alpha: 0.14)
                              : Colors.transparent,
                          border: Border.all(
                            color: sel
                                ? accent.withValues(alpha: 0.40)
                                : Colors.transparent,
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              sel ? item.selectedIcon : item.icon,
                              size: 20,
                              color: sel ? accent : cs.onSurfaceVariant,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                item.label,
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight:
                                      sel ? FontWeight.w800 : FontWeight.w600,
                                  color: sel ? accent : cs.onSurface,
                                ),
                              ),
                            ),
                            if (item.badgeCount > 0)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 7,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: BrandColors.blue,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  '${item.badgeCount}',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              }),
              const Spacer(),
              if (footer != null) ...[
                footer!,
                const SizedBox(height: 10),
              ],
              if (onSignOut != null)
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: BrandColors.danger,
                      side: BorderSide(
                        color: BrandColors.danger.withValues(alpha: 0.35),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 11),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    onPressed: onSignOut,
                    icon: const Icon(Icons.logout, size: 17),
                    label: const Text('Sign Out'),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Floating frosted-glass bottom navigation bar pill for Mobile (< 900px).
class BentoNavBar extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onDestinationSelected;
  final List<NavigationDestination> destinations;

  const BentoNavBar({
    super.key,
    required this.selectedIndex,
    required this.onDestinationSelected,
    required this.destinations,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 0, 14, 10),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(26),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(26),
                color: Colors.white.withValues(alpha: 0.86),
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.96),
                ),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF1E3A8A).withValues(alpha: 0.12),
                    blurRadius: 24,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: NavigationBar(
                height: 64,
                selectedIndex: selectedIndex,
                onDestinationSelected: onDestinationSelected,
                destinations: destinations,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Custom smartphone + open-book ("chapter") logo mark matching the brand website.
class BrandLogoMark extends StatelessWidget {
  final double size;
  const BrandLogoMark({super.key, this.size = 48});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF1D4ED8), Color(0xFF0F172A)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(size * 0.30),
        border: Border.all(
          color: const Color(0xFF38BDF8).withValues(alpha: 0.55),
          width: 1.4,
        ),
        boxShadow: [
          BoxShadow(
            color: BrandColors.blue.withValues(alpha: 0.28),
            blurRadius: size * 0.35,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: CustomPaint(painter: _LogoPainter()),
    );
  }
}

class _LogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final framePaint = Paint()
      ..color = const Color(0xFF5CC8FF)
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.055;

    final phoneRect = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(w * 0.5, h * 0.44),
        width: w * 0.44,
        height: h * 0.56,
      ),
      Radius.circular(w * 0.08),
    );
    canvas.drawRRect(phoneRect, framePaint);

    final mPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = w * 0.068;

    final mPath = Path()
      ..moveTo(w * 0.37, h * 0.54)
      ..lineTo(w * 0.37, h * 0.34)
      ..lineTo(w * 0.5, h * 0.46)
      ..lineTo(w * 0.63, h * 0.34)
      ..lineTo(w * 0.63, h * 0.54);
    canvas.drawPath(mPath, mPaint);

    final bookPaint = Paint()
      ..color = const Color(0xFF3CF0B5)
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = w * 0.055;

    final leftPage = Path()
      ..moveTo(w * 0.22, h * 0.77)
      ..quadraticBezierTo(w * 0.36, h * 0.71, w * 0.5, h * 0.80);
    final rightPage = Path()
      ..moveTo(w * 0.78, h * 0.77)
      ..quadraticBezierTo(w * 0.64, h * 0.71, w * 0.5, h * 0.80);

    canvas.drawPath(leftPage, bookPaint);
    canvas.drawPath(rightPage, bookPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class LiveStatusPill extends StatelessWidget {
  final String label;
  final Color color;
  const LiveStatusPill({
    super.key,
    required this.label,
    this.color = BrandColors.mint,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.36)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 7,
            height: 7,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: color.withValues(alpha: 0.55),
                  blurRadius: 6,
                ),
              ],
            ),
          ),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: color,
                fontSize: 10.5,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.45,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
