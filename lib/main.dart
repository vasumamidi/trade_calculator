import 'package:flutter/material.dart';

void main() {
  runApp(const TradeCalculatorApp());
}

class TradeCalculatorApp extends StatelessWidget {
  const TradeCalculatorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Trade Calculator',
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),
      home: const TradeCalculatorScreen(),
    );
  }
}

class TradeCalculatorScreen extends StatefulWidget {
  const TradeCalculatorScreen({super.key});

  @override
  State<TradeCalculatorScreen> createState() => _TradeCalculatorScreenState();
}

class _TradeCalculatorScreenState extends State<TradeCalculatorScreen> {
  String selectedIndex = 'Nifty 50';
  int lotSize = 75;
  int lots = 1;
  double buyPrice = 0.0;
  double sellPrice = 0.0;
  int points = 0;

  /// Updated lot sizes (2025)
  final Map<String, int> lotSizes = {
    'Nifty 50': 75,
    'Bank Nifty': 35,
    'Sensex': 20,
    'Nifty Midcap Select': 140,
    'Nifty Financial Svcs': 65,
    'Nifty Next 50': 25,
    'BSE Bankex': 30,
    'BSE Sensex 50': 70,
  };

  double get totalBuy => lotSize * lots * buyPrice;
  double get totalSell => lotSize * lots * sellPrice;

  String get resultText {
    // Special case: Only Buy Price entered
    if (points == 0 && sellPrice <= 0 && buyPrice > 0) {
      return 'Buy Price: ₹${totalBuy.toStringAsFixed(2)}';
    }

    // No calculation possible
    if (points == 0 && (buyPrice <= 0 || sellPrice <= 0)) {
      return '';
    }

    if (points != 0) {
      final diff = points * lotSize * lots;
      return diff > 0
          ? 'Profit: ₹${diff.toStringAsFixed(2)}'
          : 'Loss: ₹${diff.abs().toStringAsFixed(2)}';
    } else {
      final diff = totalSell - totalBuy;
      if (diff == 0) return 'No Profit / Loss';
      return diff > 0
          ? 'Profit: ₹${diff.toStringAsFixed(2)}'
          : 'Loss: ₹${diff.abs().toStringAsFixed(2)}';
    }
  }

  Color _getResultColor() {
    // Special case: Only Buy Price entered
    if (points == 0 && sellPrice <= 0 && buyPrice > 0) {
      return Colors.green;
    }

    // No data
    if (points == 0 && (buyPrice <= 0 || sellPrice <= 0)) {
      return Colors.orange;
    }

    // Normal P/L check
    if (points != 0) {
      final diff = points * lotSize * lots;
      if (diff > 0) return Colors.green;
      if (diff < 0) return Colors.red;
    } else {
      final diff = totalSell - totalBuy;
      if (diff > 0) return Colors.green;
      if (diff < 0) return Colors.red;
    }
    return Colors.orange;
  }

  void reset() {
    setState(() {
      lots = 1;
      buyPrice = 0;
      sellPrice = 0;
      points = 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Trade Calculator'),
        leading: Container(
          margin: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFFE1306C), Color(0xFFFFC371)],  // pink-orange gradient
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(15),
          ),
          child: Padding(
            padding: const EdgeInsets.all(4.0),
            child: Image.asset(
              "assets/icon/trade.png",
              fit: BoxFit.contain,
            ),
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.only(
          left: 16,
          right: 16,
          bottom: MediaQuery.of(context).viewInsets.bottom + 20,
          top: 16,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.orange),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  resultText,
                  style: TextStyle(
                    fontSize: 30,
                    fontWeight: FontWeight.bold,
                    color: _getResultColor(),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),

            /// Selection chips — horizontally scrollable
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: lotSizes.keys.map((type) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4.0),
                    child: ChoiceChip(
                      label: Text(type),
                      selected: selectedIndex == type,
                      onSelected: (_) {
                        setState(() {
                          selectedIndex = type;
                          lotSize = lotSizes[type]!;
                        });
                      },
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 20),

            /// Price details row
            Row(
              children: [
                Expanded(
                  child: _buildBox('BUY PRICE', buyPrice.toStringAsFixed(2)),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _buildBox(
                      'TOTAL BUY PRICE', totalBuy.toStringAsFixed(2)),
                ),
              ],
            ),
            const SizedBox(height: 10),

            Row(
              children: [
                Expanded(
                  child: _buildBox(
                    'SELL PRICE',
                    (points != 0
                        ? (buyPrice + points).toStringAsFixed(2)
                        : sellPrice.toStringAsFixed(2)),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _buildBox(
                    'TOTAL SELL PRICE',
                    (points != 0
                        ? (lotSize * lots * (buyPrice + points))
                        .toStringAsFixed(2)
                        : totalSell.toStringAsFixed(2)),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),

            /// Editable steppers in desired order
            _buildStepper(
              label: 'Buy Price',
              value: buyPrice,
              onChanged: (val) => setState(() => buyPrice = val),
            ),
            _buildStepper(
              label: 'Lots',
              value: lots.toDouble(),
              min: 1,
              max: 100,
              onChanged: (val) => setState(() => lots = val.toInt()),
            ),
            _buildStepper(
              label: 'Sell Price',
              value: sellPrice,
              onChanged: (val) => setState(() => sellPrice = val),
            ),
            _buildStepper(
              label: 'Points',
              value: points.toDouble(),
              onChanged: (val) => setState(() => points = val.toInt()),
            ),

            const SizedBox(height: 10),

            /// Reset button
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              onPressed: reset,
              child: const Text(
                'RESET',
                style: TextStyle(fontWeight: FontWeight.bold,fontSize: 30),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBox(String title, String value) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(10),
        boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 4)],
      ),
      child: Column(
        children: [
          Text(title, style: const TextStyle(fontWeight: FontWeight.bold,  fontSize: 15, // bigger number text
          )),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(
                fontSize: 22, fontWeight: FontWeight.bold, color: Colors.blue),
          ),
        ],
      ),
    );
  }

  Widget _buildStepper({
    required String label,
    required double value,
    required ValueChanged<double> onChanged,
    double step = 1,
    double min = 0,
    double max = 100000,
  }) {
    final controller =
    TextEditingController(text: value.toStringAsFixed(step % 1 == 0 ? 0 : 2));

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.0),
      child: Row(
        children: [
          Expanded(
              flex: 2,
              child: Text('$label:',
                  style: const TextStyle(fontWeight: FontWeight.bold,fontSize: 25))),
          IconButton(
            icon: const Icon(Icons.remove_circle_outline),
            onPressed: value > min ? () => onChanged(value - step) : null,
          ),
          Container(
            width: 60,
            padding: const EdgeInsets.symmetric(horizontal: 4),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey),
              borderRadius: BorderRadius.circular(6),
            ),
            child: TextField(
              controller: controller,
              keyboardType:
              const TextInputType.numberWithOptions(decimal: true),
              textAlign: TextAlign.center,
              style: const TextStyle(fontWeight: FontWeight.bold,fontSize: 25),
              decoration: const InputDecoration(
                border: InputBorder.none,
                isDense: true,
                contentPadding: EdgeInsets.symmetric(vertical: 8),
              ),
              onSubmitted: (val) {
                final parsed = double.tryParse(val);
                if (parsed != null) {
                  if (parsed < min) {
                    onChanged(min);
                  } else if (parsed > max) {
                    onChanged(max);
                  } else {
                    onChanged(parsed);
                  }
                } else {
                  controller.text =
                      value.toStringAsFixed(step % 1 == 0 ? 0 : 2);
                }
              },
            ),
          ),
          IconButton(
            icon: const Icon(Icons.add_circle_outline),
            onPressed: value < max ? () => onChanged(value + step) : null,
          ),
        ],
      ),
    );
  }
}
