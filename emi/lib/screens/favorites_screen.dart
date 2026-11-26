import 'package:flutter/material.dart';
import '../services/app_strings.dart';
import '../services/local_store.dart';
import 'emi_screen.dart';
import 'gst_screen.dart';
import 'prepayment_screen.dart';
import 'search_screen.dart';
import 'sip_screen.dart';
import 'cash_counter_screen.dart';

class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({super.key});

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  late Future<Set<String>> future;

  @override
  void initState() {
    super.initState();
    future = LocalStore.favorites();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(AppStrings.translate(context, 'Favorites'),
            style: TextStyle(fontWeight: FontWeight.w800)),
      ),
      body: FutureBuilder<Set<String>>(
        future: future,
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final items = snapshot.data!;
          if (items.isEmpty) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'Tap the star on a tool or calculator to save it here.',
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }

          final widgets = items.map<Widget>((item) {
            return Card(
              child: ListTile(
                leading: const Icon(Icons.bookmark_rounded),
                title: Text(
                  item,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                trailing: IconButton(
                  tooltip: 'Remove $item from favorites',
                  icon: const Icon(Icons.close_rounded),
                  onPressed: () async {
                    await LocalStore.toggleFavorite(item);
                    if (!mounted) return;
                    setState(() {
                      future = LocalStore.favorites();
                    });
                  },
                ),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => _calculatorFor(item)),
                ),
              ),
            );
          }).toList();

          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: widgets.length,
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (_, index) => widgets[index],
          );
        },
      ),
    );
  }

  Widget _calculatorFor(String title) {
    return switch (title) {
      'EMI Calculator' => const EmiScreen(),
      'SIP Calculator' => const SipScreen(),
      'Prepayment' => const PrepaymentScreen(),
      'GST Calculator' => const GstScreen(),
      'Cash Counter' => const CashCounterScreen(),
      _ => const SearchScreen(),
    };
  }
}
