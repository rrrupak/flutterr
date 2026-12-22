import 'package:flutter/material.dart';
import '../theme/brand_theme.dart';
import '../main.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 1600), () {
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        PageRouteBuilder(
          transitionDuration: const Duration(milliseconds: 500),
          pageBuilder: (_, __, ___) => const RoleGate(),
          transitionsBuilder: (_, anim, __, child) =>
              FadeTransition(opacity: anim, child: child),
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: BrandColors.bgLight,
      body: BentoBackdrop(
        child: Center(
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 0.78, end: 1),
            duration: const Duration(milliseconds: 850),
            curve: Curves.easeOutBack,
            builder: (_, v, child) => Transform.scale(scale: v, child: child),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 360),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Main glassmorphic Light Bento emblem tile
                    BentoCard(
                      enableBlur: true,
                      tint: BrandColors.blue,
                      borderRadius: BorderRadius.circular(32),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 28,
                        vertical: 34,
                      ),
                      child: Column(
                        children: [
                          const BrandLogoMark(size: 86),
                          const SizedBox(height: 20),
                          ShaderMask(
                            shaderCallback: (bounds) =>
                                BrandColors.brandGradient.createShader(bounds),
                            child: const Text(
                              'THE MOBILE CHAPTER',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w900,
                                color: Colors.white,
                                letterSpacing: 1.7,
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            BrandInfo.tagline,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: BrandColors.textMuted,
                              fontSize: 13.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 16),
                          const LiveStatusPill(label: 'QUALITY CHECKED STORE'),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    // Mini Bento feature strip
                    const Row(
                      children: [
                        Expanded(
                          child: BentoCard(
                            enableBlur: true,
                            tint: BrandColors.mint,
                            borderRadius: BorderRadius.all(Radius.circular(18)),
                            padding: EdgeInsets.symmetric(vertical: 12),
                            child: Column(
                              children: [
                                Icon(Icons.verified, size: 18, color: BrandColors.mint),
                                SizedBox(height: 4),
                                Text(
                                  '4-Point Check',
                                  style: TextStyle(
                                    color: BrandColors.textPrimary,
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        SizedBox(width: 10),
                        Expanded(
                          child: BentoCard(
                            enableBlur: true,
                            tint: BrandColors.blue,
                            borderRadius: BorderRadius.all(Radius.circular(18)),
                            padding: EdgeInsets.symmetric(vertical: 12),
                            child: Column(
                              children: [
                                Icon(Icons.storefront, size: 18, color: BrandColors.blue),
                                SizedBox(height: 4),
                                Text(
                                  'Multi-Store',
                                  style: TextStyle(
                                    color: BrandColors.textPrimary,
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        SizedBox(width: 10),
                        Expanded(
                          child: BentoCard(
                            enableBlur: true,
                            tint: BrandColors.indigo,
                            borderRadius: BorderRadius.all(Radius.circular(18)),
                            padding: EdgeInsets.symmetric(vertical: 12),
                            child: Column(
                              children: [
                                Icon(Icons.shield_outlined, size: 18, color: BrandColors.indigo),
                                SizedBox(height: 4),
                                Text(
                                  'Secure Pay',
                                  style: TextStyle(
                                    color: BrandColors.textPrimary,
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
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
