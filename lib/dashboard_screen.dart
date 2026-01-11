import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import '../pages/admin_ipo_insert_page.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  Future<void> migrateIPOData() async {
    const oldUid = "NPbxl20b01OHeAe1b8p83q6DVWt1";
    const newUid = "qhE52QjYWHP35LphN38kGJU03PC3";

    final db = FirebaseDatabase.instance.ref();

    final snapshot = await db.child("users/$oldUid/IPO").get();

    if (!snapshot.exists) {
      print("❌ No IPO data found for old UID");
      return;
    }

    await db.child("users/$newUid/IPO").set(snapshot.value);
    await db.child("users/$oldUid/IPO").remove();

    print("✅ IPO data migrated successfully");
  }

  String userName = "";
  String userEmail = "";

  @override
  void initState() {
    super.initState();
    fetchUserData();

  }

  Future<void> fetchUserData() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    userEmail = user.email ?? "";

    DatabaseReference dbRef =
    FirebaseDatabase.instance.ref("users/${user.uid}");

    final snapshot = await dbRef.get();

    if (snapshot.exists) {
      setState(() {
        userName = snapshot.child("name").value.toString();
      });
    }
  }

  void logout() async {
    await FirebaseAuth.instance.signOut();
    // AuthGate automatically redirects to SignIn
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Dashboard"),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(
              child: Text(
                userName.isEmpty ? "" : "Welcome, $userName",
                style: const TextStyle(fontSize: 14),
              ),
            ),
          ),
        ],
      ),

      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            UserAccountsDrawerHeader(
              accountName: Text(userName),
              accountEmail: Text(userEmail),
              currentAccountPicture: const CircleAvatar(
                child: Icon(Icons.person, size: 40),
              ),
            ),

            ListTile(
              leading: const Icon(Icons.dashboard),
              title: const Text("Dashboard"),
              onTap: () => Navigator.pop(context),
            ),

            ListTile(
              leading: const Icon(Icons.add_box),
              title: const Text("Insert IPO Details"),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const AdminIPOInsertPage()),
                );
              },
            ),
            const Divider(),

            ListTile(
              leading: const Icon(Icons.logout, color: Colors.red),
              title: const Text(
                "Logout",
                style: TextStyle(color: Colors.red),
              ),
              onTap: () async {
                await FirebaseAuth.instance.signOut();
              },
            ),
          ],
        ),
      ),

      body: const Center(
        child: Text(
          "Dashboard Content Here",
          style: TextStyle(fontSize: 18),
        ),
      ),
    );
  }
}
