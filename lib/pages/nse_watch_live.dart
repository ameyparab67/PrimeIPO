import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class NSEWatchLivePage extends StatefulWidget {
  final String nseCode;

  const NSEWatchLivePage({
    super.key,
    required this.nseCode,
  });

  @override
  State<NSEWatchLivePage> createState() => _NSEWatchLivePageState();
}

class _NSEWatchLivePageState extends State<NSEWatchLivePage> {
  Map<String, dynamic>? data;
  Timer? timer;

  @override
  void initState() {
    super.initState();
    fetchData();
    timer = Timer.periodic(const Duration(seconds: 5), (_) => fetchData());
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  Future<void> fetchData() async {
    final url = Uri.parse(
      'https://www.nseindia.com/api/quote-equity?symbol=${widget.nseCode}',
    );

    final res = await http.get(url, headers: {
      'User-Agent': 'Mozilla/5.0',
      'Accept': 'application/json',
      'Referer': 'https://www.nseindia.com/',
    });

    if (!mounted) return;

    setState(() => data = jsonDecode(res.body));
  }

  @override
  Widget build(BuildContext context) {
    if (data == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final info = data!['info'];
    final price = data!['priceInfo'];
    final meta = data!['metadata'];

    /// ✅ PRICE LOGIC (VERY IMPORTANT)
    final double previousClose =
        (price['previousClose'] as num?)?.toDouble() ?? 0.0;

    final double close =
        (price['close'] as num?)?.toDouble() ?? 0.0;

    final double lastPrice =
        (price['lastPrice'] as num?)?.toDouble() ?? 0.0;

    /// 👉 Display price rule
    final double displayPrice = close > 0 ? close : lastPrice;

    /// ✅ CORRECT CHANGE & %
    final double change = displayPrice - previousClose;
    final double changePercent =
    previousClose == 0 ? 0 : (change / previousClose) * 100;

    final bool isDown = change < 0;

    /// DAY RANGE
    final double dayLow =
    (price['intraDayHighLow']?['min'] as num).toDouble();
    final double dayHigh =
    (price['intraDayHighLow']?['max'] as num).toDouble();

    final double sliderValue =
    displayPrice.clamp(dayLow, dayHigh);

    /// VOLUME (MATCHES YOUR SCREENSHOT)
    final int volume =
        data!['securityWiseDP']?['quantityTraded'] ?? 0;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Watch Live"),
        elevation: 1,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            /// COMPANY NAME
            Text(
              info['companyName'],
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 16),

            /// NSE PRICE CARD
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.blue.shade50,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("NSE",
                      style: TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 6),
                  Text(
                    displayPrice.toStringAsFixed(2),
                    style: const TextStyle(
                        fontSize: 28, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    "${change.toStringAsFixed(2)} "
                        "(${changePercent.toStringAsFixed(2)}%)",
                    style: TextStyle(
                      color: isDown ? Colors.red : Colors.green,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            /// DAY RANGE
            const Text("Day’s range",
                style: TextStyle(fontWeight: FontWeight.bold)),
            Row(
              children: [
                Text(dayLow.toStringAsFixed(2)),
                Expanded(
                  child: Slider(
                    value: sliderValue,
                    min: dayLow,
                    max: dayHigh,
                    onChanged: (_) {},
                  ),
                ),
                Text(dayHigh.toStringAsFixed(2)),
              ],
            ),

            const SizedBox(height: 10),

            _row("Open", price['open']),
            _row("Pre.Close", previousClose),
            _row("Volume", volume),
            _row("Avg. trade price", price['vwap']),
            _row("Last traded at", meta['lastUpdateTime']),
            _row("Lower circuit", price['lowerCP']),
            _row("Upper circuit", price['upperCP']),
            _row("52W high", price['weekHighLow']['max']),
            _row("52W low", price['weekHighLow']['min']),
          ],
        ),
      ),
    );
  }

  Widget _row(String label, dynamic value) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Color(0xFFE0E0E0))),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label,
              style: const TextStyle(fontWeight: FontWeight.bold)),
          Text(value.toString(),
              style: const TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}
