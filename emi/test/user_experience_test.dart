import 'package:fincalc_india/screens/emi_screen.dart';
import 'package:fincalc_india/screens/gst_screen.dart';
import 'package:fincalc_india/screens/home_screen.dart';
import 'package:fincalc_india/screens/cash_counter_screen.dart';
import 'package:fincalc_india/services/local_store.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:fincalc_india/widgets/ad_banner.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('new users see a clear first step on Home', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: HomeScreen(themeMode: ThemeMode.light),
      ),
    );
    await tester.pumpAndSettle();
    await tester.drag(find.byType(ListView).first, const Offset(0, -900));
    await tester.pumpAndSettle();

    expect(find.text('Set up your money snapshot'), findsOneWidget);
    expect(find.text('Explore calculators'), findsOneWidget);
  });

  testWidgets('users can favorite a calculator for quicker access',
      (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: HomeScreen(themeMode: ThemeMode.light),
      ),
    );
    await tester.pumpAndSettle();
    await tester.ensureVisible(
      find.byTooltip('Add EMI Calculator to favorites'),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Add EMI Calculator to favorites'));
    await tester.pumpAndSettle();

    expect(await LocalStore.favorites(), contains('EMI Calculator'));
    expect(
      find.byTooltip('Remove EMI Calculator from favorites'),
      findsOneWidget,
    );
  });

  testWidgets('Cash Counter is available from the Home calculator cards',
      (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: HomeScreen(themeMode: ThemeMode.light),
      ),
    );
    await tester.pumpAndSettle();
    final cashCounterCard = find.text('Cash Counter').first;
    await tester.ensureVisible(cashCounterCard);
    await tester.pumpAndSettle();

    await tester.tap(cashCounterCard);
    await tester.pumpAndSettle();

    expect(find.byType(CashCounterScreen), findsOneWidget);
  });

  testWidgets('users can save their current EMI plan', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: EmiScreen()));
    await tester.pumpAndSettle();
    await tester.drag(find.byType(ListView).first, const Offset(0, -900));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Save plan'));
    await tester.pumpAndSettle();

    expect(find.text('Saved'), findsOneWidget);
    final plans = await LocalStore.savedPlans();
    expect(plans, hasLength(1));
    expect(plans.single.type, 'emi');
    expect(plans.single.inputs['principal'], 2500000.0);
  });

  testWidgets('GST screen shows a clear summary and banner placement',
      (tester) async {
    await tester.pumpWidget(const MaterialApp(home: GstScreen()));
    await tester.pumpAndSettle();

    expect(find.text('GST, made simple'), findsOneWidget);
    await tester.tap(find.text('Remove GST'));
    await tester.pumpAndSettle();
    await tester.drag(find.byType(ListView), const Offset(0, -1200));
    await tester.pumpAndSettle();

    expect(find.text('Invoice summary'), findsOneWidget);
    expect(find.text('Amount including GST'), findsOneWidget);
    expect(find.byType(FinanceBannerAd), findsOneWidget);
  });
}
