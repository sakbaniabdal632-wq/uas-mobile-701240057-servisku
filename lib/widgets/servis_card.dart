import 'package:flutter/material.dart';
import '../models/servis.dart';

class ServisCard extends StatelessWidget {
  final Servis servis;
  final VoidCallback onTap;
  const ServisCard({super.key, required this.servis, required this.onTap});
  @override
  Widget build(BuildContext context) {
    return Card(
        child: ListTile(
            title: Text(servis.jenisServis),
            subtitle: Text('${servis.namaKendaraan} • ${servis.tanggal}'),
            trailing: Text('Rp ${servis.biaya}'),
            onTap: onTap));
  }
}
