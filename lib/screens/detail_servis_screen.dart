import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/servis.dart';
import '../providers/servis_provider.dart';
import 'form_servis_screen.dart';

class DetailServisScreen extends StatelessWidget {
  final Servis servis;
  const DetailServisScreen({super.key, required this.servis});

  Servis getServisTerbaru(BuildContext context, Servis lama) {
    final list = context.watch<ServisProvider>().list;
    return list.firstWhere((e) => e.id == lama.id, orElse: () => lama);
  }

  String formatRp(int nominal) {
    String s = nominal.toString();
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
    final servis = getServisTerbaru(context, this.servis);
    // Pecah jadi nama + harga per barang, format: nama|biaya, nama|biaya
    final List<Map<String, String>> daftarJenis = servis.jenisServis
        .split(',')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .map((e) {
      var parts = e.split('|');
      if (parts.length == 2) {
        return {'nama': parts[0].trim(), 'biaya': parts[1].trim()};
      } else {
        return {'nama': e, 'biaya': '-'};
      }
    }).toList();

    return Scaffold(
      backgroundColor: const Color(0xFFE2E8F0),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('Struk Servis',
            style: TextStyle(color: Colors.black, fontWeight: FontWeight.w800)),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                      color: Colors.black12.withValues(alpha: 0.08),
                      blurRadius: 15,
                      offset: const Offset(0, 5))
                ],
              ),
              child: Column(
                children: [
                  const Icon(Icons.build_circle,
                      size: 40, color: Color(0xFF0D9488)),
                  const SizedBox(height: 8),
                  const Text('SERVISKU',
                      style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 3)),
                  Text(servis.bengkel.toUpperCase(),
                      style: const TextStyle(
                          fontSize: 12,
                          color: Colors.grey,
                          fontWeight: FontWeight.w600)),
                  const SizedBox(height: 4),
                  const Text('Bukti Servis Kendaraan',
                      style: TextStyle(fontSize: 11, color: Colors.grey)),
                  const SizedBox(height: 12),
                  _garisPutus(),
                  const SizedBox(height: 12),
                  _baris('No. Struk', '#${servis.id ?? '-'}'),
                  _baris('Tanggal', servis.tanggal),
                  _baris('Kendaraan', servis.namaKendaraan),
                  _baris('Bengkel', servis.bengkel),
                  const SizedBox(height: 12),
                  _garisPutus(),
                  const SizedBox(height: 12),
                  Row(
                    children: const [
                      Text('JENIS SERVIS',
                          style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              color: Colors.grey)),
                      Spacer(),
                      Text('BIAYA',
                          style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              color: Colors.grey)),
                    ],
                  ),
                  const SizedBox(height: 8),
                  ...daftarJenis.map((item) {
                    String biayaTampil;
                    if (item['biaya'] == '-') {
                      // Kalau cuma 1 barang dan data lama, pakai totalnya
                      biayaTampil = daftarJenis.length == 1
                          ? formatRp(servis.biaya)
                          : '-';
                    } else {
                      biayaTampil = formatRp(int.tryParse(item['biaya']!) ?? 0);
                    }
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(Icons.check_circle_outline,
                              size: 16, color: Color(0xFF0D9488)),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(item['nama']!,
                                style: const TextStyle(
                                    fontSize: 14, fontWeight: FontWeight.w600)),
                          ),
                          const SizedBox(width: 8),
                          Text(biayaTampil,
                              style: const TextStyle(fontSize: 14)),
                        ],
                      ),
                    );
                  }),
                  const SizedBox(height: 8),
                  _garisPutus(),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      const Text('TOTAL',
                          style: TextStyle(
                              fontSize: 15, fontWeight: FontWeight.w900)),
                      const Spacer(),
                      Text(formatRp(servis.biaya),
                          style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w900,
                              color: Color(0xFF0D9488))),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _garisPutus(),
                  const SizedBox(height: 12),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Catatan: ',
                          style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: Colors.grey)),
                      Expanded(
                        child: Text(
                            servis.catatan.isEmpty ? '-' : servis.catatan,
                            style: const TextStyle(fontSize: 12)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  const Text('*** TERIMA KASIH ***',
                      style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1)),
                  const Text('Simpan struk ini sebagai bukti servis',
                      style: TextStyle(fontSize: 11, color: Colors.grey)),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(30, (i) {
                      return Container(
                        width: i % 3 == 0 ? 3 : 1.5,
                        height: 30,
                        margin: const EdgeInsets.symmetric(horizontal: 1),
                        color: Colors.black,
                      );
                    }),
                  ),
                  Text('${servis.id}${servis.tanggal}',
                      style: const TextStyle(fontSize: 10, letterSpacing: 2)),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) =>
                                FormServisScreen(servisLama: servis))),
                    icon: const Icon(Icons.edit, color: Colors.white),
                    label: const Text('UBAH',
                        style: TextStyle(
                            color: Colors.white, fontWeight: FontWeight.w800)),
                    style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF0D9488),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16))),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () {
                      showDialog(
                          context: context,
                          builder: (_) => AlertDialog(
                                title: const Text('Hapus Data?'),
                                content: const Text(
                                    'Struk servis ini akan dihapus permanen. Yakin?'),
                                actions: [
                                  TextButton(
                                      onPressed: () => Navigator.pop(context),
                                      child: const Text('Batal')),
                                  TextButton(
                                      onPressed: () async {
                                        await context
                                            .read<ServisProvider>()
                                            .hapusServis(servis.id!);
                                        if (context.mounted) {
                                          Navigator.pop(context);
                                          Navigator.pop(context);
                                        }
                                      },
                                      child: const Text('Hapus')),
                                ],
                              ));
                    },
                    icon: const Icon(Icons.delete, color: Colors.white),
                    label: const Text('HAPUS',
                        style: TextStyle(
                            color: Colors.white, fontWeight: FontWeight.w800)),
                    style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16))),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _baris(String label, String nilai) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          SizedBox(
              width: 90,
              child: Text(label,
                  style: const TextStyle(fontSize: 12, color: Colors.grey))),
          Expanded(
              child: Text(nilai,
                  style: const TextStyle(
                      fontSize: 13, fontWeight: FontWeight.w600),
                  textAlign: TextAlign.right)),
        ],
      ),
    );
  }

  Widget _garisPutus() {
    return Row(
      children: List.generate(40, (i) {
        return Expanded(
          child: Container(
            height: 1,
            margin: const EdgeInsets.symmetric(horizontal: 1),
            color: Colors.grey.shade300,
          ),
        );
      }),
    );
  }
}
