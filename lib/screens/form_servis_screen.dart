import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/servis.dart';
import '../providers/servis_provider.dart';

// ITEM PER BARANG SERVIS
class _ItemServis {
  TextEditingController jenisC;
  TextEditingController biayaC;
  _ItemServis({String jenis = '', String biaya = ''})
      : jenisC = TextEditingController(text: jenis),
        biayaC = TextEditingController(text: biaya);
  void dispose() {
    jenisC.dispose();
    biayaC.dispose();
  }
}

class FormServisScreen extends StatefulWidget {
  final Servis? servisLama;
  const FormServisScreen({super.key, this.servisLama});
  @override
  State<FormServisScreen> createState() => _FormServisScreenState();
}

class _FormServisScreenState extends State<FormServisScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController kendaraanC, bengkelC, catatanC;
  late List<_ItemServis> items;
  DateTime tanggal = DateTime.now();

  @override
  void initState() {
    super.initState();
    kendaraanC =
        TextEditingController(text: widget.servisLama?.namaKendaraan ?? '');
    bengkelC = TextEditingController(text: widget.servisLama?.bengkel ?? '');
    catatanC = TextEditingController(text: widget.servisLama?.catatan ?? '');

    // Kalau edit, pecah lagi jadi per barang (nama|biaya)
    if (widget.servisLama != null) {
      items = widget.servisLama!.jenisServis.split(',').map((e) {
        var parts = e.trim().split('|');
        if (parts.length == 2) {
          return _ItemServis(jenis: parts[0], biaya: parts[1]);
        } else {
          // Data lama yang belum ada harganya, pakai total sebagai biaya
          return _ItemServis(
              jenis: parts[0], biaya: widget.servisLama!.biaya.toString());
        }
      }).toList();
      tanggal = DateTime.tryParse(widget.servisLama!.tanggal) ?? DateTime.now();
    } else {
      items = [_ItemServis()];
    }
  }

  @override
  void dispose() {
    kendaraanC.dispose();
    bengkelC.dispose();
    catatanC.dispose();
    for (var e in items) e.dispose();
    super.dispose();
  }

  String bersihinBiaya(String v) {
    return v
        .replaceAll('.', '')
        .replaceAll(',', '')
        .replaceAll(' ', '')
        .replaceAll('Rp', '');
  }

  int hitungTotal() {
    int total = 0;
    for (var e in items) {
      total += int.tryParse(bersihinBiaya(e.biayaC.text)) ?? 0;
    }
    return total;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
          title: Text(
              widget.servisLama == null ? 'Tambah Servis' : 'Ubah Servis')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(children: [
            _label('Nama Kendaraan'),
            TextFormField(
                controller: kendaraanC,
                decoration: const InputDecoration(
                    hintText: 'Nama Kendaraan',
                    prefixIcon: Icon(Icons.directions_car_outlined,
                        color: Color(0xFF0D9488))),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return 'Wajib diisi';
                  if (v.trim().length < 3) return 'Minimal 3 huruf';
                  return null;
                }),
            const SizedBox(height: 16),

            // ===== DAFTAR ITEM SERVIS =====
            _label('Jenis Yang Diservis'),
            ...items.asMap().entries.map((entry) {
              int i = entry.key;
              var item = entry.value;
              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                        color: Colors.black.withOpacity(0.03), blurRadius: 10)
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text('Barang ${i + 1}',
                            style: const TextStyle(
                                fontWeight: FontWeight.w700, fontSize: 13)),
                        const Spacer(),
                        if (items.length > 1)
                          InkWell(
                            onTap: () => setState(() {
                              item.dispose();
                              items.removeAt(i);
                            }),
                            child: const Icon(Icons.delete_outline,
                                color: Colors.red, size: 20),
                          ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    TextFormField(
                        controller: item.jenisC,
                        decoration: const InputDecoration(
                            hintText: 'Ketik jenis servis',
                            prefixIcon: Icon(Icons.build_circle_outlined,
                                color: Color(0xFF0D9488))),
                        validator: (v) {
                          if (v == null || v.trim().isEmpty)
                            return 'Wajib diisi';
                          if (v.trim().length < 3) return 'Minimal 3 huruf';
                          return null;
                        }),
                    const SizedBox(height: 10),
                    TextFormField(
                        controller: item.biayaC,
                        keyboardType: TextInputType.number,
                        onChanged: (_) => setState(() {}),
                        decoration: const InputDecoration(
                            hintText: 'Biaya barang',
                            prefixIcon: Icon(Icons.payments_outlined,
                                color: Color(0xFF0D9488)),
                            prefixText: 'Rp '),
                        validator: (v) {
                          if (v!.isEmpty) return 'Wajib diisi';
                          final bersih = bersihinBiaya(v);
                          if (int.tryParse(bersih) == null ||
                              int.parse(bersih) <= 0)
                            return 'Biaya harus angka > 0';
                          return null;
                        }),
                  ],
                ),
              );
            }),
            // TOMBOL TAMBAH ITEM
            OutlinedButton.icon(
              onPressed: () => setState(() => items.add(_ItemServis())),
              icon: const Icon(Icons.add),
              label: const Text('Tambah Jenis Servis Lain'),
              style: OutlinedButton.styleFrom(
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16))),
            ),
            const SizedBox(height: 12),
            // TOTAL OTOMATIS
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                  color: const Color(0xFF0D9488),
                  borderRadius: BorderRadius.circular(16)),
              child: Row(
                children: [
                  const Text('Total Biaya',
                      style: TextStyle(
                          color: Colors.white, fontWeight: FontWeight.w700)),
                  const Spacer(),
                  Text('Rp ${hitungTotal()}',
                      style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                          fontSize: 16)),
                ],
              ),
            ),
            const SizedBox(height: 16),
            _label('Tanggal'),
            InkWell(
              onTap: () async {
                final picked = await showDatePicker(
                    context: context,
                    firstDate: DateTime(2020),
                    lastDate: DateTime(2030),
                    initialDate: tanggal);
                if (picked != null) setState(() => tanggal = picked);
              },
              borderRadius: BorderRadius.circular(16),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                        color: Colors.black.withOpacity(0.03), blurRadius: 10)
                  ],
                ),
                child: Row(
                  children: [
                    const Icon(Icons.calendar_today_outlined,
                        color: Color(0xFF0D9488)),
                    const SizedBox(width: 12),
                    Text(tanggal.toString().split(' ')[0],
                        style: const TextStyle(
                            fontWeight: FontWeight.w600, fontSize: 15)),
                    const Spacer(),
                    const Icon(Icons.keyboard_arrow_down_rounded,
                        color: Colors.grey),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            _label('Nama Bengkel'),
            TextFormField(
                controller: bengkelC,
                decoration: const InputDecoration(
                    hintText: 'Nama bengkel',
                    prefixIcon:
                        Icon(Icons.store_outlined, color: Color(0xFF0D9488))),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return 'Wajib diisi';
                  if (v.trim().length < 3) return 'Minimal 3 huruf';
                  return null;
                }),
            const SizedBox(height: 16),
            _label('Catatan'),
            TextFormField(
                controller: catatanC,
                maxLines: 3,
                decoration: const InputDecoration(
                    hintText: 'Catatan',
                    prefixIcon: Icon(Icons.note_alt_outlined,
                        color: Color(0xFF0D9488)))),
            const SizedBox(height: 24),
            Container(
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF0D9488), Color(0xFF0EA5E9)],
                ),
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                      color: Colors.teal.withOpacity(0.3),
                      blurRadius: 15,
                      offset: const Offset(0, 8))
                ],
              ),
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  shadowColor: Colors.transparent,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16)),
                ),
                onPressed: () async {
                  if (!_formKey.currentState!.validate()) return;
                  final jenisGabung = items
                      .map((e) =>
                          '${e.jenisC.text.trim()}|${bersihinBiaya(e.biayaC.text)}')
                      .join(', ');
                  final data = Servis(
                      id: widget.servisLama?.id,
                      namaKendaraan: kendaraanC.text,
                      jenisServis: jenisGabung,
                      tanggal: tanggal.toString().split(' ')[0],
                      biaya: hitungTotal(),
                      bengkel: bengkelC.text,
                      catatan: catatanC.text);
                  if (widget.servisLama == null) {
                    await context.read<ServisProvider>().tambahServis(data);
                  } else {
                    await context.read<ServisProvider>().ubahServis(data);
                  }
                  if (context.mounted) Navigator.pop(context);
                },
                child: const Text('SIMPAN',
                    style:
                        TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
              ),
            ),
          ]),
        ),
      ),
    );
  }

  Widget _label(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6, left: 4),
      child: Text(text,
          style: const TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: 14,
              color: Color(0xFF0F172A))),
    );
  }
}
