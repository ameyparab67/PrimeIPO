import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import '../Pages/admin_ipo_insert_page.dart';
import '../Pages/nse_watch_live.dart';
import 'ipo_detail_page.dart';


class PrimeIPODashboard extends StatefulWidget {
  const PrimeIPODashboard({super.key});

  @override
  State<PrimeIPODashboard> createState() => _PrimeIPODashboardState();
}

String getTotalSubscriptionTimes(Map<String, dynamic> ipo) {
  final detail = ipo["subscriptionDetail"];

  if (detail is Map &&
      detail["Total"] is Map &&
      detail["Total"]["times"] != null) {
    final times = detail["Total"]["times"];
    return "${double.tryParse(times.toString())?.toStringAsFixed(2) ?? times}x";
  }

  return "-";
}

bool isLiveStatus(String? status) {
  if (status == null) return false;

  final s = status.toUpperCase();
  return s == "LIVE" ||
      s == "ALLOTMENT AWAITED" ||
      s == "ALLOTMENT TODAY" ||
      s == "ALLOTTED";
}

bool hasNseCode(Map<String, dynamic> ipo) {
  return ipo["basicInfo"]?["nseCode"] != null &&
      ipo["basicInfo"]["nseCode"].toString().isNotEmpty;
}

Widget buildStatusBadge(String status) {
  Color bg;
  Color dot;

  switch (status.toUpperCase()) {
    case "ALLOTMENT TODAY":
      bg = Colors.teal.shade100;
      dot = Colors.teal;
      break;
    case "ALLOTMENT AWAITED":
      bg = Colors.grey.shade300;
      dot = Colors.black;
      break;
    case "ALLOTTED":
      bg = Colors.deepOrange.shade100;
      dot = Colors.deepOrange;
      break;
    case "LIVE":
      bg = Colors.red.shade100;
      dot = Colors.red;
      break;
    default:
      bg = Colors.blue.shade100;
      dot = Colors.blue;
  }

  return Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
    decoration: BoxDecoration(
      color: bg,
      borderRadius: BorderRadius.circular(6),
    ),
    child: Row(
      children: [
        Icon(Icons.circle, size: 8, color: dot),
        const SizedBox(width: 6),
        Text(
          status,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    ),
  );
}
class _PrimeIPODashboardState extends State<PrimeIPODashboard> {
  late final DatabaseReference ipoRef;

  int selectedTab = 0;
  bool mainboard = true;
  bool sme = true;

  final user = FirebaseAuth.instance.currentUser;

  // 🔐 Admin Email
  final String adminEmail = 'ameyparab122@gmail.com';
  bool get isAdmin => user?.email == adminEmail;

  final List<String> tabs = ['LIVE', 'UPCOMING', 'LISTED'];

  @override
  void initState() {
    super.initState();
    ipoRef = FirebaseDatabase.instance.ref("users");
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // ================= APP BAR =================
      appBar: AppBar(
        title: const Text('PRIME IPO'),
        backgroundColor: const Color(0xFF0B3C91),
        foregroundColor: Colors.white,
        actions: const [
          Icon(Icons.search),
          SizedBox(width: 16),
          Icon(Icons.notifications),
          SizedBox(width: 12),
        ],
      ),

      // ================= DRAWER =================
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            UserAccountsDrawerHeader(
              decoration: const BoxDecoration(
                color: Color(0xFF0B3C91),
              ),
              accountName: Text(
                user?.displayName ?? 'Prime IPO User',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              accountEmail: Text(user?.email ?? ''),
              currentAccountPicture: const CircleAvatar(
                backgroundColor: Colors.white,
                child: Icon(Icons.person, size: 40),
              ),
            ),

            if (isAdmin)
              ListTile(
                leading: const Icon(Icons.add_box),
                title: const Text('Add New IPO'),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const AdminIPOInsertPage(),
                    ),
                  );
                },
              ),

            const Divider(),

            ListTile(
              leading: const Icon(Icons.logout, color: Colors.red),
              title: const Text('Logout'),
              onTap: () async {
                await FirebaseAuth.instance.signOut();
                if (mounted) Navigator.pop(context);
              },
            ),
          ],
        ),
      ),

      // ================= BODY =================
      body: Column(
        children: [
          // -------- MARKET FILTER --------
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                FilterChip(
                  label: const Text('Mainboard'),
                  selected: mainboard,
                  onSelected: (v) => setState(() => mainboard = v),
                  selectedColor: Colors.blue.shade100,
                ),
                const SizedBox(width: 10),
                FilterChip(
                  label: const Text('SME'),
                  selected: sme,
                  onSelected: (v) => setState(() => sme = v),
                  selectedColor: Colors.blue.shade100,
                ),
              ],
            ),
          ),

          // -------- IPO LIST --------
          Expanded(
            child: StreamBuilder<DatabaseEvent>(
              stream: ipoRef.onValue,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (!snapshot.hasData ||
                    snapshot.data!.snapshot.value == null) {
                  return const Center(child: Text("No IPO Data"));
                }

                final raw = snapshot.data!.snapshot.value;
                if (raw is! Map) {
                  return const Center(child: Text("Invalid IPO Data"));
                }

                // Collect all IPOs
                final List<Map<String, dynamic>> ipoList = [];

                raw.forEach((uid, userData) {
                  if (userData is Map && userData["IPO"] != null) {
                    final Map ipos = userData["IPO"];
                    ipos.forEach((key, ipo) {
                      ipoList.add(Map<String, dynamic>.from(ipo));
                    });
                  }
                });

                // Apply filters
                final filtered = ipoList.where((ipo) {
                  final status = ipo["ipoStatus"]?.toString().toUpperCase();

                  bool statusMatch = false;

                  if (selectedTab == 0) {
                    // LIVE TAB
                    statusMatch = isLiveStatus(status);
                  } else if (selectedTab == 1) {
                    // UPCOMING TAB
                    statusMatch = status == "UPCOMING";
                  } else if (selectedTab == 2) {
                    // LISTED TAB
                    statusMatch = status == "LISTED";
                  }

                  final marketMatch =
                      (mainboard && ipo["ipoType"] == "Mainboard") ||
                          (sme && ipo["ipoType"] == "SME");

                  return statusMatch && marketMatch;
                }).toList();


                if (filtered.isEmpty) {
                  return const Center(child: Text("No IPOs Found"));
                }

                // -------- GROWW STYLE CARD --------
                return ListView.builder(
                  itemCount: filtered.length,
                  itemBuilder: (context, index) {
                    final ipo = filtered[index];

                    return Card(
                      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      elevation: 2,
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [

                            // ===== TOP BADGES =====
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: Colors.blue.shade600,
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    getExchangeBadge(ipo),
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 13,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),

                                buildStatusBadge(ipo["ipoStatus"] ?? "")

                              ],
                            ),

                            const SizedBox(height: 12),

                            // ===== COMPANY + LOGO =====
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        ipo["companyName"] ?? "",
                                        style: const TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      const SizedBox(height: 6),
                                      Text(
                                        "Offer Date : ${formatDate(ipo["dates"]?["offerStart"])} to ${formatDate(ipo["dates"]?["offerEnd"])}",
                                        style: const TextStyle(fontSize: 14,fontWeight: FontWeight.bold),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        "Issue Size : ${ipo["basicInfo"]?["totalIssueSize"] ?? "-"}",
                                        style: const TextStyle(fontSize: 14,fontWeight: FontWeight.bold),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        "Industry : ${ipo["industry"] ?? ipo["Industry"] ?? "-"}",
                                        style: const TextStyle(
                                          fontSize: 14,fontWeight: FontWeight.bold)),

                                    ],
                                  ),
                                ),

                                // ===== LOGO RIGHT =====
                                Container(
                                  width: 80,
                                  height: 80,
                                  alignment: Alignment.center,
                                  child: (ipo["logoUrl"] != null &&
                                      ipo["logoUrl"].toString().isNotEmpty)
                                      ? Image.network(
                                    ipo["logoUrl"],
                                    fit: BoxFit.contain,
                                    errorBuilder: (_, __, ___) =>
                                    const Icon(Icons.business, size: 30),
                                  )
                                      : const Icon(Icons.business, size: 30),
                                ),
                              ],
                            ),

                            const SizedBox(height: 14),
                            const Divider(),

                            // ===== DATE / PRICE / LISTING =====
                            IntrinsicHeight(
                              child: Row(
                                children: [
                                  // LEFT
                                  Expanded(
                                    child: _infoColumn(
                                      "Allotment Date",
                                      formatDate(ipo["dates"]?["allotment"]),
                                      alignment: CrossAxisAlignment.start,
                                      textAlign: TextAlign.left,
                                    ),
                                  ),

                                  const VerticalDivider(thickness: 1, color: Color(0xFFE0E0E0)),

                                  // CENTER
                                  Expanded(
                                    child: Column(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      crossAxisAlignment: CrossAxisAlignment.center,
                                      children: [
                                        const Text(
                                          "Offer Price",
                                          style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                                        ),
                                        const SizedBox(height: 6),
                                        Text(
                                          ipo["pricing"]?["priceBand"] ?? "-",
                                          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                                        ),
                                      ],
                                    ),
                                  ),

                                  const VerticalDivider(thickness: 1, color: Color(0xFFE0E0E0)),

                                  // RIGHT
                                  Expanded(
                                    child: _infoColumn(
                                      "Listing Date",
                                      formatDate(ipo["dates"]?["listing"]),
                                      alignment: CrossAxisAlignment.end,
                                      textAlign: TextAlign.right,
                                    ),
                                  ),
                                ],
                              ),
                            ),





                            const SizedBox(height: 12),
                            const Divider(),

                            // ===== LOT / SUBS / GMP =====
                            IntrinsicHeight(
                              child: Row(
                                children: [
                                  // LEFT
                                  Expanded(
                                    child: _infoColumn(
                                      "Lot Size",
                                      "${ipo["pricing"]?["lotSize"] ?? "-"}",
                                      alignment: CrossAxisAlignment.start,
                                      textAlign: TextAlign.left,
                                    ),
                                  ),

                                  const VerticalDivider(thickness: 1, color: Color(0xFFE0E0E0)),

                                  // CENTER
                                  Expanded(
                                    child: _infoColumn(
                                      "Subs",
                                      getTotalSubscriptionTimes(ipo),
                                      alignment: CrossAxisAlignment.center,
                                      textAlign: TextAlign.center,
                                    ),

                                  ),

                                  const VerticalDivider(thickness: 1, color: Color(0xFFE0E0E0)),

                                  // RIGHT
                                  Expanded(
                                    child: _infoColumn(
                                      ipo["ipoStatus"] == "Listed" ? "Listed At" : "Premium (ELP)",
                                      ipo["currentGMP"] ?? "-",
                                      valueColor: Colors.green,
                                      alignment: CrossAxisAlignment.end,
                                      textAlign: TextAlign.right,
                                    ),
                                  ),
                                ],
                              ),
                            ),


                            const SizedBox(height: 16),

                            // ===== ACTION BUTTONS =====
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton(
                                onPressed: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => IPODetailPage(
                                        ipo: Map<String, dynamic>.from(ipo),
                                      ),
                                    ),
                                  );
                                },
                                child: const Text("View"),
                              ),
                            ),

                            // ✅ WATCH LIVE ONLY WHEN:
                            // 1️⃣ LISTED TAB
                            // 2️⃣ OR NSE CODE AVAILABLE
                            if (selectedTab == 2) ...[
                              const SizedBox(width: 12),
                              Expanded(
                                child: OutlinedButton(
                                  style: OutlinedButton.styleFrom(
                                    side: const BorderSide(color: Color(0xFF3F6AB3), width: 2),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    padding: const EdgeInsets.symmetric(vertical: 14),
                                  ),
                                  onPressed: () {
                                    final String? nseCode = ipo["NSECODE"];
                                    final String? companyName = ipo["companyName"];
                                    if (nseCode == null || nseCode.isEmpty) {
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        const SnackBar(content: Text("NSE Code not available")),
                                      );
                                      return;
                                    }

                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) => NSEWatchLivePage(
                                          nseCode: nseCode
                                        ),

                                      ),
                                    );
                                  },
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: const [
                                      Text("[ WATCH ",
                                          style: TextStyle(
                                              color: Color(0xFF3F6AB3),
                                              fontWeight: FontWeight.bold)),
                                      Icon(Icons.circle, size: 10, color: Colors.red),
                                      Text(" LIVE ]",
                                          style: TextStyle(
                                              color: Colors.red,
                                              fontWeight: FontWeight.bold)),
                                    ],
                                  ),
                                ),
                              ),
                            ]
                          ],
                        )


                        ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),

      // ================= BOTTOM TABS =================
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: selectedTab,
        selectedItemColor: const Color(0xFF1E88E5),
        unselectedItemColor: Colors.black,
        onTap: (index) => setState(() => selectedTab = index),
        items: const [
          BottomNavigationBarItem(
              icon: Icon(Icons.circle), label: 'Live'),
          BottomNavigationBarItem(
              icon: Icon(Icons.schedule), label: 'Upcoming'),
          BottomNavigationBarItem(
              icon: Icon(Icons.check_circle), label: 'Listed'),
        ],
      ),
    );
  }
  String getExchangeBadge(Map<String, dynamic> ipo) {
    final ipoType = ipo["ipoType"];
    final listingAt = ipo["basicInfo"]?["listingAt"];

    // MAINBOARD → show Mainboard
    if (ipoType == "Mainboard") {
      return "Mainboard";
    }

    // SME → show NSE-SME / BSE-SME
    if (ipoType == "SME") {
      if (listingAt == "NSE") return "NSE - SME";
      if (listingAt == "BSE") return "BSE - SME";
      return "SME";
    }

    return "-";
  }

  String formatDate(String? date) {
    if (date == null || date.isEmpty) return "-";

    try {
      final dt = DateTime.parse(date);
      const months = [
        "Jan", "Feb", "Mar", "Apr", "May", "Jun",
        "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"
      ];

      return "${months[dt.month - 1]} "
          "${dt.day.toString().padLeft(2, '0')}, "
          "${dt.year}";
    } catch (e) {
      return date;
    }
  }

  Widget _verticalDivider() {
    return Container(
      height: 45
    );
  }


  // ================= HELPER =================
  Widget _infoColumn(
      String label,
      String value, {
        Color valueColor = Colors.black,
        CrossAxisAlignment alignment = CrossAxisAlignment.start,
        TextAlign textAlign = TextAlign.left,
      }) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: alignment,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.bold,
            color: Colors.black,
          ),
          textAlign: textAlign,
        ),
        const SizedBox(height: 6),
        Text(
          value,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: valueColor,
          ),
          textAlign: textAlign,
        ),
      ],
    );
  }


}
