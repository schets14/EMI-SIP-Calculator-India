import 'package:flutter/material.dart';
import '../models/calculation_record.dart';
import '../models/emi_result.dart';
import '../models/user_planning_models.dart';
import '../services/local_store.dart';
import '../services/app_strings.dart';
import '../services/ad_service.dart';
import '../services/finance_calculator.dart';
import '../utils/formatters.dart';
import 'amortization_screen.dart';
import '../widgets/ad_banner.dart';
import '../widgets/finance_charts.dart';
import '../widgets/finance_input_slider.dart';
import 'package:share_plus/share_plus.dart';

class EmiScreen extends StatefulWidget {
  const EmiScreen({super.key});

  @override
  State<EmiScreen> createState() => _EmiScreenState();
}

class _EmiScreenState extends State<EmiScreen> {
  final amount = TextEditingController();
  final rate = TextEditingController();
  final years = TextEditingController();
  String? _savedSignature;
  bool _savingPlan = false;

  @override
  void initState() {
    super.initState();
    amount.text = '2500000';
    rate.text = '8.5';
    years.text = '20';
    _restoreSavedPlan();
  }

  String _signature(double principal, double annualRate, int tenureYears) =>
      '$principal|$annualRate|$tenureYears';

  Future<void> _restoreSavedPlan() async {
    final principal = double.parse(amount.text);
    final annualRate = double.parse(rate.text);
    final tenureYears = int.parse(years.text);
    final signature = _signature(principal, annualRate, tenureYears);
    final plans = await LocalStore.savedPlans();
    final existing = plans.any((plan) =>
        plan.type == 'emi' &&
        plan.inputs['principal'] == principal &&
        plan.inputs['rate'] == annualRate &&
        plan.inputs['years'] == tenureYears);
    if (mounted && existing) {
      setState(() => _savedSignature = signature);
    }
  }

  Future<void> _savePlan(
    EmiResult result,
    double principal,
    double annualRate,
    int tenureYears,
  ) async {
    if (_savingPlan) return;
    setState(() => _savingPlan = true);
    final signature = _signature(principal, annualRate, tenureYears);
    try {
      final existing = await LocalStore.savedPlans();
      if (existing.any((plan) =>
          plan.type == 'emi' &&
          plan.inputs['principal'] == principal &&
          plan.inputs['rate'] == annualRate &&
          plan.inputs['years'] == tenureYears)) {
        if (mounted) {
          setState(() => _savedSignature = signature);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('This EMI plan is already saved.')),
          );
        }
        return;
      }

      await LocalStore.savePlan(
        SavedPlan(
          id: DateTime.now().microsecondsSinceEpoch.toString(),
          title: 'Loan EMI',
          type: 'emi',
          summary:
              'EMI ${money(result.emi)} • ${money(principal)} • ${annualRate.toStringAsFixed(1)}% • $tenureYears years',
          createdAt: DateTime.now(),
          inputs: {
            'principal': principal,
            'rate': annualRate,
            'years': tenureYears,
            'emi': result.emi,
            'totalInterest': result.totalInterest,
            'totalPayment': result.totalPayment,
          },
        ),
      );
      if (mounted) {
        setState(() => _savedSignature = signature);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('EMI plan saved to My Plans.')),
        );
      }
    } on Exception catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not save this plan: $error')),
        );
      }
    } finally {
      if (mounted) setState(() => _savingPlan = false);
    }
  }

  Future<void> _shareResult(
    EmiResult result,
    double principal,
    double annualRate,
    int tenureYears,
  ) async {
    final summary = [
      'Loan EMI estimate',
      'Loan amount: ${money(principal)}',
      'Interest rate: ${annualRate.toStringAsFixed(1)}% p.a.',
      'Tenure: $tenureYears years',
      'Monthly EMI: ${money(result.emi)}',
      'Total interest: ${money(result.totalInterest)}',
      'Total repayment: ${money(result.totalPayment)}',
      '',
      'For planning only. Actual lender costs and schedules may differ.',
    ].join('\n');
    try {
      await SharePlus.instance.share(
        ShareParams(title: 'Loan EMI estimate', text: summary),
      );
    } on Exception catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not share this estimate: $error')),
        );
      }
    }
  }

  void _recordHistory() {
    final principal =
        double.tryParse(amount.text.replaceAll(',', '').trim()) ?? 0;
    final annualRate = double.tryParse(rate.text.trim()) ?? 0;
    final tenureYears = int.tryParse(years.text.trim()) ?? 0;
    if (principal <= 0 || annualRate < 0 || tenureYears <= 0) return;
    final result = FinanceCalculator.emi(
        principal: principal,
        annualRate: annualRate,
        tenureMonths: tenureYears * 12);
    LocalStore.addHistory(CalculationRecord(
      type: 'emi',
      title: 'Loan EMI',
      summary:
          'EMI ${money(result.emi)} • ${money(principal)} • ${annualRate.toStringAsFixed(1)}% • $tenureYears years',
      createdAt: DateTime.now(),
      inputs: {
        'principal': principal,
        'rate': annualRate,
        'years': tenureYears
      },
    ));
  }

  @override
  void dispose() {
    amount.dispose();
    rate.dispose();
    years.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final principal = double.tryParse(amount.text) ?? 0;
    final annualRate = double.tryParse(rate.text) ?? 0;
    final tenureYears = int.tryParse(years.text) ?? 0;
    final tenureMonths = tenureYears * 12;

    final result = FinanceCalculator.emi(
      principal: principal,
      annualRate: annualRate,
      tenureMonths: tenureMonths,
    );

    final interestRatio = result.totalPayment == 0
        ? 0.0
        : result.totalInterest / result.totalPayment;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop)
          AdService.popWithInterstitial(context,
              eligible: principal > 0 &&
                  tenureMonths > 0 &&
                  rate.text.trim().isNotEmpty);
      },
      child: Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: false,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_rounded),
            onPressed: () => AdService.popWithInterstitial(context,
                eligible: principal > 0 &&
                    tenureMonths > 0 &&
                    rate.text.trim().isNotEmpty),
          ),
          title: Text(AppStrings.translate(context, 'Loan EMI'),
              style: TextStyle(fontWeight: FontWeight.w800)),
        ),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
          children: [
            _inputCard(),
            const SizedBox(height: 16),
            if (principal > 0 && tenureMonths > 0 && annualRate >= 0) ...[
              _resultCard(result),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: FilledButton.tonalIcon(
                      onPressed: _savingPlan ||
                              _savedSignature ==
                                  _signature(principal, annualRate, tenureYears)
                          ? null
                          : () => _savePlan(
                                result,
                                principal,
                                annualRate,
                                tenureYears,
                              ),
                      icon: Icon(
                        _savedSignature ==
                                _signature(principal, annualRate, tenureYears)
                            ? Icons.bookmark_added_rounded
                            : Icons.bookmark_add_rounded,
                      ),
                      label: Text(
                        _savingPlan
                            ? 'Saving…'
                            : _savedSignature ==
                                    _signature(
                                        principal, annualRate, tenureYears)
                                ? 'Saved'
                                : 'Save plan',
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _shareResult(
                        result,
                        principal,
                        annualRate,
                        tenureYears,
                      ),
                      icon: const Icon(Icons.share_rounded),
                      label: const Text('Share'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              FinanceChartCard(
                title: 'Loan composition',
                subtitle: 'Principal vs interest across the full repayment',
                icon: Icons.pie_chart_rounded,
                child: AnimatedCompositionChart(
                  first: result.principal,
                  second: result.totalInterest,
                  firstLabel: 'Principal',
                  secondLabel: 'Interest',
                  firstColor: const Color(0xFF3B82F6),
                  secondColor: const Color(0xFFA78BFA),
                ),
              ),
              const SizedBox(height: 14),
              _smartInsight(interestRatio),
            ] else
              _emptyState(),
            const SizedBox(height: 14),
            FilledButton.icon(
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(54),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(17)),
              ),
              onPressed: tenureMonths > 0 && principal > 0
                  ? () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => AmortizationScreen(
                            principal: principal,
                            annualRate: annualRate,
                            tenureMonths: tenureMonths,
                          ),
                        ),
                      )
                  : null,
              icon: const Icon(Icons.table_chart_rounded),
              label:
                  Text(AppStrings.translate(context, 'View full amortization')),
            ),
            const SizedBox(height: 14),
            const FinanceBannerAd(),
          ],
        ),
      ),
    );
  }

  Widget _inputCard() {
    return Container(
      padding: const EdgeInsets.fromLTRB(17, 18, 17, 6),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(25),
      ),
      child: Column(
        children: [
          FinanceInputSlider(
              label: 'Loan amount',
              controller: amount,
              suffix: '₹',
              min: 100000,
              max: 50000000,
              divisions: 4999,
              step: 10000,
              onChanged: (_) {
                setState(() => _savedSignature = null);
                _recordHistory();
              }),
          FinanceInputSlider(
              label: 'Interest rate',
              controller: rate,
              suffix: '%',
              min: 0,
              max: 20,
              divisions: 200,
              step: .1,
              onChanged: (_) {
                setState(() => _savedSignature = null);
                _recordHistory();
              }),
          FinanceInputSlider(
              label: 'Tenure',
              controller: years,
              suffix: 'yr',
              min: 1,
              max: 30,
              divisions: 29,
              integer: true,
              onChanged: (_) {
                setState(() => _savedSignature = null);
                _recordHistory();
              }),
        ],
      ),
    );
  }

  Widget _resultCard(EmiResult result) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Theme.of(context).brightness == Brightness.dark
            ? const Color(0xFF0A0A0A)
            : const Color(0xFF2563EB),
        borderRadius: BorderRadius.circular(27),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('YOUR MONTHLY EMI',
              style: TextStyle(
                  color: Colors.white60,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1)),
          const SizedBox(height: 7),
          TweenAnimationBuilder<double>(
            key: ValueKey(result.emi),
            tween: Tween(begin: 0, end: result.emi),
            duration: const Duration(milliseconds: 550),
            curve: Curves.easeOutCubic,
            builder: (_, value, __) => Text(
              money(value),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 35,
                fontWeight: FontWeight.w900,
                letterSpacing: -1,
              ),
            ),
          ),
          const SizedBox(height: 15),
          Row(
            children: [
              _pill(Icons.check_circle_rounded, 'Instant result'),
              const SizedBox(width: 7),
              _pill(Icons.lock_outline_rounded, 'Private'),
            ],
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: _resultMetric(
                  'Total interest',
                  money(result.totalInterest),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _resultMetric(
                  'Total repayment',
                  money(result.totalPayment),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _resultMetric(String label, String value) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label,
              style: const TextStyle(color: Colors.white70, fontSize: 11)),
          const SizedBox(height: 4),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 15,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      );

  Widget _pill(IconData icon, String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: .09),
        borderRadius: BorderRadius.circular(30),
      ),
      child: Row(
        children: [
          Icon(icon, size: 14, color: Colors.white70),
          const SizedBox(width: 5),
          Text(text,
              style: const TextStyle(color: Colors.white70, fontSize: 11)),
        ],
      ),
    );
  }

  Widget _smartInsight(double ratio) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final message = ratio >= .35
        ? 'A meaningful part of your total payment goes toward interest. Try the Prepayment tool to see how a lump-sum payment could change the scenario.'
        : 'Your principal makes up most of the projected payment. You can still compare a prepayment scenario before making a decision.';
    return Container(
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF0A0A0A) : const Color(0xFFF1EDFF),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: isDark ? const Color(0xFF1E1E1E) : const Color(0xFFDCD3FF),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.auto_awesome_rounded,
            color: isDark ? const Color(0xFFC4B5FD) : const Color(0xFF5B43C6),
          ),
          const SizedBox(width: 10),
          Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                Text(
                  'Smart insight',
                  style: TextStyle(
                    fontWeight: FontWeight.w900,
                    color: isDark ? Colors.white : const Color(0xFF211A3D),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  message,
                  style: TextStyle(
                    fontSize: 12,
                    height: 1.4,
                    color: isDark
                        ? const Color(0xFFD5D0E5)
                        : const Color(0xFF4B465B),
                  ),
                ),
              ])),
        ],
      ),
    );
  }

  Widget _emptyState() {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
            color:
                Theme.of(context).colorScheme.onSurface.withValues(alpha: .06)),
      ),
      child: const Row(
        children: [
          Icon(Icons.calculate_rounded, color: Color(0xFF3B82F6), size: 25),
          SizedBox(width: 12),
          Expanded(
              child: Text(
                  'Enter the loan amount, rate and tenure to see the animated EMI breakdown.',
                  style: TextStyle(fontSize: 12, height: 1.4))),
        ],
      ),
    );
  }
}
