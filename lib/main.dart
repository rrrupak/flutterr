// The Mobile Chapter — Pre-owned & new phones, laptops, accessories & repairs.
// Connected to live Firebase Auth + Cloud Firestore (`the-mobile-chapter-app`)
// for real logins and multi-device real-time sync between Customer and Business Admin.

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'firebase_options.dart';
import 'screens/admin/admin_shell.dart';
import 'screens/customer/customer_shell.dart';
import 'screens/login_screen.dart';
import 'screens/splash_screen.dart';
import 'state/app_store.dart';
import 'theme/brand_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const TheMobileChapterApp());
}

class TheMobileChapterApp extends StatefulWidget {
  final bool enableFirebase;
  const TheMobileChapterApp({super.key, this.enableFirebase = true});

  @override
  State<TheMobileChapterApp> createState() => _TheMobileChapterAppState();
}

class _TheMobileChapterAppState extends State<TheMobileChapterApp> {
  late final AppStore store = AppStore(enableFirebase: widget.enableFirebase);

  @override
  void dispose() {
    store.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return StoreScope(
      store: store,
      child: ListenableBuilder(
        listenable: store,
        builder: (context, _) => MaterialApp(
          title: BrandInfo.name,
          debugShowCheckedModeBanner: false,
          theme: buildBrandTheme(),
          themeMode: ThemeMode.light,
          home: const SplashScreen(),
        ),
      ),
    );
  }
}

/// Switches reactively between Dual Login, Customer Storefront, and Business Admin Portal.
class RoleGate extends StatelessWidget {
  const RoleGate({super.key});

  @override
  Widget build(BuildContext context) {
    final store = StoreScope.of(context);
    if (store.authInitializing) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }
    if (!store.isLoggedIn) {
      return const RoleLoginScreen();
    }
    if (store.isBusiness) {
      return const AdminShell();
    }
    return const CustomerShell();
  }
}
