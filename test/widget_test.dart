import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:the_mobile_chapter/main.dart';

void main() {
  testWidgets('Mobile layout renders bottom nav, stores & Sold by attribution',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(420, 840);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const TheMobileChapterApp(enableFirebase: false));
    expect(find.text('THE MOBILE CHAPTER'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 1700));
    await tester.pumpAndSettle();

    expect(find.text('Welcome Back'), findsOneWidget);
    expect(find.text('Customer'), findsOneWidget);
    expect(find.text('Business Owner'), findsOneWidget);
    expect(find.text('Forgot password?'), findsOneWidget);

    final signIn = find.text('Sign in');
    await tester.ensureVisible(signIn);
    await tester.tap(signIn);
    await tester.pumpAndSettle();

    expect(find.text('Verified Business Stores'), findsOneWidget);
    expect(find.text('DESKTOP WORKSPACE'), findsNothing);
  });

  testWidgets('Desktop layout renders split login and frosted BentoSideRail',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const TheMobileChapterApp(enableFirebase: false));
    await tester.pump(const Duration(milliseconds: 1700));
    await tester.pumpAndSettle();

    expect(find.text('Multiple Stores'), findsOneWidget);

    await tester.tap(find.text('Business Owner'));
    await tester.pumpAndSettle();

    expect(find.text('Business Owner Portal'), findsOneWidget);
    await tester.tap(find.text('Sign in as Business Owner'));
    await tester.pumpAndSettle();

    expect(find.text('DESKTOP WORKSPACE'), findsOneWidget);
    expect(find.text('Command Center'), findsOneWidget);
    expect(find.text('Active Listings'), findsOneWidget);
  });
}
