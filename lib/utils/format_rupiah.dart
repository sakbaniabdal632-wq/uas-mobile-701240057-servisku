String formatRupiah(int angka) {
  String s = angka.toString();
  String hasil = '';
  int hitung = 0;
  for (int i = s.length - 1; i >= 0; i--) {
    hasil = s[i] + hasil;
    hitung++;
    if (hitung == 3 && i != 0) {
      hasil = '.' + hasil;
      hitung = 0;
    }
  }
  return hasil;
}
