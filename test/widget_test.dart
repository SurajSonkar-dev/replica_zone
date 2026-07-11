import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:replica_zone/screens/home_screen.dart';

void main() {
  testWidgets(
    'bottom navigation switches between Home, Cart, Wishlist and Profile',
    (WidgetTester tester) async {
      await tester.pumpWidget(const MaterialApp(home: HomeScreen()));
      await tester.pumpAndSettle();

      expect(find.text('Search'), findsOneWidget);

      await tester.tap(find.text('My Cart').first);
      await tester.pumpAndSettle();
      expect(find.text('My Cart'), findsWidgets);

      await tester.tap(find.text('Wishlist').first);
      await tester.pumpAndSettle();
      expect(find.text('Whistlist'), findsOneWidget);

      await tester.tap(find.text('Profile').first);
      await tester.pumpAndSettle();
      expect(find.text('Profile'), findsWidgets);

      await tester.tap(find.text('Home').first);
      await tester.pumpAndSettle();
      expect(find.text('Search'), findsOneWidget);
    },
  );
}
