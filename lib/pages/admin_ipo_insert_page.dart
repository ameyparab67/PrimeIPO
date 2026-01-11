import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';


/// ================= MODELS =================
class ReservationRow {
  final TextEditingController category = TextEditingController();
  final TextEditingController percentage = TextEditingController();
  final TextEditingController shares = TextEditingController();
}
class SubscriptionRow {
  final TextEditingController category = TextEditingController();
  final TextEditingController offered = TextEditingController();
  final TextEditingController applied = TextEditingController();
  final TextEditingController times = TextEditingController();
}
class ApplicationRow {
  final TextEditingController category = TextEditingController();
  final TextEditingController reserved = TextEditingController();
  final TextEditingController applied = TextEditingController();
  final TextEditingController times = TextEditingController();
}
class DemandRow {
  final TextEditingController category = TextEditingController();
  final TextEditingController offered = TextEditingController();
  final TextEditingController demand = TextEditingController();
  final TextEditingController times = TextEditingController();
}
class DayWiseSubscriptionRow {
  final TextEditingController dateTime = TextEditingController();
  final TextEditingController qib = TextEditingController();

  final TextEditingController niiTotal = TextEditingController(); // ✅ FIX
  final TextEditingController bnii = TextEditingController();
  final TextEditingController snii = TextEditingController();

  final TextEditingController retail = TextEditingController();
  final TextEditingController total = TextEditingController();
}

class LotDistributionRow {
  final TextEditingController category = TextEditingController();
  final TextEditingController lots = TextEditingController();
  final TextEditingController qty = TextEditingController();
  final TextEditingController amount = TextEditingController();
  final TextEditingController reserved = TextEditingController();
}

class PeerValuationRow {
  final TextEditingController company = TextEditingController();
  final TextEditingController pe = TextEditingController();
  final TextEditingController cmp = TextEditingController();
  final TextEditingController faceValue = TextEditingController();
}

class PeerFinancialRow {
  final TextEditingController nav = TextEditingController();
  final TextEditingController ronw = TextEditingController();
  final TextEditingController eps = TextEditingController();
}



class KpiRow {
  final TextEditingController period = TextEditingController();
  final TextEditingController roe = TextEditingController();
  final TextEditingController roce = TextEditingController();
  final TextEditingController ronw = TextEditingController();
  final TextEditingController eps = TextEditingController();
  final TextEditingController pePreIpo = TextEditingController();
  final TextEditingController pePostIpo = TextEditingController();
}


class FinancialRow {
  final TextEditingController period = TextEditingController();
  final TextEditingController assets = TextEditingController();
  final TextEditingController revenue = TextEditingController();
  final TextEditingController profitAfterTax = TextEditingController();
  final TextEditingController netWorth = TextEditingController();
  final TextEditingController reserves = TextEditingController();
  final TextEditingController borrowings = TextEditingController();
}
class LeadManagerRow {
  final TextEditingController name = TextEditingController();
}

class CompanyAddress {
  final TextEditingController company = TextEditingController();
  final TextEditingController address = TextEditingController();
  final TextEditingController phone = TextEditingController();
  final TextEditingController email = TextEditingController();
  final TextEditingController website = TextEditingController();
}

class AdminIPOInsertPage extends StatefulWidget {
  final String? editId;
  final Map<String, dynamic>? editData;
  final int startTab;
  const AdminIPOInsertPage({
    super.key,
    this.editId,
    this.editData,
    this.startTab = 0,
  });

  // const AdminIPOInsertPage({super.key});

  @override
  State<AdminIPOInsertPage> createState() => _AdminIPOInsertPageState();
}

class _AdminIPOInsertPageState extends State<AdminIPOInsertPage>
    with SingleTickerProviderStateMixin {
  late TabController tabController;
  late DatabaseReference dbRef;
  late Stream<DatabaseEvent> ipoStream;

  void calculateApplicationTimes(ApplicationRow a) {
    final reserved = int.tryParse(a.reserved.text) ?? 0;
    final applied = int.tryParse(a.applied.text) ?? 0;

    if (reserved == 0) {
      a.times.text = "0";
    } else {
      a.times.text = (applied / reserved).toStringAsFixed(2);
    }
  }

  void calculateTimes(SubscriptionRow s) {
    final offered = int.tryParse(s.offered.text) ?? 0;
    final applied = int.tryParse(s.applied.text) ?? 0;

    if (offered == 0) {
      s.times.text = "0";
    } else {
      s.times.text = (applied / offered).toStringAsFixed(2);
    }
  }
  void calculateDemandTimes(DemandRow d) {
    final offered = double.tryParse(d.offered.text) ?? 0;
    final demand = double.tryParse(d.demand.text) ?? 0;

    if (offered == 0) {
      d.times.text = "-";
    } else {
      d.times.text = (demand / offered).toStringAsFixed(2);
    }
  }

  String _nowFormatted() {
    final now = DateTime.now();

    return
      "${now.day.toString().padLeft(2, '0')}-"
          "${now.month.toString().padLeft(2, '0')}-"
          "${now.year} "
          "${now.hour.toString().padLeft(2, '0')}:"
          "${now.minute.toString().padLeft(2, '0')}";
  }
  void syncPeerFinancialWithValuation() {
    // Ensure same length
    while (peerFinancialList.length < peerValuationList.length) {
      peerFinancialList.add(PeerFinancialRow());
    }

    while (peerFinancialList.length > peerValuationList.length) {
      peerFinancialList.removeLast();
    }
  }


  // 👇 ADD HERE (below saveIPO or above it – both OK)

  Future<void> updateIPO(String ipoId, Map<String, dynamic> ipoJson) async {
    await dbRef.child(ipoId).update(ipoJson);

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("IPO Updated Successfully")),
    );
    Navigator.pop(context);
  }

  // ================= BASIC INFO =================
  final companyLogoUrl = TextEditingController();
  final companyName = TextEditingController();
  String? issueType;

  String? listingAt;
  String? ipoStatus;
  String? ipoType;

  final TotalissueSize = TextEditingController();
  final ReservedForMarketMaker = TextEditingController();
  final NetIssueSize = TextEditingController();
  final FreshIssue = TextEditingController();
  final OfferForSale = TextEditingController();
  final FaceValue = TextEditingController();
  final PromoterHoldingPreIPO = TextEditingController();
  final PromoterHoldingPostIPO = TextEditingController();
  final listedPrice = TextEditingController();
  final listingGainPercent = TextEditingController();
  final CurrentGMP = TextEditingController();
  final Industry = TextEditingController();
  final BSECODE = TextEditingController();
  final NSECODE = TextEditingController();

  // ================= PRICING =================
  final priceBand = TextEditingController();
  final lotSize = TextEditingController();

  // ================= DATES =================
  final offerStart = TextEditingController();
  final offerEnd = TextEditingController();
  final allotment = TextEditingController();
  final listingDate = TextEditingController();

  // ================= ABOUT =================
  final aboutCompany = TextEditingController();
  final disclaimer = TextEditingController();

  // ================= STRENGTH & RISK =================
  List<TextEditingController> strengths = [TextEditingController()];
  List<TextEditingController> risks = [TextEditingController()];

  // ================= IPO RESERVATION =================
  // List<ReservationRow> reservationList = [ReservationRow()];

  List<ReservationRow> reservationList = [
    ReservationRow()..category.text = "Anchor",
    ReservationRow()..category.text = "QIB",
    ReservationRow()..category.text = "HNI",
    ReservationRow()..category.text = "Retail",
    ReservationRow()..category.text = "Total",
  ];

  // ================= SUBSCRIPTION (DYNAMIC) =================
  List<SubscriptionRow> subscriptionList = [
    SubscriptionRow()..category.text = "QIB",
    SubscriptionRow()..category.text = "NIB",
    SubscriptionRow()..category.text = "Retail",
    SubscriptionRow()..category.text = "HNIs (10L+)",
    SubscriptionRow()..category.text = "HNIs (2–10L)",
    SubscriptionRow()..category.text = "Total",
  ];
  final List<String> fixedSubscriptionCategories = [
    "QIB",
    "NIB",
    "Retail",
    "HNIs (10L+)",
    "HNIs (2–10L)",
    "Total",
  ];
  // ================= application wise breakup =================

  final List<String> fixedApplicationCategories = [
    "Retail",
    "HNIs (10L+)",
    "HNIs (2–10L)",
    "Total",
  ];
  List<ApplicationRow> applicationList = [
    ApplicationRow()..category.text = "Retail",
    ApplicationRow()..category.text = "HNIs (10L+)",
    ApplicationRow()..category.text = "HNIs (2–10L)",
    ApplicationRow()..category.text = "Total",
  ];

  // ================= Subscription In Demand =================

  final List<String> fixedDemandCategories = [
    "QIBs",
    "Retail",
    "HNIs 2+",
    "HNIs 10+",
    "Others",
    "Total",
  ];

  List<DemandRow> demandList = [
    DemandRow()..category.text = "QIBs",
    DemandRow()..category.text = "Retail",
    DemandRow()..category.text = "HNIs 2+",
    DemandRow()..category.text = "HNIs 10+",
    DemandRow()..category.text = "Others",
    DemandRow()..category.text = "Total",
  ];
// ================= DayWisesubslist =================
  List<DayWiseSubscriptionRow> dayWiseList  = [
    DayWiseSubscriptionRow(),
  ];

  // ================= LOT DISTRIBUTION =================
  List<LotDistributionRow> lotDistributionList = [
    LotDistributionRow()..category.text = "RETAIL",
    LotDistributionRow()..category.text = "sHNI",
    LotDistributionRow()..category.text = "bHNI",
  ];

// ================= PEER COMPARISON =================
  List<PeerValuationRow> peerValuationList = [PeerValuationRow()];
  List<PeerFinancialRow> peerFinancialList = [PeerFinancialRow()];

  // ================= KPI =================
  List<KpiRow> kpiList = [KpiRow()];

  // ================= FINANCIALS (DYNAMIC) =================
  List<FinancialRow> financialList = [FinancialRow()];

  // ================= REGISTRAR =================
  final registrarName = TextEditingController();
  final registrarPhone = TextEditingController();
  final registrarEmail = TextEditingController();
  final registrarWebsite = TextEditingController();

// ================= LEAD MANAGERS =================
  List<LeadManagerRow> leadManagers = [LeadManagerRow()];

// ================= COMPANY ADDRESS =================
  final CompanyAddress companyAddress = CompanyAddress();


  // void initState() {
  //   super.initState();
  //   tabController = TabController(length: , vsync: this);
  // }
  @override
  void initState() {
    super.initState();

    tabController = TabController(length: 16, vsync: this,initialIndex: widget.startTab,);

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) throw Exception("User not logged in");

    dbRef = FirebaseDatabase.instanceFor(
      app: Firebase.app(),
      databaseURL: "https://primeipo-default-rtdb.firebaseio.com",
    ).ref("users/${user.uid}/IPO");

    // ✅ SINGLE STREAM (fixes error)
    ipoStream = dbRef.onValue;

    if (widget.editData != null) {
      fillFormForEdit(widget.editData!);
      // ✅ MOVE TO BASIC TAB AFTER UI LOAD
      WidgetsBinding.instance.addPostFrameCallback((_) {
        tabController.animateTo(1); // 0 = IPO List, 1 = Basic
      });
    }
  }

  void fillFormForEdit(Map<String, dynamic> ipo) {
    // ===== TOP LEVEL =====
    companyName.text = ipo["companyName"] ?? "";
    companyLogoUrl.text = ipo["logoUrl"] ?? "";
    ipoStatus = ipo["ipoStatus"];
    ipoType = ipo["ipoType"];
    CurrentGMP.text = ipo["currentGMP"] ?? "";
    Industry.text = ipo["Industry"] ?? "";
    BSECODE.text = ipo["BSECODE"] ?? "";
    NSECODE.text = ipo["NSECODE"] ?? "";

    // ===== BASIC INFO =====
    final basic = ipo["basicInfo"];
    if (basic != null) {
      issueType = basic["issueType"];
      listingAt = basic["listingAt"];
      TotalissueSize.text = basic["totalIssueSize"] ?? "";
      ReservedForMarketMaker.text = basic["reservedForMarketMaker"] ?? "";
      NetIssueSize.text = basic["netIssueSize"] ?? "";
      FreshIssue.text = basic["freshIssue"] ?? "";
      OfferForSale.text = basic["offerForSale"] ?? "";
      FaceValue.text = basic["faceValue"] ?? "";
      PromoterHoldingPreIPO.text = basic["promoterHoldingPreIPO"] ?? "";
      PromoterHoldingPostIPO.text = basic["promoterHoldingPostIPO"] ?? "";

      final listed = basic["listedInfo"];
      if (listed != null) {
        listedPrice.text = listed["listedPrice"]?.toString() ?? "";
        listingGainPercent.text =
            listed["listingGainPercent"]?.toString() ?? "";
      }
    }

    // ===== PRICING =====
    final pricing = ipo["pricing"];
    if (pricing != null) {
      priceBand.text = pricing["priceBand"] ?? "";
      lotSize.text = pricing["lotSize"]?.toString() ?? "";
    }

    // ===== DATES =====
    final dates = ipo["dates"];
    if (dates != null) {
      offerStart.text = dates["offerStart"] ?? "";
      offerEnd.text = dates["offerEnd"] ?? "";
      allotment.text = dates["allotment"] ?? "";
      listingDate.text = dates["listing"] ?? "";
    }

    // ===== ABOUT =====
    aboutCompany.text = ipo["aboutCompany"] ?? "";
    disclaimer.text = ipo["disclaimer"] ?? "";

    // ===== STRENGTHS =====
    strengths.clear();
    for (var s in (ipo["strengths"] ?? [])) {
      strengths.add(TextEditingController(text: s));
    }
    if (strengths.isEmpty) strengths.add(TextEditingController());

    // ===== RISKS =====
    risks.clear();
    for (var r in (ipo["risks"] ?? [])) {
      risks.add(TextEditingController(text: r));
    }
    if (risks.isEmpty) risks.add(TextEditingController());

    // ===== RESERVATION (FIXED + EXTRA) =====
    reservationList.clear();

    const fixedCategories = ["Anchor", "QIB", "HNI", "Retail", "Total"];

// 1️⃣ Create fixed rows first
    for (final cat in fixedCategories) {
      final row = ReservationRow();
      row.category.text = cat;
      reservationList.add(row);
    }

// 2️⃣ Fill values from Firebase
    for (var r in (ipo["reservation"] ?? [])) {
      final category = r["category"];

      final match = reservationList.firstWhere(
            (e) => e.category.text == category,
        orElse: () {
          final extra = ReservationRow();
          extra.category.text = category ?? "";
          reservationList.add(extra);
          return extra;
        },
      );

      match.percentage.text =
      r["percentage"] != null ? r["percentage"].toString() : "";

      match.shares.text =
      r["shares"] != null ? r["shares"].toString() : "";
    }

// ===== SUBSCRIPTION =====
    subscriptionList.clear();

// ================= SUBSCRIPTION (DYNAMIC DATA) =================
    subscriptionList.clear();

    final Map<String, dynamic> subs =
    Map<String, dynamic>.from(ipo["subscriptionDetail"] ?? {});

// 1️⃣ ADD FIXED CATEGORIES FIRST
    for (final cat in fixedSubscriptionCategories) {
      final row = SubscriptionRow();
      row.category.text = cat;

      if (subs.containsKey(cat)) {
        row.offered.text = subs[cat]["offered"]?.toString() ?? "";
        row.applied.text = subs[cat]["applied"]?.toString() ?? "";
        calculateTimes(row); // 🔥 IMPORTANT
      }

      subscriptionList.add(row);
    }

// 2️⃣ ADD CUSTOM (NON-FIXED) CATEGORIES
    subs.forEach((key, value) {
      if (!fixedSubscriptionCategories.contains(key)) {
        final row = SubscriptionRow();
        row.category.text = key;
        row.offered.text = value["offered"]?.toString() ?? "";
        row.applied.text = value["applied"]?.toString() ?? "";
        calculateTimes(row); // 🔥 IMPORTANT
        subscriptionList.add(row);
      }
    });

    // ===== applicationWisebreakup =====
    applicationList.clear();

    final appList = ipo["applicationWise"] ?? [];

// 1️⃣ FIXED FIRST
    for (final cat in fixedApplicationCategories) {
      final row = ApplicationRow();
      row.category.text = cat;

      final match = appList.firstWhere(
            (e) => e["category"] == cat,
        orElse: () => null,
      );

      if (match != null) {
        row.reserved.text = match["reserved"]?.toString() ?? "";
        row.applied.text = match["applied"]?.toString() ?? "";
        calculateApplicationTimes(row);
      }

      applicationList.add(row);
    }

// 2️⃣ CUSTOM
    for (var a in appList) {
      if (!fixedApplicationCategories.contains(a["category"])) {
        final row = ApplicationRow();
        row.category.text = a["category"] ?? "";
        row.reserved.text = a["reserved"]?.toString() ?? "";
        row.applied.text = a["applied"]?.toString() ?? "";
        calculateApplicationTimes(row);
        applicationList.add(row);
      }
    }

    // ===== SUBSCRIPTION DEMAND =====
    demandList.clear();

    final demandData = ipo["subscriptionDemand"] ?? [];

// 1️⃣ FIXED FIRST
    for (final cat in fixedDemandCategories) {
      final row = DemandRow();
      row.category.text = cat;

      final match = demandData.firstWhere(
            (e) => e["category"] == cat,
        orElse: () => null,
      );

      if (match != null) {
        row.offered.text = match["offered"]?.toString() ?? "";
        row.demand.text = match["demand"]?.toString() ?? "";
        calculateDemandTimes(row);
      }

      demandList.add(row);
    }

// 2️⃣ CUSTOM
    for (var d in demandData) {
      if (!fixedDemandCategories.contains(d["category"])) {
        final row = DemandRow();
        row.category.text = d["category"] ?? "";
        row.offered.text = d["offered"]?.toString() ?? "";
        row.demand.text = d["demand"]?.toString() ?? "";
        calculateDemandTimes(row);
        demandList.add(row);
      }
    }

    // ===== DAY WISE SUBSCRIPTION =====
    dayWiseList.clear();

    for (var d in (ipo["dayWiseSubscription"] ?? [])) {
      final row = DayWiseSubscriptionRow();
      row.dateTime.text = d["dateTime"] ?? "";
      row.qib.text = d["qib"] ?? "";
      row.niiTotal.text = d["niiTotal"] ?? "";
      row.bnii.text = d["bnii"] ?? "";
      row.snii.text = d["snii"] ?? "";
      row.retail.text = d["retail"] ?? "";
      row.total.text = d["total"] ?? "";
      dayWiseList.add(row);
    }

    if (dayWiseList.isEmpty) {
      dayWiseList.add(DayWiseSubscriptionRow());
    }

    // ===== LOT DISTRIBUTION =====
    lotDistributionList.clear();
    for (var l in (ipo["lotDistribution"] ?? [])) {
      final row = LotDistributionRow();
      row.category.text = l["category"] ?? "";
      row.lots.text = l["lots"] ?? "";
      row.qty.text = l["qty"] ?? "";
      row.amount.text = l["amount"] ?? "";
      row.reserved.text = l["reserved"] ?? "";
      lotDistributionList.add(row);
    }
    if (lotDistributionList.isEmpty) lotDistributionList.add(LotDistributionRow());

// ===== PEER VALUATION =====
    peerValuationList.clear();
    for (var p in (ipo["peerValuation"] ?? [])) {
      final row = PeerValuationRow();
      row.company.text = p["company"] ?? "";
      row.pe.text = p["pe"] ?? "";
      row.cmp.text = p["cmp"] ?? "";
      row.faceValue.text = p["faceValue"] ?? "";
      peerValuationList.add(row);
    }
    if (peerValuationList.isEmpty) peerValuationList.add(PeerValuationRow());

// ===== PEER FINANCIAL =====
    peerFinancialList.clear();
    for (var p in (ipo["peerFinancial"] ?? [])) {
      final row = PeerFinancialRow();
      row.nav.text = p["nav"] ?? "";
      row.ronw.text = p["ronw"] ?? "";
      row.eps.text = p["eps"] ?? "";
      peerFinancialList.add(row);
    }

    syncPeerFinancialWithValuation();

    if (peerFinancialList.isEmpty) peerFinancialList.add(PeerFinancialRow());

    // ===== KPI =====
    kpiList.clear();
    for (var k in (ipo["kpi"] ?? [])) {
      final row = KpiRow();
      row.period.text = k["period"] ?? "";
      row.roe.text = k["roe"] ?? "";
      row.roce.text = k["roce"] ?? "";
      row.ronw.text = k["ronw"] ?? "";
      row.eps.text = k["eps"] ?? "";
      row.pePreIpo.text = k["pePreIpo"] ?? "";
      row.pePostIpo.text = k["pePostIpo"] ?? "";
      kpiList.add(row);
    }
    if (kpiList.isEmpty) kpiList.add(KpiRow());

    // ===== FINANCIALS =====
    financialList.clear();
    for (var f in (ipo["financials"] ?? [])) {
      final row = FinancialRow();
      row.period.text = f["period"] ?? "";
      row.assets.text = f["assets"] ?? "";
      row.revenue.text = f["revenue"] ?? "";
      row.profitAfterTax.text = f["profitAfterTax"] ?? "";
      row.netWorth.text = f["netWorth"] ?? "";
      row.reserves.text = f["reserves"] ?? "";
      row.borrowings.text = f["borrowings"] ?? "";
      financialList.add(row);
    }
    if (financialList.isEmpty) financialList.add(FinancialRow());

    // ===== REGISTRAR =====
    final registrar = ipo["registrar"];
    if (registrar != null) {
      registrarName.text = registrar["name"] ?? "";
      registrarPhone.text = registrar["phone"] ?? "";
      registrarEmail.text = registrar["email"] ?? "";
      registrarWebsite.text = registrar["website"] ?? "";
    }

    // ===== LEAD MANAGERS =====
    leadManagers.clear();
    for (var m in (ipo["leadManagers"] ?? [])) {
      leadManagers.add(LeadManagerRow()..name.text = m);
    }
    if (leadManagers.isEmpty) leadManagers.add(LeadManagerRow());

    // ===== COMPANY ADDRESS =====
    final addr = ipo["companyAddress"];
    if (addr != null) {
      companyAddress.company.text = addr["company"] ?? "";
      companyAddress.address.text = addr["address"] ?? "";
      companyAddress.phone.text = addr["phone"] ?? "";
      companyAddress.email.text = addr["email"] ?? "";
      companyAddress.website.text = addr["website"] ?? "";
    }

    setState(() {});
  }

  Map<String, dynamic> buildIpoJson() {
    return {
      "companyName": companyName.text.trim(),
      "logoUrl": companyLogoUrl.text.trim(),
      "ipoStatus": ipoStatus,
      "ipoType": ipoType,
      "currentGMP": CurrentGMP.text.trim(),
      "Industry": Industry.text.trim(),
      "BSECODE": BSECODE.text.trim(),
      "NSECODE": NSECODE.text.trim(),

      "basicInfo": {
        "issueType": issueType,
        "listingAt": listingAt,
        "totalIssueSize": TotalissueSize.text,
        "reservedForMarketMaker": ReservedForMarketMaker.text,
        "netIssueSize": NetIssueSize.text,
        "freshIssue": FreshIssue.text,
        "offerForSale": OfferForSale.text,
        "faceValue": FaceValue.text,
        "promoterHoldingPreIPO": PromoterHoldingPreIPO.text,
        "promoterHoldingPostIPO": PromoterHoldingPostIPO.text,
        "listedInfo": ipoStatus == "Listed"
            ? {
          "listedPrice": double.tryParse(listedPrice.text) ?? 0,
          "listingGainPercent":
          double.tryParse(listingGainPercent.text) ?? 0,
        }
            : null,
      },

      "pricing": {
        "priceBand": priceBand.text,
        "lotSize": lotSize.text ?? 0,
      },

      "dates": {
        "offerStart": offerStart.text,
        "offerEnd": offerEnd.text,
        "allotment": allotment.text,
        "listing": listingDate.text,
      },

      "aboutCompany": aboutCompany.text,
      "disclaimer": disclaimer.text,

      "strengths": strengths
          .map((e) => e.text)
          .where((e) => e.isNotEmpty)
          .toList(),

      "risks": risks
          .map((e) => e.text)
          .where((e) => e.isNotEmpty)
          .toList(),

      "reservation": reservationList.map((r) => {
        "category": r.category.text,
        "percentage": r.percentage.text ?? 0,
        "shares": int.tryParse(r.shares.text) ?? 0,
      }).toList(),

      "subscriptionDetail": {
        for (var s in subscriptionList)
          s.category.text: {
            "offered": int.tryParse(s.offered.text) ?? 0,
            "applied": int.tryParse(s.applied.text) ?? 0,
            "times": double.tryParse(s.times.text) ?? 0,
          }
      },

      "applicationWise": applicationList.map((a) => {
        "category": a.category.text,
        "reserved": int.tryParse(a.reserved.text) ?? 0,
        "applied": int.tryParse(a.applied.text) ?? 0,
        "times": double.tryParse(a.times.text) ?? 0,
      }).toList(),

      "subscriptionDemand": demandList.map((d) => {
        "category": d.category.text,
        "offered": double.tryParse(d.offered.text) ?? 0,
        "demand": double.tryParse(d.demand.text) ?? 0,
        "times": double.tryParse(d.times.text) ?? 0,
      }).toList(),

      "dayWiseSubscription": dayWiseList.map((d) => {
        "dateTime": d.dateTime.text,
        "qib": d.qib.text,
        "niiTotal": d.niiTotal.text,
        "bnii": d.bnii.text,
        "snii": d.snii.text,
        "retail": d.retail.text,
        "total": d.total.text,
      }).toList(),

      "lotDistribution": lotDistributionList.map((l) => {
        "category": l.category.text,
        "lots": l.lots.text,
        "qty": l.qty.text,
        "amount": l.amount.text,
        "reserved": l.reserved.text,
      }).toList(),

      "peerValuation": peerValuationList.map((p) => {
        "company": p.company.text,
        "pe": p.pe.text,
        "cmp": p.cmp.text,
        "faceValue": p.faceValue.text,
      }).toList(),

      "peerFinancial": peerFinancialList.asMap().entries.map((entry) {
        final index = entry.key;
        final f = entry.value;

        return {
          "company": peerValuationList[index].company.text,
          "nav": f.nav.text,
          "ronw": f.ronw.text,
          "eps": f.eps.text,
        };
      }).toList(),


      "kpi": kpiList.map((k) => {
        "period": k.period.text,
        "roe": k.roe.text,
        "roce": k.roce.text,
        "ronw": k.ronw.text,
        "eps": k.eps.text,
        "pePreIpo": k.pePreIpo.text,
        "pePostIpo": k.pePostIpo.text,
      }).toList(),

      "financials": financialList.map((f) => {
        "period": f.period.text,
        "assets": f.assets.text,
        "revenue": f.revenue.text,
        "profitAfterTax": f.profitAfterTax.text,
        "netWorth": f.netWorth.text,
        "reserves": f.reserves.text,
        "borrowings": f.borrowings.text,
      }).toList(),

      "registrar": {
        "name": registrarName.text,
        "phone": registrarPhone.text,
        "email": registrarEmail.text,
        "website": registrarWebsite.text,
      },

      "leadManagers": leadManagers
          .map((m) => m.name.text)
          .where((e) => e.isNotEmpty)
          .toList(),

      "companyAddress": {
        "company": companyAddress.company.text,
        "address": companyAddress.address.text,
        "phone": companyAddress.phone.text,
        "email": companyAddress.email.text,
        "website": companyAddress.website.text,
      },

      "updatedAt": DateTime.now().toIso8601String(),
    };
  }




  // ================= SAVE IPO =================
  Future<void> saveIPO() async {
    final ipoId = "ipo_${DateTime.now().millisecondsSinceEpoch}";

    final ipoJson = {
      // 🔹 TOP LEVEL (easy list & search)
      "companyName": companyName.text.trim(),
      "logoUrl": companyLogoUrl.text.trim(),
      "ipoStatus": ipoStatus,
      "ipoType": ipoType,
      "currentGMP": CurrentGMP.text.trim(),
      "Industry": Industry.text.trim(),
      "BSECODE": BSECODE.text.trim(),
      "NSECODE": NSECODE.text.trim(),

      // 🔹 BASIC INFO
      "basicInfo": {
        "issueType": issueType,
        "listingAt": listingAt,
        "totalIssueSize": TotalissueSize.text,
        "reservedForMarketMaker": ReservedForMarketMaker.text,
        "netIssueSize": NetIssueSize.text,
        "freshIssue": FreshIssue.text,
        "offerForSale": OfferForSale.text,
        "faceValue": FaceValue.text,
        "promoterHoldingPreIPO": PromoterHoldingPreIPO.text,
        "promoterHoldingPostIPO": PromoterHoldingPostIPO.text,
        "listedInfo": ipoStatus == "Listed"
            ? {
          "listedPrice": double.tryParse(listedPrice.text) ?? 0,
          "listingGainPercent":
          double.tryParse(listingGainPercent.text) ?? 0,
        }
            : null,
      },

      // 🔹 PRICING
      "pricing": {
        "priceBand": priceBand.text,
        "lotSize": lotSize.text ?? 0,
      },

      // 🔹 DATES
      "dates": {
        "offerStart": offerStart.text,
        "offerEnd": offerEnd.text,
        "allotment": allotment.text,
        "listing": listingDate.text,
      },

      // 🔹 ABOUT
      "aboutCompany": aboutCompany.text,
      "disclaimer": disclaimer.text,

      // 🔹 STRENGTHS & RISKS
      "strengths": strengths
          .map((e) => e.text)
          .where((e) => e.isNotEmpty)
          .toList(),

      "risks": risks
          .map((e) => e.text)
          .where((e) => e.isNotEmpty)
          .toList(),

      // 🔹 RESERVATION
      "reservation": reservationList.map((r) => {
        "category": r.category.text,
        "percentage": r.percentage.text ?? 0,
        "shares": int.tryParse(r.shares.text) ?? 0,
      }).toList(),

      // 🔹 subscriptionDetail
      "subscriptionDetail": {
        for (var s in subscriptionList)
          s.category.text: {
            "offered": int.tryParse(s.offered.text) ?? 0,
            "applied": int.tryParse(s.applied.text) ?? 0,
            "times": double.tryParse(s.times.text) ?? 0,
          }
      },
      // 🔹 applicationWiseBreakup
      "applicationWise": applicationList.map((a) => {
        "category": a.category.text,
        "reserved": int.tryParse(a.reserved.text) ?? 0,
        "applied": int.tryParse(a.applied.text) ?? 0,
        "times": double.tryParse(a.times.text) ?? 0,
      }).toList(),

      // 🔹 subscriptionInDemand
      "subscriptionDemand": demandList.map((d) => {
        "category": d.category.text,
        "offered": double.tryParse(d.offered.text) ?? 0,
        "demand": double.tryParse(d.demand.text) ?? 0,
        "times": double.tryParse(d.times.text) ?? 0,
      }).toList(),

      // 🔹 DayWiseSubscription
      "dayWiseSubscription": dayWiseList.map((d) => {
        "dateTime": d.dateTime.text,
        "qib": d.qib.text,
        "niiTotal": d.niiTotal.text,
        "bnii": d.bnii.text,
        "snii": d.snii.text,
        "retail": d.retail.text,
        "total": d.total.text,
      }).toList(),



      // 🔹 KPI
      "kpi": kpiList.map((k) => {
        "period": k.period.text,
        "roe": k.roe.text,
        "roce": k.roce.text,
        "ronw": k.ronw.text,
        "eps": k.eps.text,
        "pePreIpo": k.pePreIpo.text,
        "pePostIpo": k.pePostIpo.text,
      }).toList(),

      // 🔹 FINANCIALS
      "financials": financialList.map((f) => {
        "period": f.period.text,
        "assets": f.assets.text,
        "revenue": f.revenue.text,
        "profitAfterTax": f.profitAfterTax.text,
        "netWorth": f.netWorth.text,
        "reserves": f.reserves.text,
        "borrowings": f.borrowings.text,
      }).toList(),

      // 🔹 REGISTRAR
      "registrar": {
        "name": registrarName.text,
        "phone": registrarPhone.text,
        "email": registrarEmail.text,
        "website": registrarWebsite.text,
      },

      // 🔹 LEAD MANAGERS
      "leadManagers": leadManagers
          .map((m) => m.name.text)
          .where((e) => e.isNotEmpty)
          .toList(),

      // 🔹 COMPANY ADDRESS
      "companyAddress": {
        "company": companyAddress.company.text,
        "address": companyAddress.address.text,
        "phone": companyAddress.phone.text,
        "email": companyAddress.email.text,
        "website": companyAddress.website.text,
      },

      "createdAt": DateTime.now().toIso8601String(),
    };


    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      throw Exception("User not logged in");
    }

    await dbRef.push().set({
      ...ipoJson,
      "createdAt": DateTime.now().toIso8601String(),
    });
    // await dbRef.child(ipoId).set(ipoJson);

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("IPO Saved Successfully")),
    );
    Navigator.pop(context);
  }

  // ================= UI =================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Admin IPO Insert",
          style: TextStyle(color: Colors.white),
        ),
        backgroundColor: const Color(0xFF0B3C91), // Prime IPO Blue
        iconTheme: const IconThemeData(color: Colors.white),

        bottom: TabBar(
          controller: tabController,
          isScrollable: true,

          // ✅ TEXT COLORS
          labelColor: Colors.white, // selected tab
          unselectedLabelColor: Colors.white70, // unselected tab

          // ✅ INDICATOR COLOR
          indicatorColor: Colors.white,
          indicatorWeight: 3,

          // ✅ OPTIONAL: FONT STYLE
          labelStyle: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 14,
          ),
          unselectedLabelStyle: const TextStyle(
            fontWeight: FontWeight.w500,
            fontSize: 13,
          ),

          tabs: const [
            Tab(text: "IPO List"),
            Tab(text: "Basic"),
            Tab(text: "Dates"),
            Tab(text: "Strength & Risk"),
            Tab(text: "Reservation"),
            Tab(text: "Subscription"),
            Tab(text: "Application wise Breakup"),
            Tab(text: "Subscription In Demand"),
            Tab(text: "Day-wise Subscription"),
            Tab(text: "Lot Distribution"),
            Tab(text: "Peer Valuation"),
            Tab(text: "Peer Financial"),
            Tab(text: "KPI"),
            Tab(text: "Financials"),
            Tab(text: "Registrar"),
            Tab(text: "Lead & Address"),
          ],
        ),
      ),

      body: TabBarView(
        controller: tabController,
        children: [
          ipoListTab(),
          basicTab(),
          dateTab(),
          strengthTab(),
          reservationTab(),
          subscriptionTab(),
          applicationTab(),
          subscriptionDemandTab(),
          dayWiseSubscriptionTab(),
          lotDistributionTab(),
          peerValuationTab(),
          peerFinancialTab(),
          kpiTab(),
          financialTab(),
          registrarTab(),
          leadAndAddressTab(),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          if (widget.editId == null) {
            saveIPO(); // ➕ New IPO
          } else {
            updateIPO(widget.editId!, buildIpoJson()); // ✏️ Update IPO
          }
        },
        icon: const Icon(Icons.save),
        label: Text(widget.editId == null ? "Save IPO" : "Update IPO"),
      ),
    );
  }

  // ================= TABS =================

  Widget basicTab() => tabList([
    field(companyName, "Company Name"),
    field(companyLogoUrl, "Company Logo URL"),

    Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: DropdownButtonFormField<String>(
        value: ipoStatus,
        hint: const Text("Select IPO Status"),
        items: const [
          DropdownMenuItem(value: "Upcoming", child: Text("Upcoming IPO")),
          DropdownMenuItem(value: "Live", child: Text("Live IPO")),
          DropdownMenuItem(value: "Listed", child: Text("Listed IPO")),
          DropdownMenuItem(value: "Allotment Awaited", child: Text("Allotment Awaited")),
          DropdownMenuItem(value: "Allotment Today", child: Text("Allotment Today")),
          DropdownMenuItem(value: "Allotted", child: Text("Allotted")),
        ],
        onChanged: (v) => setState(() => ipoStatus = v),
        decoration: const InputDecoration(
          labelText: "IPO Status",
          border: OutlineInputBorder(),
        ),
      ),
    ),
    Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: DropdownButtonFormField<String>(
        value: ipoType,
        hint: const Text("Select IPO Type"),
        items: const [
          DropdownMenuItem(value: "Mainboard", child: Text("Mainboard IPO")),
          DropdownMenuItem(value: "SME", child: Text("SME IPO")),
        ],
        onChanged: (v) => setState(() => ipoType = v),
        decoration: const InputDecoration(
          labelText: "IPO Type",
          border: OutlineInputBorder(),
        ),
      ),
    ),
    Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: DropdownButtonFormField<String>(
        value: issueType,
        hint: const Text("Select Issue TYPE"),
        items: const [
          DropdownMenuItem(value: "Bookbuilding", child: Text("Bookbuilding")),
          DropdownMenuItem(value: "Fixed price", child: Text("Fixed price")),
        ],
        onChanged: (v) => setState(() => issueType = v),
        decoration: const InputDecoration(
          labelText: "Issue Type",
          border: OutlineInputBorder(),
        ),
      ),
    ),
    Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: DropdownButtonFormField<String>(
        value: listingAt,
        hint: const Text("Select listing At"),
        items: const [
          DropdownMenuItem(value: "NSE,BSE", child: Text("NSE,BSE")),
          DropdownMenuItem(value: "NSE", child: Text("NSE")),
          DropdownMenuItem(value: "BSE", child: Text("BSE")),
        ],
        onChanged: (v) => setState(() => listingAt = v),
        decoration: const InputDecoration(
          labelText: "listing At",
          border: OutlineInputBorder(),
        ),
      ),
    ),
    field(priceBand, "Price Band"),
    field(TotalissueSize, "Total Issue Size"),
    field(ReservedForMarketMaker, "Reserved For Market Maker"),
    field(NetIssueSize, "Net Issue Size"),
    field(FreshIssue, "Fresh Issue"),
    field(OfferForSale, "Offer For Sale"),
    field(FaceValue, "Face Value"),
    field(PromoterHoldingPreIPO, "Promoter Holding Pre IPO"),
    field(PromoterHoldingPostIPO, "Promoter Holding Post IPO"),
    field(lotSize, "Lot Size"),

    if (ipoStatus == "Listed") ...[
      field(listedPrice, "Listed Price"),
      field(listingGainPercent, "Listing Gain / Loss (%)"),
    ],

    field(CurrentGMP, "Current GMP"),
    field(Industry, "Industry Name"),
    field(BSECODE, "BSE CODE"),
    field(NSECODE, "NSE CODE"),
    field(aboutCompany, "About Company", max: 4),
    field(disclaimer, "Disclaimer", max: 3),
  ]);


  Widget dateTab() => tabList([
    dateField(context, offerStart, "Offer Start Date"),
    dateField(context, offerEnd, "Offer End Date"),
    dateField(context, allotment, "Allotment Date"),
    dateField(context, listingDate, "Listing Date"),

  ]);

  Widget strengthTab() => tabList([
    const Text("Strengths"),
    ...dynamicText(strengths, "Strength"),
    const Divider(),
    const Text("Risks"),
    ...dynamicText(risks, "Risk"),
  ]);

  Widget reservationTab() {
    const fixedCategories = ["Anchor", "QIB", "HNI", "Retail", "Total"];

    return tabList(
      reservationList.map((r) {
        final isFixed = fixedCategories.contains(r.category.text);

        return Card(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              children: [
                TextField(
                  controller: r.category,
                  readOnly: isFixed,
                  decoration: const InputDecoration(
                    labelText: "Category",
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 10),
                field(r.percentage, "Percentage"),
                field(r.shares, "Shares"),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.add),
                      onPressed: () {
                        setState(() {
                          reservationList.add(ReservationRow());
                        });
                      },
                    ),
                    if (!isFixed)
                      IconButton(
                        icon: const Icon(Icons.remove),
                        onPressed: () {
                          setState(() {
                            reservationList.remove(r);
                          });
                        },
                      ),
                  ],
                )
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget subscriptionTab() {
    return tabList(
      subscriptionList.map((s) {
        final bool isFixed =
        fixedSubscriptionCategories.contains(s.category.text);

        return Card(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              children: [
                // 🔒 CATEGORY (LOCKED FOR FIXED)
                TextField(
                  controller: s.category,
                  readOnly: isFixed,
                  decoration: const InputDecoration(
                    labelText: "Category",
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 10),

                // OFFERED
                TextField(
                  controller: s.offered,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: "Offered Shares",
                    border: OutlineInputBorder(),
                  ),
                  onChanged: (_) {
                    setState(() => calculateTimes(s));
                  },
                ),
                const SizedBox(height: 10),

                // APPLIED
                TextField(
                  controller: s.applied,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: "Applied Shares",
                    border: OutlineInputBorder(),
                  ),
                  onChanged: (_) {
                    setState(() => calculateTimes(s));
                  },
                ),
                const SizedBox(height: 10),

                // TIMES (AUTO)
                TextField(
                  controller: s.times,
                  readOnly: true,
                  decoration: const InputDecoration(
                    labelText: "Times",
                    border: OutlineInputBorder(),
                  ),
                ),

                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    // ➕ ALWAYS ALLOW ADD
                    IconButton(
                      icon: const Icon(Icons.add),
                      onPressed: () {
                        setState(() {
                          subscriptionList.add(SubscriptionRow());
                        });
                      },
                    ),

                    // ➖ REMOVE ONLY IF NOT FIXED
                    if (!isFixed)
                      IconButton(
                        icon: const Icon(Icons.remove),
                        onPressed: () {
                          setState(() {
                            subscriptionList.remove(s);
                          });
                        },
                      ),
                  ],
                )
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget applicationTab() {
    return tabList(
      applicationList.map((a) {
        final isFixed =
        fixedApplicationCategories.contains(a.category.text);

        return Card(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              children: [
                // CATEGORY
                TextField(
                  controller: a.category,
                  readOnly: isFixed,
                  decoration: const InputDecoration(
                    labelText: "Category",
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 10),

                // RESERVED
                TextField(
                  controller: a.reserved,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: "Reserved Applications",
                    border: OutlineInputBorder(),
                  ),
                  onChanged: (_) {
                    setState(() => calculateApplicationTimes(a));
                  },
                ),
                const SizedBox(height: 10),

                // APPLIED
                TextField(
                  controller: a.applied,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: "Applied Applications",
                    border: OutlineInputBorder(),
                  ),
                  onChanged: (_) {
                    setState(() => calculateApplicationTimes(a));
                  },
                ),
                const SizedBox(height: 10),

                // TIMES (AUTO)
                TextField(
                  controller: a.times,
                  readOnly: true,
                  decoration: const InputDecoration(
                    labelText: "Times",
                    border: OutlineInputBorder(),
                  ),
                ),

                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    // ➕ ADD
                    IconButton(
                      icon: const Icon(Icons.add),
                      onPressed: () {
                        setState(() {
                          applicationList.add(ApplicationRow());
                        });
                      },
                    ),

                    // ➖ REMOVE (ONLY IF NOT FIXED)
                    if (!isFixed)
                      IconButton(
                        icon: const Icon(Icons.remove),
                        onPressed: () {
                          setState(() {
                            applicationList.remove(a);
                          });
                        },
                      ),
                  ],
                )
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget subscriptionDemandTab() {
    return tabList(
      demandList.map((d) {
        final bool isTotal = d.category.text == "Total";
        final bool isFixed =
        fixedDemandCategories.contains(d.category.text);

        return Card(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              children: [
                // CATEGORY
                TextField(
                  controller: d.category,
                  readOnly: isFixed,
                  decoration: const InputDecoration(
                    labelText: "Category",
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 10),

                // OFFERED
                TextField(
                  controller: d.offered,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: "Offered (₹ Cr)",
                    border: OutlineInputBorder(),
                  ),
                  onChanged: (_) => setState(() {
                    calculateDemandTimes(d);
                  }),
                ),
                const SizedBox(height: 10),

                // DEMAND
                TextField(
                  controller: d.demand,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: "Demand (₹ Cr)",
                    border: OutlineInputBorder(),
                  ),
                  onChanged: (_) => setState(() {
                    calculateDemandTimes(d);
                  }),
                ),
                const SizedBox(height: 10),

                // TIMES (AUTO)
                TextField(
                  controller: d.times,
                  readOnly: true,
                  decoration: const InputDecoration(
                    labelText: "Times",
                    border: OutlineInputBorder(),
                  ),
                ),

                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    // ➕ ADD CUSTOM CATEGORY
                    IconButton(
                      icon: const Icon(Icons.add),
                      onPressed: () {
                        setState(() {
                          demandList.add(DemandRow());
                        });
                      },
                    ),

                    // ➖ REMOVE (ONLY NON-FIXED)
                    if (!isFixed)
                      IconButton(
                        icon: const Icon(Icons.remove),
                        onPressed: () {
                          setState(() {
                            demandList.remove(d);
                          });
                        },
                      ),
                  ],
                )
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget dayWiseSubscriptionTab() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: dayWiseList.map((d) {
        return Card(
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [

                /// ================= DATE & TIME =================
                TextField(
                  controller: d.dateTime,
                  readOnly: true,
                  decoration: const InputDecoration(
                    labelText: "As on (Date & Time)",
                    border: OutlineInputBorder(),
                    suffixIcon: Icon(Icons.calendar_today),
                  ),
                  onTap: () async {
                    FocusScope.of(context).requestFocus(FocusNode());

                    DateTime? pickedDate = await showDatePicker(
                      context: context,
                      initialDate: DateTime.now(),
                      firstDate: DateTime(2020),
                      lastDate: DateTime(2100),
                    );

                    if (pickedDate == null) return;

                    TimeOfDay? pickedTime = await showTimePicker(
                      context: context,
                      initialTime: TimeOfDay.now(),
                    );

                    if (pickedTime == null) return;

                    d.dateTime.text =
                    "${pickedDate.day.toString().padLeft(2, '0')}-"
                        "${pickedDate.month.toString().padLeft(2, '0')}-"
                        "${pickedDate.year} "
                        "${pickedTime.hour.toString().padLeft(2, '0')}:"
                        "${pickedTime.minute.toString().padLeft(2, '0')}";
                  },
                ),

                const SizedBox(height: 16),

                /// ================= QIB =================
                field(d.qib, "QIB (x)"),

                const SizedBox(height: 16),

                /// ================= NII =================
                const Text(
                  "NII",
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),

                field(d.niiTotal, "NII Total (x)"),
                const SizedBox(height: 8),

                Row(
                  children: [
                    Expanded(child: field(d.bnii, "bNII (x)")),
                    const SizedBox(width: 12),
                    Expanded(child: field(d.snii, "sNII (x)")),
                  ],
                ),

                const SizedBox(height: 16),

                /// ================= RETAIL & TOTAL =================
                Row(
                  children: [
                    Expanded(child: field(d.retail, "Retail (x)")),
                    const SizedBox(width: 12),
                    Expanded(child: field(d.total, "Total (x)")),
                  ],
                ),

                const SizedBox(height: 16),

                /// ================= ACTION BUTTONS =================
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    /// ➕ ADD
                    IconButton(
                      icon: const Icon(Icons.add_circle, color: Colors.green),
                      onPressed: () {
                        setState(() {
                          dayWiseList.add(
                            DayWiseSubscriptionRow()
                              ..dateTime.text = _nowFormatted(),
                          );
                        });
                      },
                    ),

                    /// ➖ REMOVE
                    if (dayWiseList.length > 1)
                      IconButton(
                        icon: const Icon(Icons.remove_circle, color: Colors.red),
                        onPressed: () {
                          setState(() {
                            dayWiseList.remove(d);
                          });
                        },
                      ),
                  ],
                )
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget lotDistributionTab() => tabList(
    lotDistributionList.map((l) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            children: [
              field(l.category, "Category"),
              field(l.lots, "Lots"),
              field(l.qty, "Quantity"),
              field(l.amount, "Amount"),
              field(l.reserved, "Reserved"),
              rowButtons(
                onAdd: () => setState(() => lotDistributionList.add(LotDistributionRow())),
                onRemove: () => setState(() => lotDistributionList.remove(l)),
                canRemove: lotDistributionList.length > 1,
              )
            ],
          ),
        ),
      );
    }).toList(),
  );

  Widget peerValuationTab() => tabList(
    peerValuationList.asMap().entries.map((entry) {
      final index = entry.key;
      final p = entry.value;

      return Card(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            children: [
              field(p.company, "Company"),
              field(p.pe, "P/E (x)"),
              field(p.cmp, "CMP (₹)"),
              field(p.faceValue, "Face Value (₹)"),

              rowButtons(
                onAdd: () {
                  setState(() {
                    peerValuationList.add(PeerValuationRow());
                    syncPeerFinancialWithValuation(); // 🔥 sync
                  });
                },
                onRemove: () {
                  setState(() {
                    peerValuationList.removeAt(index);
                    syncPeerFinancialWithValuation(); // 🔥 sync
                  });
                },
                canRemove: peerValuationList.length > 1,
              )
            ],
          ),
        ),
      );
    }).toList(),
  );

  Widget peerFinancialTab() => tabList(
    peerFinancialList.asMap().entries.map((entry) {
      final index = entry.key;
      final f = entry.value;

      final companyName =
      index < peerValuationList.length
          ? peerValuationList[index].company.text
          : "";

      return Card(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            children: [
              // 🔒 AUTO COMPANY NAME
              TextField(
                readOnly: true,
                controller: TextEditingController(text: companyName),
                decoration: const InputDecoration(
                  labelText: "Company",
                  border: OutlineInputBorder(),
                ),
              ),

              field(f.nav, "NAV / Share"),
              field(f.ronw, "RONW (%)"),
              field(f.eps, "EPS"),
            ],
          ),
        ),
      );
    }).toList(),
  );

  Widget kpiTab() => tabList(
    kpiList.map((f) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: TextField(
                  controller: f.period,
                  readOnly: true,
                  decoration: const InputDecoration(
                    labelText: "Period (Month Year)",
                    border: OutlineInputBorder(),
                    suffixIcon: Icon(Icons.calendar_today),
                  ),
                  onTap: () => pickMonthYear(context, f.period),
                ),
              ),


              field(f.roe, "ROE"),
              field(f.roce, "ROCE"),
              field(f.ronw, "RONW"),
              field(f.eps, "EPS"),
              field(f.pePreIpo, "PRE IPO(PE) "),
              field(f.pePostIpo, "POST IPO(PE)"),
              rowButtons(
                onAdd: () =>
                    setState(() => kpiList.add(KpiRow())),
                onRemove: () =>
                    setState(() => kpiList.remove(f)),
                canRemove: kpiList.length > 1,
              )
            ],
          ),
        ),
      );
    }).toList(),
  );

  Widget financialTab() => tabList(
    financialList.map((f) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: TextField(
                  controller: f.period,
                  readOnly: true,
                  decoration: const InputDecoration(
                    labelText: "Period (Month Year)",
                    border: OutlineInputBorder(),
                    suffixIcon: Icon(Icons.calendar_today),
                  ),
                  onTap: () => pickMonthYear(context, f.period),
                ),
              ),

              field(f.assets, "Assets"),
              field(f.revenue, "Revenue"),
              field(f.profitAfterTax, "Profit After Tax"),
              field(f.netWorth, "Net Worth"),
              field(f.reserves, "Reserves "),
              field(f.borrowings, "Borrowings"),
              rowButtons(
                onAdd: () =>
                    setState(() => financialList.add(FinancialRow())),
                onRemove: () =>
                    setState(() => financialList.remove(f)),
                canRemove: financialList.length > 1,
              )
            ],
          ),
        ),
      );
    }).toList(),
  );

  Widget registrarTab() => tabList([
    field(registrarName, "Registrar Name"),
    field(registrarPhone, "Phone"),
    field(registrarEmail, "Email"),
    field(registrarWebsite, "Website"),
  ]);

  Widget leadAndAddressTab() => tabList([
    const Text(
      "Lead Manager(s)",
      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
    ),
    const SizedBox(height: 8),

    ...leadManagers.map((m) {
      return Row(
        children: [
          Expanded(child: field(m.name, "Lead Manager Name")),
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () =>
                setState(() => leadManagers.add(LeadManagerRow())),
          ),
          if (leadManagers.length > 1)
            IconButton(
              icon: const Icon(Icons.remove),
              onPressed: () =>
                  setState(() => leadManagers.remove(m)),
            ),
        ],
      );
    }).toList(),

    const Divider(height: 40),

    const Text(
      "Company Address",
      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
    ),
    const SizedBox(height: 8),

    field(companyAddress.company, "Company Name"),
    field(companyAddress.address, "Full Address", max: 3),
    field(companyAddress.phone, "Phone"),
    field(companyAddress.email, "Email"),
    field(companyAddress.website, "Website"),
  ]);

  Widget ipoListTab() {
    return StreamBuilder<DatabaseEvent>(
      stream: ipoStream, // ✅ USE SINGLE STREAM
      builder: (context, snapshot) {

        // 🔄 Loading
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        // ❌ No data at all
        if (!snapshot.hasData || snapshot.data!.snapshot.value == null) {
          return const Center(child: Text("No IPO Data"));
        }

        final Object? raw = snapshot.data!.snapshot.value;

        if (raw is! Map) {
          return const Center(child: Text("Invalid IPO data"));
        }

        final Map<String, dynamic> data =
        Map<String, dynamic>.from(raw as Map);

        if (data.isEmpty) {
          return const Center(child: Text("No IPO Data"));
        }

        return ListView.builder(
          itemCount: data.length,
          itemBuilder: (context, index) {
            final ipoId = data.keys.elementAt(index);
            final ipo =
            Map<String, dynamic>.from(data.values.elementAt(index));

            return Card(
              margin: const EdgeInsets.all(8),
              child: ListTile(
                title: Text(
                  ipo["companyName"] ?? "",
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: Text(
                  "Status: ${ipo["ipoStatus"]} | Type: ${ipo["ipoType"]}",
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.edit, color: Colors.blue),
                      onPressed: () => openEditIPO(ipoId, ipo),
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red),
                      onPressed: () => confirmDelete(ipoId),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }




  void openEditIPO(String ipoId, Map<String, dynamic> ipo) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AdminIPOInsertPage(
          editId: ipoId,
          editData: ipo,
          startTab: 1,
        ),
      ),
    );
  }


  Future<void> confirmDelete(String ipoId) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Delete IPO"),
        content: const Text("Are you sure you want to delete this IPO?"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text("Cancel")),
          TextButton(onPressed: () => Navigator.pop(context, true), child: const Text("Delete")),
        ],
      ),
    );

    if (ok == true) {
      deleteIPO(ipoId);
    }
  }
  Future<void> deleteIPO(String ipoId) async {
    try {
      await dbRef.child(ipoId).remove();

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("IPO Deleted Successfully")),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Delete failed: $e")),
      );
    }
  }

  // ================= HELPERS =================

  Widget tabList(List<Widget> children) =>
      ListView(padding: const EdgeInsets.all(16), children: children);

  List<Widget> dynamicText(List<TextEditingController> list, String label) =>
      List.generate(list.length, (i) {
        return Row(
          children: [
            Expanded(child: field(list[i], "$label ${i + 1}", max: 3)),
            IconButton(
              icon: const Icon(Icons.add),
              onPressed: () =>
                  setState(() => list.add(TextEditingController())),
            ),
            if (list.length > 1)
              IconButton(
                icon: const Icon(Icons.remove),
                onPressed: () =>
                    setState(() => list.removeAt(i)),
              ),
          ],
        );
      });

  Widget rowButtons({
    required VoidCallback onAdd,
    required VoidCallback onRemove,
    required bool canRemove,
  }) =>
      Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          IconButton(icon: const Icon(Icons.add), onPressed: onAdd),
          if (canRemove)
            IconButton(icon: const Icon(Icons.remove), onPressed: onRemove),
        ],
      );

  Widget dateField(
      BuildContext context,
      TextEditingController controller,
      String label,
      ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: controller,
        readOnly: true,
        decoration: InputDecoration(
          labelText: label,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          suffixIcon: const Icon(Icons.calendar_today),
        ),
        onTap: () async {
          DateTime? picked = await showDatePicker(
            context: context,
            initialDate: DateTime.now(),
            firstDate: DateTime(2000),
            lastDate: DateTime(2100),
          );

          if (picked != null) {
            controller.text =
            "${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}";
          }
        },
      ),
    );
  }


  Future<void> pickMonthYear(
      BuildContext context,
      TextEditingController controller,
      ) async {
    final List<String> months = [
      "Jan", "Feb", "Mar", "Apr", "May", "Jun",
      "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"
    ];

    int selectedMonthIndex = DateTime.now().month - 1;
    int selectedYear = DateTime.now().year;

    await showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: const Text("Select Month & Year"),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  DropdownButton<String>(
                    value: months[selectedMonthIndex],
                    isExpanded: true,
                    items: months
                        .map(
                          (m) => DropdownMenuItem(
                        value: m,
                        child: Text(m),
                      ),
                    )
                        .toList(),
                    onChanged: (v) {
                      setState(() {
                        selectedMonthIndex = months.indexOf(v!);
                      });
                    },
                  ),
                  const SizedBox(height: 16),
                  DropdownButton<int>(
                    value: selectedYear,
                    isExpanded: true,
                    items: List.generate(
                      15,
                          (i) => DropdownMenuItem(
                        value: DateTime.now().year - i,
                        child: Text("${DateTime.now().year - i}"),
                      ),
                    ),
                    onChanged: (v) {
                      setState(() {
                        selectedYear = v!;
                      });
                    },
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    controller.text =
                    "${months[selectedMonthIndex]} $selectedYear";
                    Navigator.pop(context);
                  },
                  child: const Text("OK"),
                ),
              ],
            );
          },
        );
      },
    );
  }


  Widget field(TextEditingController c, String l, {int max = 1}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: c,
        maxLines: max,
        decoration: InputDecoration(
          labelText: l,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
    );
  }
}
