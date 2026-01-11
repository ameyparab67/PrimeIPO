import 'package:flutter/material.dart';
import '../models/ipo_model.dart';
import '../widgets/ipo_card.dart';
import '../theme.dart';

class IpoHomeScreen extends StatefulWidget {
  const IpoHomeScreen({super.key});

  @override
  State<IpoHomeScreen> createState() => _IpoHomeScreenState();
}

class _IpoHomeScreenState extends State<IpoHomeScreen> {
  int selectedTab = 0;
  bool mainboard = true;
  bool sme = true;

  final List<String> tabs = ['LIVE', 'UPCOMING', 'LISTED'];

  final List<IPO> ipoList = [
    IPO(
      name: 'Modern Diagnostic & Research Centre Ltd',
      market: 'SME',
      status: 'LIVE',
      price: '₹85 - ₹90',
      dates: 'Dec 31 – Jan 2',
      lot: '1600',
      gmp: '₹12 (13%)',
    ),
    IPO(
      name: 'E to E Transportation Infra Ltd',
      market: 'SME',
      status: 'LISTED',
      price: '₹164 - ₹174',
      dates: 'Dec 26 – Dec 30',
      lot: '800',
      gmp: '₹123 (70%)',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final filteredList = ipoList.where((ipo) {
      if (tabs[selectedTab] != ipo.status) return false;
      if (!mainboard && ipo.market == 'MAINBOARD') return false;
      if (!sme && ipo.market == 'SME') return false;
      return true;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('PRIME IPO'),
        actions: const [
          Icon(Icons.search),
          SizedBox(width: 16),
          Icon(Icons.notifications),
          SizedBox(width: 16),
        ],
      ),

      body: Column(
        children: [
          // Market Filter
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                FilterChip(
                  label: const Text('Mainboard'),
                  selected: mainboard,
                  onSelected: (v) => setState(() => mainboard = v),
                  selectedColor: accentBlue,
                ),
                const SizedBox(width: 10),
                FilterChip(
                  label: const Text('SME'),
                  selected: sme,
                  onSelected: (v) => setState(() => sme = v),
                  selectedColor: accentBlue,
                ),
              ],
            ),
          ),

          // IPO List
          Expanded(
            child: ListView.builder(
              itemCount: filteredList.length,
              itemBuilder: (context, index) {
                return IpoCard(ipo: filteredList[index]);
              },
            ),
          ),
        ],
      ),

      // Bottom Tabs
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: selectedTab,
        selectedItemColor: accentBlue,
        unselectedItemColor: Colors.grey,
        onTap: (index) => setState(() => selectedTab = index),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.circle), label: 'Live'),
          BottomNavigationBarItem(icon: Icon(Icons.schedule), label: 'Upcoming'),
          BottomNavigationBarItem(icon: Icon(Icons.check_circle), label: 'Listed'),
        ],
      ),
    );
  }
}
