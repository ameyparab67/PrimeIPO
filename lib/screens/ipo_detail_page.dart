import 'package:flutter/material.dart';

class IPODetailPage extends StatefulWidget {
  final Map<String, dynamic> ipo;
  const IPODetailPage({super.key, required this.ipo});

  @override
  State<IPODetailPage> createState() => _IPODetailPageState();
}

/// 🔐 SAFE MAP CONVERTER (Firebase Proof)
Map<String, dynamic> asMap(dynamic v) {
  if (v == null || v is! Map) return {};
  return Map<String, dynamic>.from(v);
}

class _IPODetailPageState extends State<IPODetailPage> {
  bool showFullAbout = false;

  bool get hasSubscription {
    final subs = widget.ipo["subscriptionDetail"];
    return subs is Map && subs.isNotEmpty;
  }

  @override
  Widget build(BuildContext context) {
    final ipo = widget.ipo;

    return Scaffold(
      backgroundColor: const Color(0xffF4F6F8),
      appBar: AppBar(
        title: Text(ipo["companyName"] ?? ""),
        actions: const [
          Icon(Icons.share),
          SizedBox(width: 12),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          _topHeader(),
          _subscriptionCards(),
          if (hasSubscription) _subscriptionDetailTable(),
          if (hasSubscription) _applicationWiseTable(),
          if (hasSubscription) _subscriptionDemandTable(),
          if (hasSubscription) _dayWiseSubscription(),
          _lotDistributionTable(),
          _reservationTable(),
          _kpiTable(),
          _financialsTable(),
          _peerValuationTable(),
          _peerFinancialTable(),

          _aboutCompany(),
          _bulletCard("Strength Factors", ipo["strengths"]),
          _bulletCard("Risk Factors", ipo["risks"]),
          _registrarCard(),
          _leadManagersCard(),
          _companyAddressCard(),
        ],
      ),
    );
  }

  // ================= HEADER =================

  Widget _topHeader() {
    final ipo = widget.ipo;

    return _card(
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _pill(ipo["ipoType"] ?? ""),
              const Spacer(),
              _statusPill(ipo["ipoStatus"]),
            ],
          ),
          const SizedBox(height: 12),

          Row(
            children: [
              if ((ipo["logoUrl"] ?? "").toString().isNotEmpty)
                Image.network(
                  ipo["logoUrl"],
                  height: 48,
                  errorBuilder: (_, __, ___) =>
                  const Icon(Icons.business, size: 40),
                )
              else
                const Icon(Icons.business, size: 40),

              const SizedBox(width: 12),

              Expanded(
                child: Text(
                  ipo["companyName"] ?? "",
                  style: const TextStyle(
                      fontSize: 18, fontWeight: FontWeight.bold),
                ),
              )
            ],
          ),

          const SizedBox(height: 8),
          Text(
            "Offer Date : ${ipo["dates"]?["offerStart"] ?? "-"} to ${ipo["dates"]?["offerEnd"] ?? "-"}",
          ),
          const SizedBox(height: 4),
          Text(
            "Issue Size : ₹${ipo["basicInfo"]?["totalIssueSize"] ?? "-"}",
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }

  // ================= SUMMARY CARDS =================

  Widget _subscriptionCards() {
    final pricing = asMap(widget.ipo["pricing"]);
    final subs = asMap(widget.ipo["subscriptionDetail"]);

    return _card(
      GridView.count(
        shrinkWrap: true,
        crossAxisCount: 3,
        childAspectRatio: 1.1,
        physics: const NeverScrollableScrollPhysics(),
        children: [
          _infoTile("Offer Price", pricing["priceBand"]?.toString() ?? "-"),
          _infoTile("Lot Size", "${pricing["lotSize"] ?? "-"} Shares"),
          _infoTile(
            "Subscription",
            "${subs["Total"]?["times"]?.toString() ?? "0"}x",
          ),
          _infoTile("Allotment", widget.ipo["dates"]?["allotment"] ?? "-"),
          _infoTile("Listing", widget.ipo["dates"]?["listing"] ?? "-"),
          _infoTile("Status", widget.ipo["ipoStatus"] ?? "-"),
        ],
      ),
    );
  }

// ================= SUBSCRIPTION Detail =================
  Widget _subscriptionDetailTable() {
    final Map<String, dynamic> subs =
    asMap(widget.ipo["subscriptionDetail"]);

    if (subs.isEmpty) return const SizedBox();

    // ✅ Fixed desired order
    final List<String> fixedOrder = [
      "QIB",
      "NIB",
      "Retail",
      "HNIs (10L+)",
      "HNIs (2–10L)",
    ];

    final List<List<String>> rows = [];

    // 1️⃣ Add fixed categories first (if present)
    for (final key in fixedOrder) {
      if (subs.containsKey(key)) {
        final data = asMap(subs[key]);
        rows.add([
          key,
          data["offered"]?.toString() ?? "-",
          data["applied"]?.toString() ?? "-",
          data["times"]?.toString() ?? "-",
        ]);
      }
    }

    // 2️⃣ Add any EXTRA categories (except Total & fixed ones)
    subs.forEach((key, value) {
      if (key == "Total") return;
      if (fixedOrder.contains(key)) return;

      final data = asMap(value);
      rows.add([
        key,
        data["offered"]?.toString() ?? "-",
        data["applied"]?.toString() ?? "-",
        data["times"]?.toString() ?? "-",
      ]);
    });

    // 3️⃣ Add TOTAL at the END (always)
    if (subs.containsKey("Total")) {
      final total = asMap(subs["Total"]);
      rows.add([
        "Total",
        total["offered"]?.toString() ?? "-",
        total["applied"]?.toString() ?? "-",
        total["times"]?.toString() ?? "-",
      ]);
    }

    return _tableCard(
      "Subscription Detail (No. of Shares)",
      ["Category", "Offered", "Applied", "Times"],
      rows,
    );
  }

  // ================= applicationWise TABLE =================
  Widget _applicationWiseTable() {
    final List list = widget.ipo["applicationWise"] ?? [];
    if (list.isEmpty) return const SizedBox();

    final List<List<String>> rows = list.map<List<String>>((e) {
      final m = asMap(e);
      return [
        m["category"]?.toString() ?? "-",
        m["reserved"]?.toString() ?? "-",
        m["applied"]?.toString() ?? "-",
        m["times"]?.toString() ?? "-",
      ];
    }).toList();

    return _tableCard(
      "Application Wise Breakup (Approx. no of Application)",
      ["Category", "Reserved", "Applied", "Times"],
      rows,
    );
  }

  // ================= SUBSCRIPTION TABLE =================

  Widget _subscriptionDemandTable() {
    final List list = widget.ipo["subscriptionDemand"] ?? [];
    if (list.isEmpty) return const SizedBox();

    return _tableCard(
      "Subscription Demand (₹ Cr)",
      ["Category", "Offered", "Demand", "Times"],
      list.map<List<String>>((d) {
        return [
          d["category"]?.toString() ?? "-",
          d["offered"]?.toString() ?? "-",
          d["demand"]?.toString() ?? "-",
          "${d["times"] ?? "-"}x",
        ];
      }).toList(),
    );
  }


  // ================= DAY WISE =================

  Widget _dayWiseSubscription() {
    final List<Map<String, dynamic>> list =
    (widget.ipo["dayWiseSubscription"] as List? ?? [])
        .map((e) => asMap(e))
        .toList();

    if (list.isEmpty) return const SizedBox();

    return _card(
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Day Wise Subscription Details",
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),

          // 👉 Horizontal scroll FIX
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: SizedBox(
              width: 520, // FIXED TOTAL WIDTH (important)
              child: Column(
                children: [
                  // ================= HEADER =================
                  Row(
                    children: const [
                      SizedBox(width: 90, child: Text(
                        "As on",
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      )
                           ),
                      SizedBox(width: 70, child: Center(child:Text(
                        "QIB",
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      )
                          )),
                      SizedBox(width: 180, child: Center(child:Text(
                        "NII",
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      )
                          )),
                      SizedBox(width: 80, child: Center(child:Text(
                        "Retail",
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      )
                          )),
                      SizedBox(width: 80, child: Center(child:Text(
                        "Total",
                         style: const TextStyle(fontWeight: FontWeight.bold),
                      )
                      )),
                    ],
                  ),

                  const Divider(height: 24),

                  // ================= ROWS =================
                  ...list.map((d) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // DATE
                          SizedBox(
                            width: 90,
                            child: Text(d["dateTime"] ?? "-"),
                          ),

                          // QIB
                          SizedBox(
                            width: 70,
                            child: Center(child: Text(d["qib"] ?? "-")),
                          ),

                          // NII TREE
                          SizedBox(
                            width: 180,
                            child: Column(
                              children: [
                                Text(
                                  d["niiTotal"] ?? "-",
                                  style: const TextStyle(fontWeight: FontWeight.bold),
                                ),
                                const SizedBox(height: 6),
                                Container(width: 1, height: 10, color: Colors.grey),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Container(width: 30, height: 1, color: Colors.grey),
                                    Container(width: 30, height: 1, color: Colors.grey),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                const Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    SizedBox(width: 80, child: Center(child: Text("bNII", style: TextStyle(fontSize: 12)))),

                                    SizedBox(width: 80, child: Center(child: Text("sNII", style: TextStyle(fontSize: 12)))),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    SizedBox(width: 80, child: Center(child: Text(d["bnii"] ?? "-"))),
                                    SizedBox(width: 80, child: Center(child: Text(d["snii"] ?? "-"))),
                                  ],
                                ),
                              ],
                            ),
                          ),

                          // RETAIL
                          SizedBox(
                            width: 80,
                            child: Center(child: Text(d["retail"] ?? "-")),
                          ),

                          // TOTAL
                          SizedBox(
                            width: 80,
                            child: Center(
                              child: Text(
                                d["total"] ?? "-",
                                style: const TextStyle(fontWeight: FontWeight.bold),
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }




  // ================= lotDistribution =================
  Widget _lotDistributionTable() {
    final List list = widget.ipo["lotDistribution"] ?? [];
    if (list.isEmpty) return const SizedBox();

    return _tableCard(
      "Lot Distribution",
      ["Category", "Lots", "Qty", "Amount"],
      list.map<List<String>>((d) {
        return [
          d["category"]?.toString() ?? "-",
          d["lots"]?.toString() ?? "-",
          d["qty"]?.toString() ?? "-",
          d["amount"]?.toString() ?? "-",
        ];
      }).toList(),
    );
  }
// ================= reservation =================
  Widget _reservationTable() {
    final List list = widget.ipo["reservation"] ?? [];
    if (list.isEmpty) return const SizedBox();

    final List<List<String>> rows = list.map<List<String>>((e) {
      final m = asMap(e);
      return [
        m["category"]?.toString() ?? "-",
        m["percentage"]?.toString() ?? "-",
        m["shares"]?.toString() ?? "-",
      ];
    }).toList();

    return _tableCard(
      "IPO Reservation",
      ["Category", "Reserved %", "Shares"],
      rows,
    );
  }

  // ================= _kpi =================
  Widget _kpiTable() {
    final List<Map<String, dynamic>> kpiList =
    (widget.ipo["kpi"] as List? ?? [])
        .map((e) => Map<String, dynamic>.from(e))
        .toList();

    if (kpiList.isEmpty) return const SizedBox();

    return _card(
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Key Performance Indicators",
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),

          Table(
            border: TableBorder.all(color: Colors.grey.shade300),
            columnWidths: const {
              0: FixedColumnWidth(120),
            },
            children: [
              // HEADER
              TableRow(
                children: [
                  _th("KPI"),
                  ...kpiList.map((k) => _th(k["period"] ?? "-")),
                ],
              ),

              _kpiRow("ROE", kpiList, "roe"),
              _kpiRow("ROCE", kpiList, "roce"),
              _kpiRow("RONW", kpiList, "ronw"),
              _kpiRow("EPS", kpiList, "eps"),
              _kpiRow("PE (Pre IPO)", kpiList, "pePreIpo"),
              _kpiRow("PE (Post IPO)", kpiList, "pePostIpo"),
            ],
          ),
        ],
      ),
    );
  }
  TableRow _kpiRow(
      String label, List<Map<String, dynamic>> list, String key) {
    return TableRow(
      children: [
        _td(label, bold: true),
        ...list.map((e) => _td(e[key]?.toString() ?? "-")),
      ],
    );
  }

  // ================= FINANCIALS =================
  Widget _financialsTable() {
    final List<Map<String, dynamic>> list =
    (widget.ipo["financials"] as List? ?? [])
        .map((e) => Map<String, dynamic>.from(e))
        .toList();

    if (list.isEmpty) return const SizedBox();

    return _card(
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Company Financials (₹ Cr)",
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),

          Table(
            border: TableBorder.all(color: Colors.grey.shade300),
            columnWidths: const {
              0: FixedColumnWidth(140),
            },
            children: [
              TableRow(
                children: [
                  _th("Metric"),
                  ...list.map((f) => _th(f["period"] ?? "-")),
                ],
              ),

              _finRow("Assets", list, "assets"),
              _finRow("Revenue", list, "revenue"),
              _finRow("PAT", list, "profitAfterTax"),
              _finRow("Net Worth", list, "netWorth"),
              _finRow("Reserves", list, "reserves"),
              _finRow("Borrowings", list, "borrowings"),
            ],
          ),
        ],
      ),
    );
  }
  TableRow _finRow(
      String label, List<Map<String, dynamic>> list, String key) {
    return TableRow(
      children: [
        _td(label, bold: true),
        ...list.map((e) => _td(e[key]?.toString() ?? "-")),
      ],
    );
  }


  Widget _th(String text) => Padding(
    padding: const EdgeInsets.all(8),
    child: Text(
      text,
      style: const TextStyle(fontWeight: FontWeight.bold),
      textAlign: TextAlign.center,
    ),
  );

  Widget _td(String text, {bool bold = false}) => Padding(
    padding: const EdgeInsets.all(8),
    child: Text(
      text,
      style: TextStyle(fontWeight: bold ? FontWeight.bold : FontWeight.normal),
      textAlign: TextAlign.center,
    ),
  );

// ================= peerValuation =================
  Widget _peerValuationTable() {
    final List list = widget.ipo["peerValuation"] ?? [];
    if (list.isEmpty) return const SizedBox();

    return _tableCard(
      "Peer Valuation",
      ["Company", "PE", "CMP", "FV"],
      list.map<List<String>>((d) {
        return [
          d["company"]?.toString() ?? "-",
          d["pe"]?.toString() ?? "-",
          d["cmp"]?.toString() ?? "-",
          d["faceValue"]?.toString() ?? "-",
        ];
      }).toList(),
    );
  }

  // ================= peerFinancial =================
  Widget _peerFinancialTable() {
    final List list = widget.ipo["peerFinancial"] ?? [];
    if (list.isEmpty) return const SizedBox();

    return _tableCard(
      "Peer Financials",
      ["Company", "EPS", "NAV", "RONW"],
      list.map<List<String>>((d) {
        return [
          d["company"]?.toString() ?? "-",
          d["eps"]?.toString() ?? "-",
          d["nav"]?.toString() ?? "-",
          d["ronw"]?.toString() ?? "-",
        ];
      }).toList(),
    );
  }

  // ================= ABOUT =================

  Widget _aboutCompany() {
    final String text = widget.ipo["aboutCompany"]?.toString() ?? "";
    final String shortText =
    text.length > 180 ? text.substring(0, 180) : text;

    return _card(
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("About Company",
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),

          Text(showFullAbout ? text : shortText),

          if (text.length > 180)
            TextButton(
              onPressed: () =>
                  setState(() => showFullAbout = !showFullAbout),
              child: Text(showFullAbout ? "See Less" : "See More"),
            ),
        ],
      ),
    );
  }

  // ================= BULLET =================

  Widget _bulletCard(String title, List? items) {
    if (items == null || items.isEmpty) return const SizedBox();

    return _card(
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style: const TextStyle(
                  fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),

          ...items.map((e) => Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.circle, size: 6),
                const SizedBox(width: 8),
                Expanded(child: Text(e.toString())),
              ],
            ),
          )),
        ],
      ),
    );
  }

  // ================= REGISTRAR / OTHERS =================

  Widget _registrarCard() {
    final r = asMap(widget.ipo["registrar"]);
    if (r.isEmpty) return const SizedBox();

    return _infoCard("Registrar", [
      r["name"],
      "Phone : ${r["phone"]}",
      "Email : ${r["email"]}",
      "Website : ${r["website"]}",
    ]);
  }

  Widget _leadManagersCard() {
    final List list = widget.ipo["leadManagers"] ?? [];
    if (list.isEmpty) return const SizedBox();
    return _infoCard("Lead Manager(s)", list);
  }

  Widget _companyAddressCard() {
    final a = asMap(widget.ipo["companyAddress"]);
    if (a.isEmpty) return const SizedBox();

    return _infoCard("Company Address", [
      a["company"],
      a["address"],
      "Phone : ${a["phone"]}",
      "Email : ${a["email"]}",
      "Website : ${a["website"]}",
    ]);
  }

  // ================= COMMON =================

  Widget _card(Widget child) => Card(
    margin: const EdgeInsets.all(12),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    child: Padding(padding: const EdgeInsets.all(14), child: child),
  );

  Widget _infoTile(String title, String value) => Container(
    margin: const EdgeInsets.all(6),
    padding: const EdgeInsets.all(10),
    decoration: BoxDecoration(
      border: Border.all(color: Colors.grey.shade300),
      borderRadius: BorderRadius.circular(10),
    ),
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(title, style: const TextStyle(fontSize: 12)),
        const SizedBox(height: 6),
        Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
      ],
    ),
  );

  Widget _pill(String text) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
    decoration: BoxDecoration(
        color: Colors.blue, borderRadius: BorderRadius.circular(20)),
    child: Text(text, style: const TextStyle(color: Colors.white)),
  );

  Widget _statusPill(String? status) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
    decoration: BoxDecoration(
        color: status == "Listed"
            ? Colors.green.shade100
            : Colors.blue.shade100,
        borderRadius: BorderRadius.circular(20)),
    child: Text(status ?? ""),
  );

  Widget _tableCard(
      String title,
      List<String> headers,
      List<List<String>> rows,
      ) {
    return _card(
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),

          Table(
            border: TableBorder.all(color: Colors.grey.shade300),
            columnWidths: const {
              0: FlexColumnWidth(1.4), // category wider
            },
            children: [
              // HEADER
              TableRow(
                children: headers.map((h) {
                  return Padding(
                    padding: const EdgeInsets.all(8),
                    child: Text(
                      h,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  );
                }).toList(),
              ),

              // ROWS
              ...rows.map((row) {
                return TableRow(
                  children: List.generate(row.length, (index) {
                    final cell = row[index];
                    final isCategoryColumn = index == 0;

                    return Padding(
                      padding: const EdgeInsets.all(8),
                      child: Text(
                        isCategoryColumn
                            ? formatCategory(cell)
                            : cell,
                      ),
                    );
                  }),
                );
              }),
            ],
          ),
        ],
      ),
    );
  }
  String formatCategory(String text) {
    // Move bracket content to next line safely
    final match = RegExp(r'^(.*?)(\s*\(.*\))$').firstMatch(text);

    if (match != null) {
      return "${match.group(1)!.trim()}\n${match.group(2)!.trim()}";
    }

    return text;
  }


  Widget _infoCard(String title, List lines) => _card(
    Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title,
            style:
            const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        ...lines.map((e) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 2),
          child: Text(e.toString()),
        )),
      ],
    ),
  );
}
