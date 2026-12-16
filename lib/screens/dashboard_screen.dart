import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/servis_provider.dart';
import '../utils/format_rupiah.dart';
import 'list_servis_screen.dart';
import 'form_servis_screen.dart';
import 'ringkasan_screen.dart';
import 'detail_servis_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  String kataCari = '';

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ServisProvider>();
    final total = provider.list.fold<double>(0, (sum, e) => sum + e.biaya);

    // FILTER UNTUK FITUR CARI
    final listTampil = kataCari.isEmpty
        ? provider.list
        : provider.list.where((e) {
            final cari = kataCari.toLowerCase();
            return e.namaKendaraan.toLowerCase().contains(cari) ||
                e.jenisServis.toLowerCase().contains(cari) ||
                e.bengkel.toLowerCase().contains(cari);
          }).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('ServisKu'), centerTitle: true),
      body: provider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : provider.errorMessage != null
              ? Center(child: Text(provider.errorMessage!))
              : Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // HEADER - SEKARANG SELALU TAMPIL WALAU KOSONG
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFF0D9488), Color(0xFF0EA5E9)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(24),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.teal.withOpacity(0.3),
                              blurRadius: 20,
                              offset: const Offset(0, 10),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Row(
                              children: [
                                Icon(Icons.account_balance_wallet_outlined,
                                    color: Colors.white70, size: 20),
                                SizedBox(width: 6),
                                Text('Total Biaya Servis',
                                    style: TextStyle(
                                        color: Colors.white70, fontSize: 14)),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Text('Rp ${formatRupiah(total.toInt())}',
                                style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 28,
                                    fontWeight: FontWeight.w900)),
                            const SizedBox(height: 4),
                            Text('${provider.list.length} kali servis tercatat',
                                style: const TextStyle(
                                    color: Colors.white70, fontSize: 13)),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(children: [
                        Expanded(
                            child: _menuButton(
                                context,
                                Icons.list_alt_rounded,
                                'Lihat Semua',
                                () => Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                        builder: (_) =>
                                            const ListServisScreen())))),
                        const SizedBox(width: 10),
                        Expanded(
                            child: _menuButton(
                                context,
                                Icons.pie_chart_rounded,
                                'Ringkasan',
                                () => Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                        builder: (_) =>
                                            const RingkasanScreen())))),
                      ]),
                      const SizedBox(height: 16),
                      // KOTAK CARI - SELALU TAMPIL
                      TextField(
                        onChanged: (value) => setState(() => kataCari = value),
                        decoration: InputDecoration(
                          hintText: 'Cari kendaraan, jenis servis, bengkel...',
                          prefixIcon: const Icon(Icons.search),
                          filled: true,
                          fillColor: Colors.white,
                          contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 12),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      const Text('Servis Terbaru',
                          style: TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 17,
                              color: Color(0xFF0F172A))),
                      const SizedBox(height: 10),
                      Expanded(
                        child: provider.list.isEmpty
                            ? const Center(
                                child: Text(
                                    'Belum ada data servis\nTap + untuk tambah',
                                    textAlign: TextAlign.center))
                            : listTampil.isEmpty
                                ? const Center(
                                    child: Text(
                                        'Tidak ditemukan\nCoba kata kunci lain',
                                        textAlign: TextAlign.center,
                                        style: TextStyle(color: Colors.grey)))
                                : ListView.builder(
                                    itemCount: listTampil.length,
                                    itemBuilder: (ctx, i) {
                                      final s = listTampil[i];
                                      return Container(
                                        margin:
                                            const EdgeInsets.only(bottom: 12),
                                        decoration: BoxDecoration(
                                          color: Colors.white,
                                          borderRadius:
                                              BorderRadius.circular(18),
                                          boxShadow: [
                                            BoxShadow(
                                              color: Colors.black
                                                  .withOpacity(0.05),
                                              blurRadius: 12,
                                              offset: const Offset(0, 4),
                                            ),
                                          ],
                                        ),
                                        child: ListTile(
                                          leading: CircleAvatar(
                                            backgroundColor:
                                                const Color(0xFFCCFBF1),
                                            child: Icon(_iconFor(s.jenisServis),
                                                color: const Color(0xFF0D9488)),
                                          ),
                                          title: Text(s.jenisServis,
                                              style: const TextStyle(
                                                  fontWeight: FontWeight.w700)),
                                          subtitle: Text(
                                              '${s.namaKendaraan} • ${s.tanggal}',
                                              style: const TextStyle(
                                                  color: Colors.grey)),
                                          trailing: Text(
                                              'Rp ${formatRupiah(s.biaya.toInt())}',
                                              style: const TextStyle(
                                                  fontWeight: FontWeight.w800,
                                                  color: Color(0xFF0F172A))),
                                          onTap: () => Navigator.push(
                                              context,
                                              MaterialPageRoute(
                                                  builder: (_) =>
                                                      DetailServisScreen(
                                                          servis: s))),
                                        ),
                                      );
                                    },
                                  ),
                      ),
                    ],
                  ),
                ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.push(context,
            MaterialPageRoute(builder: (_) => const FormServisScreen())),
        icon: const Icon(Icons.add),
        label: const Text('Tambah'),
      ),
    );
  }

  // TOMBOL MENU JADI CARD PUTIH
  Widget _menuButton(
      BuildContext context, IconData icon, String label, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: const Color(0xFF0D9488), size: 20),
            const SizedBox(width: 8),
            Text(label,
                style: const TextStyle(
                    fontWeight: FontWeight.w700, color: Color(0xFF0F172A))),
          ],
        ),
      ),
    );
  }

  // ICON OTOMATIS SESUAI JENIS SERVIS
  IconData _iconFor(String jenis) {
    final j = jenis.toLowerCase();
    if (j.contains('oli')) return Icons.oil_barrel_outlined;
    if (j.contains('ban')) return Icons.circle_outlined;
    if (j.contains('rem')) return Icons.disc_full_outlined;
    if (j.contains('shock')) return Icons.settings_outlined;
    if (j.contains('power') || j.contains('steering')) {
      return Icons.sports_motorsports_outlined;
    }
    return Icons.build_circle_outlined;
  }
}
