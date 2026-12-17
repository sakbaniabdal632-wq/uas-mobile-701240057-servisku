import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/servis_provider.dart';
import 'detail_servis_screen.dart';
import '../utils/format_rupiah.dart';

class ListServisScreen extends StatefulWidget {
  const ListServisScreen({super.key});
  @override
  State<ListServisScreen> createState() => _ListServisScreenState();
}

class _ListServisScreenState extends State<ListServisScreen> {
  String keyword = '';
  String urutkan = 'terbaru'; // terbaru | termurah | termahal

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ServisProvider>();
    final filtered = provider.list
        .where((s) =>
            s.jenisServis.toLowerCase().contains(keyword.toLowerCase()) ||
            s.namaKendaraan.toLowerCase().contains(keyword.toLowerCase()))
        .toList();

    // ===== URUTKAN =====
    if (urutkan == 'termurah') {
      filtered.sort((a, b) => a.biaya.compareTo(b.biaya));
    } else if (urutkan == 'termahal') {
      filtered.sort((a, b) => b.biaya.compareTo(a.biaya));
    } else {
      filtered.sort((a, b) => b.tanggal.compareTo(a.tanggal));
    }

    final totalBiaya = filtered.fold<int>(0, (sum, s) => sum + s.biaya);

    return Scaffold(
      appBar: AppBar(title: const Text('Daftar Servis')),
      body: Column(children: [
        Padding(
          padding: const EdgeInsets.all(12),
          child: TextField(
            decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search, color: Colors.teal),
                hintText: 'Cari jenis servis / kendaraan',
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.all(Radius.circular(16)))),
            onChanged: (v) => setState(() => keyword = v),
          ),
        ),
        // ===== DROPDOWN URUTKAN + TOTAL =====
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey.shade300),
                ),
                child: DropdownButton<String>(
                  value: urutkan,
                  underline: const SizedBox(),
                  icon: const Icon(Icons.sort, size: 18),
                  items: const [
                    DropdownMenuItem(value: 'terbaru', child: Text('Terbaru')),
                    DropdownMenuItem(
                        value: 'termurah', child: Text('Termurah')),
                    DropdownMenuItem(
                        value: 'termahal', child: Text('Termahal')),
                  ],
                  onChanged: (v) {
                    if (v != null) setState(() => urutkan = v);
                  },
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  '${filtered.length} servis • Total Rp ${formatRupiah(totalBiaya)}',
                  style: const TextStyle(
                      fontWeight: FontWeight.w600, fontSize: 13),
                  textAlign: TextAlign.right,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Expanded(
          child: filtered.isEmpty
              ? const Center(child: Text('Data tidak ditemukan'))
              : ListView.builder(
                  itemCount: filtered.length,
                  itemBuilder: (ctx, i) {
                    final s = filtered[i];
                    return Card(
                        margin: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 6),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16)),
                        child: ListTile(
                            leading: const CircleAvatar(
                              backgroundColor: Color(0xFFCCFBF1),
                              child: Icon(Icons.build_circle_outlined,
                                  color: Colors.teal),
                            ),
                            title: Text(s.jenisServis,
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold)),
                            subtitle: Text('${s.namaKendaraan} • ${s.tanggal}'),
                            trailing: Text('Rp ${formatRupiah(s.biaya)}',
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold)),
                            onTap: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (_) =>
                                        DetailServisScreen(servis: s)))));
                  },
                ),
        ),
      ]),
    );
  }
}
