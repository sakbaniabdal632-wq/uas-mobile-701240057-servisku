import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/servis_provider.dart';
import 'detail_servis_screen.dart';

class RingkasanScreen extends StatelessWidget {
  const RingkasanScreen({super.key});

  String formatRp(num nominal) {
    String s = nominal.toInt().toString();
    String hasil = '';
    int count = 0;
    for (int i = s.length - 1; i >= 0; i--) {
      hasil = s[i] + hasil;
      count++;
      if (count == 3 && i != 0) {
        hasil = '.$hasil';
        count = 0;
      }
    }
    return 'Rp $hasil';
  }

  @override
  Widget build(BuildContext context) {
    final list = context.watch<ServisProvider>().list;

    double totalBiaya = list.fold<double>(0, (sum, item) => sum + item.biaya);
    double rataRata = list.isEmpty ? 0 : totalBiaya / list.length;

    // Hitung total per bengkel
    Map<String, double> perBengkel = {};
    for (var item in list) {
      perBengkel[item.bengkel] = (perBengkel[item.bengkel] ?? 0) + item.biaya;
    }

    return Scaffold(
      backgroundColor: const Color(0xFFE2E8F0),
      appBar: AppBar(
        title: const Text('Ringkasan',
            style: TextStyle(color: Colors.black, fontWeight: FontWeight.w800)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        centerTitle: true,
      ),
      body: list.isEmpty
          ? const Center(child: Text('Belum ada data servis'))
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: _kartu('Total Servis', '${list.length} Servis',
                            Icons.build, Colors.blue),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _kartu('Total Biaya', formatRp(totalBiaya),
                            Icons.wallet, const Color(0xFF0D9488)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _kartuFull(
                      'Rata-rata Biaya', formatRp(rataRata), Icons.analytics),
                  const SizedBox(height: 20),
                  const Align(
                    alignment: Alignment.centerLeft,
                    child: Text('Total Per Bengkel',
                        style: TextStyle(
                            fontSize: 16, fontWeight: FontWeight.w800)),
                  ),
                  const SizedBox(height: 12),
                  ...perBengkel.entries.map((e) => Card(
                        child: ListTile(
                          leading:
                              const Icon(Icons.store, color: Color(0xFF0D9488)),
                          title: Text(e.key,
                              style:
                                  const TextStyle(fontWeight: FontWeight.w700)),
                          trailing: Text(formatRp(e.value),
                              style:
                                  const TextStyle(fontWeight: FontWeight.w800)),
                        ),
                      )),
                  const SizedBox(height: 20),
                  const Align(
                    alignment: Alignment.centerLeft,
                    child: Text('Semua Riwayat',
                        style: TextStyle(
                            fontSize: 16, fontWeight: FontWeight.w800)),
                  ),
                  const SizedBox(height: 12),
                  ...list.map((item) => Card(
                        child: ListTile(
                          title: Text(item.namaKendaraan,
                              style:
                                  const TextStyle(fontWeight: FontWeight.w700)),
                          subtitle: Text('${item.tanggal} • ${item.bengkel}'),
                          trailing: Text(formatRp(item.biaya),
                              style: const TextStyle(
                                  fontWeight: FontWeight.w800,
                                  color: Color(0xFF0D9488))),
                          onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (_) =>
                                      DetailServisScreen(servis: item))),
                        ),
                      )),
                ],
              ),
            ),
    );
  }

  Widget _kartu(String label, String nilai, IconData ikon, Color warna) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
          color: Colors.white, borderRadius: BorderRadius.circular(16)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(ikon, color: warna, size: 28),
          const SizedBox(height: 8),
          Text(nilai,
              style:
                  const TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
          Text(label, style: const TextStyle(color: Colors.grey)),
        ],
      ),
    );
  }

  Widget _kartuFull(String label, String nilai, IconData ikon) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
          color: Colors.white, borderRadius: BorderRadius.circular(16)),
      child: Row(
        children: [
          Icon(ikon, color: Colors.orange, size: 28),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(nilai,
                  style: const TextStyle(
                      fontSize: 18, fontWeight: FontWeight.w900)),
              Text(label, style: const TextStyle(color: Colors.grey)),
            ],
          ),
        ],
      ),
    );
  }
}
