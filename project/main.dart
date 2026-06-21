import 'dart:io';
import 'data_menu.dart';
import 'kasir.dart';
import 'dapur.dart';

void main() {
  muatDataDariCsv();

  while (true) {
    bersihkanLayar();
    print("=========================================");
    print("     SISTEM KENDALI KASIR DAN DAPUR      ");
    print("=========================================");
    print("1. Masuk ke kasir");
    print("2. Masuk ke dapur");
    print("3. Keluar sistem");
    stdout.write("Pilih: ");
    String? pilihan = stdin.readLineSync();

    switch (pilihan) {
      case '1':
        programKasir();
        break;
      case '2':
        programDapur();
        break;
      case '3':
        bersihkanLayar();
        print("[KELUAR DARI SISTEM.]");
        exit(0);
      default:
        print("\nPilihan tidak valid. Tekan Enter...");
    }
  }
}
