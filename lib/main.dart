import 'package:finance/definitions.dart';
import 'package:finance/storage.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

void main() {
  runApp(const MainApp());
}

class MainApp extends StatefulWidget {
  const MainApp({super.key});

  @override
  State<MainApp> createState() => _MainAppState();
}

class _MainAppState extends State<MainApp> {
  SpendType type = SpendType.food;
  List<Spend> spends = [];

  final storage = SpendStorage();
  final amountController = TextEditingController();
  final currencyFormat = NumberFormat.currency(
    locale: 'es_MX',
    symbol: '\$'
  );

  @override
  initState() {
    super.initState();
    amountController.addListener(_formatInput);

    storage.loadSpends().then((loaded) {
      setState(() => spends = loaded);
    });
  }

  void _formatInput() {
      final text = amountController.text.replaceAll(RegExp(r'[^0-9]'), '');
      if (text.isEmpty) return;

      final value = double.parse(text) / 100;
      final formatted = currencyFormat.format(value);

      if (formatted != amountController.text) {
        amountController.value = amountController.value.copyWith(
          text: formatted,
          selection: TextSelection.collapsed(offset: formatted.length)
        );
      }
  }

  void addSpend(Spend spend) {
    setState(() {
      spends.add(spend);
    });
    storage.saveSpends(spends);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        appBar: AppBar(title: Text('When le ganas a la nu')),
        body: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            children: [
              TextField(
                decoration: InputDecoration(hintText: '\$69.00'),
                controller: amountController,
                keyboardType: TextInputType.number,
              ),
              SizedBox(height: 16),
              SegmentedButton(
                style: OutlinedButton.styleFrom(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadiusGeometry.circular(8),
                  ),
                ),
                segments: [
                  ButtonSegment(
                    value: SpendType.food,
                    label: Text('Comida'),
                    icon: Icon(Icons.local_dining),
                  ),
                  ButtonSegment(
                    value: SpendType.transport,
                    label: Text('Transporte'),
                    icon: Icon(Icons.directions_car),
                  ),
                  ButtonSegment(
                    value: SpendType.idle,
                    label: Text('Ocio'),
                    icon: Icon(Icons.extension),
                  ),
                ],
                selected: {type},
                onSelectionChanged: (selection) => setState(() {
                  type = selection.first;
                }),
              ),
              SizedBox(height: 16),
              FilledButton(
                style: FilledButton.styleFrom(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                onPressed: () {
                  final text = amountController.text.replaceAll(RegExp(r'[^0-9.]'), '');
                  if (text.isEmpty) return;

                  final amount = double.tryParse(text);
                  if (amount == null) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Cantidad inválida')),
                    );
                    return;
                  }

                  final spend = Spend(
                    type: type,
                    amount: amount,
                    date: DateTime.now(),
                  );
                  addSpend(spend);
                },
                child: Text('Registrar'),
              ),
              ListView.builder(itemBuilder: (context, index) {
                  return ListTile(
                    title: Text(currencyFormat.format(spends[index].amount)),
                    subtitle: Text(spends[index].type.name),
                  );
              })
            ],
          ),
        ),
      ),
    );
  }
}
