import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';

class DataPage extends StatefulWidget {
  const DataPage({super.key});

  @override
  State<DataPage> createState() => _DataPageState();
}

class _DataPageState extends State<DataPage> {
  final TextEditingController dataController = TextEditingController();
  late DatabaseReference dbRef;

  @override
  void initState() {
    super.initState();

    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      throw Exception("User not logged in");
    }

    dbRef = FirebaseDatabase.instanceFor(
      app: Firebase.app(),
      databaseURL: "https://primeipo-default-rtdb.firebaseio.com",
    ).ref("users/${user.uid}/demoData");
  }

  Future<void> addData() async {
    if (dataController.text.trim().isEmpty) return;

    try {
      await dbRef.push().set({
        "title": dataController.text.trim(),
        "createdAt": DateTime.now().toIso8601String(),
      });

      dataController.clear();
    } catch (e) {
      debugPrint("ERROR: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Realtime Database Demo")),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: dataController,
                    decoration: const InputDecoration(
                      labelText: "Enter data",
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                ElevatedButton(
                  onPressed: addData,
                  child: const Text("Add"),
                ),
              ],
            ),
          ),
          const Divider(),
          Expanded(
            child: StreamBuilder<DatabaseEvent>(
              stream: dbRef.onValue,
              builder: (context, snapshot) {
                if (!snapshot.hasData ||
                    snapshot.data!.snapshot.value == null) {
                  return const Center(child: Text("No Data Found"));
                }

                final data = snapshot.data!.snapshot.value;

                if (data is! Map) {
                  return const Center(child: Text("Invalid data format"));
                }

                final List<MapEntry> items = data.entries.toList();

                return ListView.builder(
                  itemCount: items.length,
                  itemBuilder: (context, index) {
                    final item = items[index].value as Map;
                    return ListTile(
                      title: Text(item["title"] ?? ""),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
