import 'package:flutter/material.dart';
import '../models/servis.dart';
import '../services/db_helper.dart';

class ServisProvider with ChangeNotifier {
  List<Servis> _list = [];
  bool isLoading = false;
  String? errorMessage;

  List<Servis> get list => _list;

  Future<void> loadServis() async {
    isLoading = true;
    notifyListeners();
    try {
      _list = await DbHelper().getAllServis();
      errorMessage = null;
    } catch (e) {
      errorMessage = 'Gagal memuat data: $e';
    }
    isLoading = false;
    notifyListeners();
  }

  Future<void> tambahServis(Servis s) async {
    await DbHelper().insertServis(s);
    await loadServis();
  }

  Future<void> ubahServis(Servis s) async {
    await DbHelper().updateServis(s);
    await loadServis();
  }

  Future<void> hapusServis(int id) async {
    await DbHelper().deleteServis(id);
    await loadServis();
  }
}
