import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/counter_provider.dart';
import '../services/api_service.dart';
import '../services/storage_service.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final ApiService api = ApiService();
  final StorageService storage = StorageService();

  final TextEditingController controller = TextEditingController();

  late Future<Map<String, dynamic>> futureUser;
  String dataTersimpan = "Belum ada data";

  @override
  void initState() {
    super.initState();
    futureUser = api.fetchData();
    loadDataAwal();
  }

  void loadDataAwal() async {
    String? data = await storage.loadData();
    setState(() {
      dataTersimpan = data ?? "Belum ada data";
    });
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  // 🔥 CARD CUSTOM
  Widget buildCard({
    required IconData icon,
    required String title,
    required Color color,
    required Widget child,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        gradient: LinearGradient(
          colors: [color.withOpacity(0.15), Colors.white],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 10,
            offset: Offset(0, 5),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: color),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const Divider(),
            child,
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Flutter Dashboard "),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              "Dashboard",
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 12),

            // ================= API =================
            FutureBuilder(
              future: futureUser,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                } else if (snapshot.hasError) {
                  return Text("Error: ${snapshot.error}");
                }

                final data = snapshot.data!;

                return buildCard(
                  icon: Icons.cloud,
                  title: "Data API",
                  color: Colors.blue,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text("👤 Nama: ${data['name']}"),
                      Text("🔑 Username: ${data['username']}"),
                    ],
                  ),
                );
              },
            ),

            // ================= COUNTER =================
            Consumer<CounterProvider>(
              builder: (context, provider, child) {
                return buildCard(
                  icon: Icons.calculate,
                  title: "Counter",
                  color: Colors.green,
                  child: Column(
                    children: [
                      Text(
                        "${provider.count}",
                        style: const TextStyle(
                          fontSize: 34,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.green,
                              foregroundColor: Colors.white,
                            ),
                            onPressed: provider.increment,
                            icon: const Icon(Icons.add),
                            label: const Text("Tambah"),
                          ),
                          const SizedBox(width: 10),
                          ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.red,
                              foregroundColor: Colors.white,
                            ),
                            onPressed: provider.decrement,
                            icon: const Icon(Icons.remove),
                            label: const Text("Kurang"),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),

            // ================= STORAGE =================
            buildCard(
              icon: Icons.storage,
              title: "Local Storage",
              color: Colors.orange,
              child: Column(
                children: [
                  TextField(
                    controller: controller,
                    decoration: InputDecoration(
                      hintText: "Masukkan nama...",
                      prefixIcon: const Icon(Icons.person),
                      filled: true,
                      fillColor: Colors.grey[100],
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),

                  const SizedBox(height: 12),

                  Text(
                    "Data: $dataTersimpan",
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),

                  const SizedBox(height: 12),

                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.orange,
                            foregroundColor: Colors.white,
                          ),
                          onPressed: () async {
                            await storage.saveData(controller.text);
                            setState(() {
                              dataTersimpan = controller.text;
                            });

                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text("Data berhasil disimpan"),
                              ),
                            );
                          },
                          child: const Text("Simpan"),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () async {
                            String? data = await storage.loadData();
                            setState(() {
                              dataTersimpan = data ?? "Tidak ada data";
                            });
                          },
                          child: const Text("Ambil"),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
