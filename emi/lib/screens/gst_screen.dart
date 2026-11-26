import 'package:flutter/material.dart';
import '../models/calculation_record.dart';
import '../services/local_store.dart';
import '../services/app_strings.dart';
import '../services/ad_service.dart';
import '../utils/formatters.dart';
import '../services/finance_calculator.dart';
import '../widgets/app_card.dart';
import '../widgets/ad_banner.dart';

class GstItem {
  GstItem({String? name, double amount = 10000, double rate = 18})
      : name = TextEditingController(text: name ?? ''),
        amount = TextEditingController(text: amount.toStringAsFixed(0)),
        rate = rate;

  final TextEditingController name;
  final TextEditingController amount;
  double rate;

  void dispose() {
    name.dispose();
    amount.dispose();
  }
}

class GstScreen extends StatefulWidget {
  const GstScreen({super.key});

  @override
  State<GstScreen> createState() => _GstScreenState();
}

class _GstScreenState extends State<GstScreen> {
  final items = <GstItem>[
    GstItem(name: 'Item 1', amount: 10000, rate: 18),
    GstItem(name: 'Item 2', amount: 5000, rate: 5),
    GstItem(name: 'Item 3', amount: 2500, rate: 12),
  ];
  bool add = true;

  void _recordHistory() {
    if (!items.any((item) => _amount(item) > 0)) return;
    LocalStore.addHistory(CalculationRecord(
        type: 'gst',
        title: 'GST Calculator',
        summary:
            'Total ${money(grandTotal)} • GST ${money(totalGst)} • ${items.length} items',
        createdAt: DateTime.now(),
        inputs: {
          'addTax': add,
          'items': items
              .map((item) => {
                    'name': item.name.text,
                    'amount': _amount(item),
                    'rate': item.rate
                  })
              .toList()
        }));
  }

  @override
  void dispose() {
    for (final item in items) {
      item.dispose();
    }
    super.dispose();
  }

  double _amount(GstItem item) =>
      double.tryParse(item.amount.text.replaceAll(',', '').trim()) ?? 0;

  double get totalBase => items.fold(0, (sum, item) {
        final result = FinanceCalculator.gst(
            amount: _amount(item), rate: item.rate, addTax: add);
        return sum + result.baseAmount;
      });

  double get totalGst => items.fold(0, (sum, item) {
        final result = FinanceCalculator.gst(
            amount: _amount(item), rate: item.rate, addTax: add);
        return sum + result.gstAmount;
      });

  double get grandTotal => items.fold(0, (sum, item) {
        final result = FinanceCalculator.gst(
            amount: _amount(item), rate: item.rate, addTax: add);
        return sum + result.totalAmount;
      });

  @override
  Widget build(BuildContext context) {
    final valid = items.any((item) => _amount(item) > 0);
    final theme = Theme.of(context);
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) AdService.popWithInterstitial(context, eligible: valid);
      },
      child: Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: false,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_rounded),
            onPressed: () =>
                AdService.popWithInterstitial(context, eligible: valid),
          ),
          title: Text(AppStrings.translate(context, 'GST Calculator')),
        ),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
          children: [
            _heroCard(),
            const SizedBox(height: 16),
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Calculation type',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 10),
                  SegmentedButton<bool>(
                    segments: const [
                      ButtonSegment(
                        value: true,
                        icon: Icon(Icons.add_rounded),
                        label: Text('Add GST'),
                      ),
                      ButtonSegment(
                        value: false,
                        icon: Icon(Icons.remove_rounded),
                        label: Text('Remove GST'),
                      ),
                    ],
                    selected: {add},
                    onSelectionChanged: (selection) {
                      setState(() => add = selection.first);
                      _recordHistory();
                    },
                  ),
                  const SizedBox(height: 9),
                  Text(
                    add
                        ? 'Add tax to the item price to get the final amount.'
                        : 'Extract the GST included in the item price.',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Your items',
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
                TextButton.icon(
                  onPressed: () => setState(() {
                    items.add(
                      GstItem(
                        name: 'Item ${items.length + 1}',
                        amount: 1000,
                        rate: 18,
                      ),
                    );
                  }),
                  icon: const Icon(Icons.add_rounded, size: 19),
                  label: const Text('Add item'),
                ),
              ],
            ),
            const SizedBox(height: 8),
            ...List.generate(
                items.length, (index) => _itemCard(index, items[index])),
            const SizedBox(height: 4),
            if (valid) _summaryCard(),
            const SizedBox(height: 12),
            const FinanceBannerAd(),
          ],
        ),
      ),
    );
  }

  Widget _heroCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: const LinearGradient(
          colors: [Color(0xFF2563EB), Color(0xFF0F766E)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: const Row(
        children: [
          Icon(Icons.receipt_long_rounded, color: Colors.white, size: 32),
          SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'GST, made simple',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                SizedBox(height: 5),
                Text(
                  'Calculate tax for multiple items and see your total instantly.',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 12,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _itemCard(int index, GstItem item) {
    final theme = Theme.of(context);
    final result = FinanceCalculator.gst(
      amount: _amount(item),
      rate: item.rate,
      addTax: add,
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: Theme.of(context)
                        .colorScheme
                        .primary
                        .withValues(alpha: .10),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '${index + 1}',
                    style: TextStyle(
                      color: theme.colorScheme.primary,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    controller: item.name,
                    textCapitalization: TextCapitalization.words,
                    decoration: const InputDecoration(
                      hintText: 'Item name',
                      border: InputBorder.none,
                      filled: false,
                      contentPadding: EdgeInsets.symmetric(vertical: 8),
                    ),
                  ),
                ),
                if (items.length > 1)
                  IconButton(
                    tooltip: 'Remove item',
                    onPressed: () => setState(() {
                      item.dispose();
                      items.removeAt(index);
                      _recordHistory();
                    }),
                    icon: const Icon(Icons.delete_outline_rounded, size: 21),
                  ),
              ],
            ),
            const SizedBox(height: 10),
            TextField(
              controller: item.amount,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              onChanged: (_) {
                setState(() {});
                _recordHistory();
              },
              decoration: const InputDecoration(
                labelText: 'Item price',
                prefixText: '₹ ',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 14),
            const Text(
              'GST rate',
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [0, 5, 12, 18, 28].map((rate) {
                final selected = item.rate == rate;
                return ChoiceChip(
                  label: Text('$rate%'),
                  selected: selected,
                  onSelected: (_) {
                    setState(() => item.rate = rate.toDouble());
                    _recordHistory();
                  },
                );
              }).toList(),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: theme.colorScheme.surfaceContainerLow,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: _itemMetric(
                      'GST amount',
                      money(result.gstAmount),
                      theme,
                    ),
                  ),
                  Container(
                    width: 1,
                    height: 30,
                    color: theme.colorScheme.outlineVariant,
                  ),
                  Expanded(
                    child: _itemMetric(
                      add ? 'Price with GST' : 'Base price',
                      money(add ? result.totalAmount : result.baseAmount),
                      theme,
                      alignEnd: true,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _itemMetric(
    String label,
    String value,
    ThemeData theme, {
    bool alignEnd = false,
  }) {
    return Column(
      crossAxisAlignment:
          alignEnd ? CrossAxisAlignment.end : CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: theme.textTheme.labelSmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          value,
          style: theme.textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }

  Widget _summaryCard() {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: theme.colorScheme.primaryContainer,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.receipt_rounded,
                color: theme.colorScheme.onPrimaryContainer,
              ),
              const SizedBox(width: 9),
              Text(
                'Invoice summary',
                style: theme.textTheme.titleMedium?.copyWith(
                  color: theme.colorScheme.onPrimaryContainer,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          _summaryRow('Taxable amount', money(totalBase), theme),
          const SizedBox(height: 8),
          _summaryRow('Total GST', money(totalGst), theme),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 12),
            child: Divider(height: 1),
          ),
          Text(
            add ? 'Total payable' : 'Amount including GST',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onPrimaryContainer,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            money(grandTotal),
            style: theme.textTheme.headlineSmall?.copyWith(
              color: theme.colorScheme.onPrimaryContainer,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    );
  }

  Widget _summaryRow(String label, String value, ThemeData theme) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(color: theme.colorScheme.onPrimaryContainer),
        ),
        Text(
          value,
          style: TextStyle(
            color: theme.colorScheme.onPrimaryContainer,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }
}
