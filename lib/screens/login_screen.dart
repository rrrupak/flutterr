import 'package:flutter/material.dart';
import '../models/models.dart';
import '../state/app_store.dart';
import '../theme/brand_theme.dart';

class RoleLoginScreen extends StatefulWidget {
  const RoleLoginScreen({super.key});

  @override
  State<RoleLoginScreen> createState() => _RoleLoginScreenState();
}

class _RoleLoginScreenState extends State<RoleLoginScreen> {
  UserRole selectedRole = UserRole.customer;
  bool isSignUp = false;
  bool obscure = true;
  bool submitting = false;
  bool fieldsInitialized = false;
  int sellerColorHex = 0xFF2F7BFF;

  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _storeNameCtrl = TextEditingController();
  final _cityCtrl = TextEditingController();
  final _bioCtrl = TextEditingController();
  final _gstCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  String? errorMessage;

  static const List<int> _brandSwatches = [
    0xFF2F7BFF,
    0xFF3CF0B5,
    0xFFF97316,
    0xFF818CF8,
    0xFFEC4899,
    0xFF0EA5E9,
  ];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!fieldsInitialized) {
      final isLive = StoreScope.of(context).isFirebaseConnected;
      if (!isLive) {
        _emailCtrl.text = AppStore.demoCustomerEmail;
        _passCtrl.text = AppStore.demoCustomerPassword;
      }
      fieldsInitialized = true;
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _storeNameCtrl.dispose();
    _cityCtrl.dispose();
    _bioCtrl.dispose();
    _gstCtrl.dispose();
    _emailCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  void _selectRole(UserRole role) {
    final isLive = StoreScope.of(context).isFirebaseConnected;
    setState(() {
      selectedRole = role;
      isSignUp = false;
      errorMessage = null;
      if (!isLive) {
        if (role == UserRole.customer) {
          _emailCtrl.text = AppStore.demoCustomerEmail;
          _passCtrl.text = AppStore.demoCustomerPassword;
        } else {
          _emailCtrl.text = AppStore.demoAdminEmail;
          _passCtrl.text = AppStore.demoAdminPassword;
        }
      } else {
        _emailCtrl.clear();
        _passCtrl.clear();
      }
    });
  }

  Future<void> _submit() async {
    if (submitting) return;
    setState(() {
      submitting = true;
      errorMessage = null;
    });
    final store = StoreScope.of(context);
    final isBusinessTab = selectedRole != UserRole.customer;
    String? err;

    if (isBusinessTab && isSignUp) {
      err = await store.registerBusinessOwner(
        ownerName: _nameCtrl.text,
        storeName: _storeNameCtrl.text,
        city: _cityCtrl.text,
        phone: _phoneCtrl.text,
        bio: _bioCtrl.text,
        gstNumber: _gstCtrl.text,
        email: _emailCtrl.text,
        password: _passCtrl.text,
        accentColorHex: sellerColorHex,
      );
    } else if (isBusinessTab) {
      err = await store.loginBusiness(_emailCtrl.text, _passCtrl.text);
    } else if (isSignUp) {
      err = await store.registerCustomer(
        name: _nameCtrl.text,
        email: _emailCtrl.text,
        phone: _phoneCtrl.text,
        password: _passCtrl.text,
      );
    } else {
      err = await store.loginCustomer(_emailCtrl.text, _passCtrl.text);
    }

    if (!mounted) return;
    setState(() {
      submitting = false;
      errorMessage = err;
    });
  }

  Future<void> _showForgotPasswordDialog() async {
    final resetEmailCtrl = TextEditingController(text: _emailCtrl.text.trim());
    bool sending = false;
    String? dialogError;
    bool sent = false;

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialog) => AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
          ),
          title: Row(
            children: [
              Icon(
                sent ? Icons.mark_email_read_outlined : Icons.lock_reset,
                color: sent ? BrandColors.mint : BrandColors.sky,
              ),
              const SizedBox(width: 10),
              Text(sent ? 'Check Your Email' : 'Reset Password'),
            ],
          ),
          content: sent
              ? Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'We sent a password reset link directly to:\n${resetEmailCtrl.text.trim()}',
                      style: const TextStyle(height: 1.4),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'Open the email link to choose a new password, then sign back in here. Check Spam/Junk if you don’t see it within a minute.',
                      style: TextStyle(
                        fontSize: 12,
                        color: Theme.of(ctx).colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                )
              : Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Enter your registered email and we’ll send a secure password reset link straight to your inbox.',
                      style: TextStyle(
                        fontSize: 13,
                        color: Theme.of(ctx).colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 14),
                    TextField(
                      controller: resetEmailCtrl,
                      keyboardType: TextInputType.emailAddress,
                      decoration: const InputDecoration(
                        labelText: 'Email address',
                        prefixIcon: Icon(Icons.email_outlined),
                      ),
                    ),
                    if (dialogError != null) ...[
                      const SizedBox(height: 10),
                      Text(
                        dialogError!,
                        style: const TextStyle(
                          color: BrandColors.danger,
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ],
                ),
          actions: sent
              ? [
                  FilledButton(
                    onPressed: () => Navigator.pop(ctx),
                    child: const Text('Done'),
                  ),
                ]
              : [
                  TextButton(
                    onPressed: sending ? null : () => Navigator.pop(ctx),
                    child: const Text('Cancel'),
                  ),
                  FilledButton.icon(
                    onPressed: sending
                        ? null
                        : () async {
                            setDialog(() {
                              sending = true;
                              dialogError = null;
                            });
                            final err = await StoreScope.of(context)
                                .sendPasswordReset(resetEmailCtrl.text);
                            if (!ctx.mounted) return;
                            if (err != null) {
                              setDialog(() {
                                sending = false;
                                dialogError = err;
                              });
                            } else {
                              setDialog(() {
                                sending = false;
                                sent = true;
                              });
                            }
                          },
                    icon: sending
                        ? const SizedBox(
                            width: 15,
                            height: 15,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(Icons.send_rounded, size: 17),
                    label: Text(sending ? 'Sending…' : 'Send Reset Link'),
                  ),
                ],
        ),
      ),
    );
    resetEmailCtrl.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final store = StoreScope.of(context);
    final cs = Theme.of(context).colorScheme;
    final isBusinessTab = selectedRole != UserRole.customer;
    final desktop = isDesktopLayout(context);

    final authColumn = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!desktop) ...[
          // Mobile Bento Brand Header Tile
          BentoCard(
            enableBlur: true,
            tint: BrandColors.blue,
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                const BrandLogoMark(size: 50),
                const SizedBox(width: 14),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        BrandInfo.name,
                        style: TextStyle(
                          fontSize: 19.5,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      Text(
                        BrandInfo.tagline,
                        style: TextStyle(
                          fontSize: 12,
                          color: BrandColors.textMuted,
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
        // Bento Dual Role Tiles
        Row(
          children: [
            Expanded(
              child: _RoleTab(
                label: 'Customer',
                subtitle: 'Shop stores',
                icon: Icons.shopping_bag_outlined,
                selected: !isBusinessTab,
                onTap: () => _selectRole(UserRole.customer),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _RoleTab(
                label: 'Business Owner',
                subtitle: 'Open your store',
                icon: Icons.storefront_outlined,
                selected: isBusinessTab,
                accent: BrandColors.mint,
                onTap: () => _selectRole(UserRole.seller),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        BentoCard(
          enableBlur: true,
          padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              isBusinessTab
                                  ? (isSignUp
                                      ? 'Create Business Profile'
                                      : 'Business Owner Portal')
                                  : (isSignUp
                                      ? 'Create Customer Account'
                                      : 'Welcome Back'),
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              isBusinessTab
                                  ? (isSignUp
                                      ? 'Launch your own storefront and showcase products like Amazon.'
                                      : 'Manage your store profile, products, orders & customer inquiries.')
                                  : (isSignUp
                                      ? 'Sign up to buy from verified stores & track orders.'
                                      : 'Sign in to browse stores, compare sellers & checkout securely.'),
                              style: TextStyle(
                                color: cs.onSurfaceVariant,
                                fontSize: 12.5,
                              ),
                            ),
                            const SizedBox(height: 16),
                            if (isSignUp) ...[
                              TextField(
                                controller: _nameCtrl,
                                decoration: InputDecoration(
                                  labelText: isBusinessTab
                                      ? 'Owner full name *'
                                      : 'Full name *',
                                  prefixIcon: const Icon(Icons.person_outline),
                                ),
                              ),
                              const SizedBox(height: 11),
                              if (isBusinessTab) ...[
                                TextField(
                                  controller: _storeNameCtrl,
                                  decoration: const InputDecoration(
                                    labelText: 'Business / Store name *',
                                    hintText: 'e.g. Apex Mobiles Pune',
                                    prefixIcon: Icon(Icons.store_outlined),
                                  ),
                                ),
                                const SizedBox(height: 11),
                                TextField(
                                  controller: _cityCtrl,
                                  decoration: const InputDecoration(
                                    labelText: 'City / Location *',
                                    hintText: 'e.g. Mumbai, Pune, Delhi',
                                    prefixIcon: Icon(Icons.location_on_outlined),
                                  ),
                                ),
                                const SizedBox(height: 11),
                                TextField(
                                  controller: _bioCtrl,
                                  maxLines: 2,
                                  decoration: const InputDecoration(
                                    labelText: 'Store tagline / bio',
                                    hintText: 'What makes your store special?',
                                    prefixIcon: Icon(Icons.notes_outlined),
                                  ),
                                ),
                                const SizedBox(height: 11),
                                TextField(
                                  controller: _gstCtrl,
                                  decoration: const InputDecoration(
                                    labelText: 'GST / Business ID (optional)',
                                    prefixIcon:
                                        Icon(Icons.receipt_long_outlined),
                                  ),
                                ),
                                const SizedBox(height: 11),
                                const Text(
                                  'Storefront Banner Color',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Row(
                                  children: _brandSwatches.map((hex) {
                                    final sel = sellerColorHex == hex;
                                    return GestureDetector(
                                      onTap: () =>
                                          setState(() => sellerColorHex = hex),
                                      child: Container(
                                        margin: const EdgeInsets.only(right: 10),
                                        padding: const EdgeInsets.all(2),
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          border: Border.all(
                                            color: sel
                                                ? Colors.white
                                                : Colors.transparent,
                                            width: 2,
                                          ),
                                        ),
                                        child: CircleAvatar(
                                          radius: 13,
                                          backgroundColor: Color(hex),
                                          child: sel
                                              ? const Icon(
                                                  Icons.check,
                                                  size: 14,
                                                  color: Colors.white,
                                                )
                                              : null,
                                        ),
                                      ),
                                    );
                                  }).toList(),
                                ),
                                const SizedBox(height: 11),
                              ],
                              TextField(
                                controller: _phoneCtrl,
                                keyboardType: TextInputType.phone,
                                decoration: InputDecoration(
                                  labelText: isBusinessTab
                                      ? 'Business phone / WhatsApp *'
                                      : 'Mobile number *',
                                  hintText: '+91 98765 43210',
                                  prefixIcon: const Icon(Icons.phone_outlined),
                                ),
                              ),
                              const SizedBox(height: 11),
                            ],
                            TextField(
                              controller: _emailCtrl,
                              keyboardType: TextInputType.emailAddress,
                              decoration: InputDecoration(
                                labelText:
                                    isBusinessTab ? 'Business email' : 'Email',
                                prefixIcon: const Icon(Icons.email_outlined),
                              ),
                            ),
                            const SizedBox(height: 11),
                            TextField(
                              controller: _passCtrl,
                              obscureText: obscure,
                              onSubmitted: (_) => _submit(),
                              decoration: InputDecoration(
                                labelText: 'Password',
                                prefixIcon: const Icon(Icons.lock_outline),
                                suffixIcon: IconButton(
                                  onPressed: () =>
                                      setState(() => obscure = !obscure),
                                  icon: Icon(
                                    obscure
                                        ? Icons.visibility_outlined
                                        : Icons.visibility_off_outlined,
                                  ),
                                ),
                              ),
                            ),
                            if (!isSignUp)
                              Align(
                                alignment: Alignment.centerRight,
                                child: TextButton(
                                  onPressed: _showForgotPasswordDialog,
                                  style: TextButton.styleFrom(
                                    visualDensity: VisualDensity.compact,
                                    padding: const EdgeInsets.only(top: 6),
                                  ),
                                  child: const Text(
                                    'Forgot password?',
                                    style: TextStyle(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w700,
                                      color: BrandColors.sky,
                                    ),
                                  ),
                                ),
                              ),
                            if (errorMessage != null) ...[
                              const SizedBox(height: 10),
                              Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: BrandColors.danger
                                      .withValues(alpha: 0.14),
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(
                                    color: BrandColors.danger
                                        .withValues(alpha: 0.4),
                                  ),
                                ),
                                child: Text(
                                  errorMessage!,
                                  style: const TextStyle(
                                    color: BrandColors.danger,
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                            const SizedBox(height: 16),
                            DecoratedBox(
                              decoration: BoxDecoration(
                                gradient: isBusinessTab
                                    ? const LinearGradient(
                                        colors: [
                                          Color(0xFF0284C7),
                                          Color(0xFF059669),
                                        ],
                                      )
                                    : BrandColors.brandGradient,
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.transparent,
                                  shadowColor: Colors.transparent,
                                  foregroundColor: Colors.white,
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 14),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                ),
                                onPressed: submitting ? null : _submit,
                                child: submitting
                                    ? const SizedBox(
                                        width: 20,
                                        height: 20,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2.2,
                                          color: Colors.white,
                                        ),
                                      )
                                    : Text(
                                        isBusinessTab
                                            ? (isSignUp
                                                ? 'Create Business Store'
                                                : 'Sign in as Business Owner')
                                            : (isSignUp
                                                ? 'Create Account'
                                                : 'Sign in'),
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w800,
                                          fontSize: 14.5,
                                        ),
                                      ),
                              ),
                            ),
                            const SizedBox(height: 8),
                            TextButton(
                              onPressed: () => setState(() {
                                isSignUp = !isSignUp;
                                errorMessage = null;
                              }),
                              child: Text(
                                isBusinessTab
                                    ? (isSignUp
                                        ? 'Already have a store? Sign in'
                                        : 'New business owner? Create your store profile')
                                    : (isSignUp
                                        ? 'Already have an account? Sign in'
                                        : 'New to The Mobile Chapter? Create account'),
                              ),
                            ),
                            const SizedBox(height: 6),
                            Container(
                              padding: const EdgeInsets.all(11),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF1F5F9),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    store.isFirebaseConnected
                                        ? (isBusinessTab
                                            ? 'Multi-Vendor Seller Portal'
                                            : 'Live Firebase Auth & Firestore')
                                        : (isBusinessTab
                                            ? 'Demo Business Credentials'
                                            : 'Demo Customer Credentials'),
                                    style: const TextStyle(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w700,
                                      color: BrandColors.sky,
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    store.isFirebaseConnected
                                        ? (isBusinessTab
                                            ? 'Any business owner can create a store profile, showcase products & manage their own orders.'
                                            : 'Browse multiple seller stores, view owner info & checkout across devices.')
                                        : (isBusinessTab
                                            ? '${AppStore.demoAdminEmail} / ${AppStore.demoAdminPassword}'
                                            : '${AppStore.demoCustomerEmail} / ${AppStore.demoCustomerPassword}'),
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      color: cs.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      // Mini trust Bento row
                      const Row(
                        children: [
                          Expanded(
                            child: BentoCard(
                              tint: BrandColors.mint,
                              borderRadius: BorderRadius.all(Radius.circular(18)),
                              padding: EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 10,
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.verified, size: 15, color: BrandColors.mint),
                                  SizedBox(width: 5),
                                  Text(
                                    '4-Pt Checked',
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          SizedBox(width: 8),
                          Expanded(
                            child: BentoCard(
                              tint: BrandColors.sky,
                              borderRadius: BorderRadius.all(Radius.circular(18)),
                              padding: EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 10,
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.sync, size: 15, color: BrandColors.sky),
                                  SizedBox(width: 5),
                                  Text(
                                    'Live Sync',
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      if (!desktop)
                        Text(
                          '${BrandInfo.phoneDisplay} · ${BrandInfo.instagramHandle} · ${BrandInfo.website}',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 11.5,
                            color: cs.onSurfaceVariant,
                          ),
                        ),
                    ],
                  );

    return Scaffold(
      body: BentoBackdrop(
        primaryGlow: isBusinessTab ? BrandColors.indigo : BrandColors.blue,
        secondaryGlow: isBusinessTab ? BrandColors.mint : BrandColors.sky,
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(
                horizontal: desktop ? 36 : 18,
                vertical: desktop ? 28 : 18,
              ),
              child: desktop
                  ? ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 1140),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          // Desktop Left Editorial Bento Showcase
                          Expanded(
                            flex: 6,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                BentoCard(
                                  enableBlur: true,
                                  tint: BrandColors.blue,
                                  borderRadius: BorderRadius.circular(32),
                                  padding: const EdgeInsets.all(32),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          const BrandLogoMark(size: 62),
                                          const SizedBox(width: 16),
                                          const Expanded(
                                            child: LiveStatusPill(
                                              label: 'MULTI-VENDOR MARKETPLACE',
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 24),
                                      ShaderMask(
                                        shaderCallback: (b) => BrandColors
                                            .brandGradient
                                            .createShader(b),
                                        child: const Text(
                                          'Second-hand phones.\nFirst-class quality.',
                                          style: TextStyle(
                                            fontSize: 40,
                                            height: 1.12,
                                            fontWeight: FontWeight.w900,
                                            color: Colors.white,
                                            letterSpacing: -0.5,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(height: 14),
                                      Text(
                                        'Shop 4-point inspected pre-owned phones, sealed laptops, earbuds, and repairs across verified business stores — or launch your own storefront in seconds.',
                                        style: TextStyle(
                                          fontSize: 15,
                                          height: 1.5,
                                          color: cs.onSurfaceVariant,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 14),
                                const Row(
                                  children: [
                                    Expanded(
                                      child: _DesktopFeatureTile(
                                        icon: Icons.verified,
                                        color: BrandColors.mint,
                                        title: '4-Point Check',
                                        sub: 'Screen, battery, camera & SIM',
                                      ),
                                    ),
                                    SizedBox(width: 14),
                                    Expanded(
                                      child: _DesktopFeatureTile(
                                        icon: Icons.storefront_rounded,
                                        color: BrandColors.sky,
                                        title: 'Multiple Stores',
                                        sub: 'Dedicated seller storefronts',
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 14),
                                const Row(
                                  children: [
                                    Expanded(
                                      child: _DesktopFeatureTile(
                                        icon: Icons.perm_media_outlined,
                                        color: Color(0xFFF97316),
                                        title: 'Rich Media',
                                        sub: 'Multi-photo product galleries',
                                      ),
                                    ),
                                    SizedBox(width: 14),
                                    Expanded(
                                      child: _DesktopFeatureTile(
                                        icon: Icons.shield_outlined,
                                        color: Color(0xFF818CF8),
                                        title: 'Secure Checkout',
                                        sub: 'UPI, Cards, EMI & COD',
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 14),
                                Text(
                                  '${BrandInfo.phoneDisplay} · ${BrandInfo.instagramHandle} · ${BrandInfo.website}',
                                  style: TextStyle(
                                    fontSize: 12.5,
                                    color: cs.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 28),
                          Expanded(flex: 5, child: authColumn),
                        ],
                      ),
                    )
                  : ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 480),
                      child: authColumn,
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DesktopFeatureTile extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title;
  final String sub;
  const _DesktopFeatureTile({
    required this.icon,
    required this.color,
    required this.title,
    required this.sub,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return BentoCard(
      tint: color,
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 14,
                  ),
                ),
                Text(
                  sub,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 11.5, color: cs.onSurfaceVariant),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _RoleTab extends StatelessWidget {
  final String label;
  final String subtitle;
  final IconData icon;
  final bool selected;
  final Color accent;
  final VoidCallback onTap;

  const _RoleTab({
    required this.label,
    required this.subtitle,
    required this.icon,
    required this.selected,
    required this.onTap,
    this.accent = BrandColors.blue,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return BentoCard(
      enableBlur: true,
      tint: selected ? accent : null,
      borderRadius: BorderRadius.circular(20),
      padding: const EdgeInsets.symmetric(vertical: 13, horizontal: 12),
      onTap: onTap,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(7),
            decoration: BoxDecoration(
              color: (selected ? accent : cs.onSurfaceVariant)
                  .withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(
              icon,
              size: 18,
              color: selected ? accent : cs.onSurfaceVariant,
            ),
          ),
          const SizedBox(width: 8),
          Flexible(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w800,
                    color: selected ? accent : cs.onSurface,
                  ),
                ),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 10.5,
                    color: cs.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
