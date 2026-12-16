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
  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ServisProvider>();
    final filtered = provider.list
        .where((s) =>
            s.jenisServis.toLowerCase().contains(keyword.toLowerCase()) ||
            s.namaKendaraan.toLowerCase().contains(keyword.toLowerCase()))
        .toList();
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
