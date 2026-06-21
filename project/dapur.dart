import 'dart:io';
import 'data_menu.dart';

void programDapur() {
  bool programDapurBerjalan = true;

  while (programDapurBerjalan) {
    bersihkanLayar();
    print("=========================================");
    print("         KITCHEN DISPLAY SYSTEM          ");
    print("=========================================");

    if (antreanDapurUtama.length == 0) {
      print("\n=== BELUM ADA PESANAN ===");
    }

    var daftarAntrean = antreanDapurUtama.toList();

    for (int i = 0; i < daftarAntrean.length; i++) {
      var order = daftarAntrean[i];

      DateTime waktuSekarang = DateTime.now();
      Duration durasiBerjalan = waktuSekarang.difference(order.waktuPesan);

      int sisaMenit = order.targetMemasak - durasiBerjalan.inMinutes;
      int sisaDetik = (order.targetMemasak * 60) - durasiBerjalan.inSeconds;
      sisaDetik = sisaDetik % 60;

      print(
        "[Antrean #${i + 1}] Meja: ${order.noMeja} Atas nama: ${order.namaPemesan} | Status: ${order.status.name.toUpperCase()}",
      );
      print(
        "Waktu Masuk: ${order.waktuPesan.hour.toString().padLeft(2, '0')}:${order.waktuPesan.minute.toString().padLeft(2, '0')}",
      );

      if (sisaMenit >= 0) {
        print("Sisa Waktu: ${sisaMenit}m ${sisaDetik}s");
      } else {
        print(
          "Sisa Waktu: TERLAMBAT! (-${sisaMenit.abs()}m ${sisaDetik.abs()}s)",
        );
      }

      print("DETAIL PESANAN: ");
      for (var item in order.itemPesanan) {
        print(
          " ${item.pesanMenu.nama} (${item.jumlah}) [Catatan: ${item.catatan}]",
        );
      }
      print(
        "--------------------------------------------------------------------",
      );
    }

    print("===============================");
    print("   MENU NAVIGASI KONTROL KOKI  ");
    print("===============================");
    print("1. Update Status Pesanan");
    print("2. Update Waktu Terbaru");
    print("3. Keluar");
    stdout.write("Pilih: ");
    String? pilihan = stdin.readLineSync();

    switch (pilihan) {
      case '1':
        if (daftarAntrean.isEmpty) {
          print("\nTidak ada antrean. Tekan Enter...");
          stdin.readLineSync();
        } else {
          prosesUpdateAntrean(daftarAntrean);
        }
        break;
      case '2':
        break;
      case '3':
        programDapurBerjalan = false;
        print("Keluar.");
        break;
      default:
        print("Pilihan tidak valid. Tekan Enter...");
        stdin.readLineSync();
    }
  }
}

void prosesUpdateAntrean(List<Order> daftarAntrean) {
  stdout.write("\nMasukkan no. antrean yang ingin di update: ");
  int? nomorAntrean = int.parse(stdin.readLineSync() ?? '');

  if (nomorAntrean < 1 || nomorAntrean > daftarAntrean.length) {
    print("No. antrean tidak valid. Tekan Enter...");
    stdin.readLineSync();
    return;
  }
  
  Order orderTerpilih = daftarAntrean[nomorAntrean - 1];

  print(
    "\nUPDATE STATUS MEJA ${orderTerpilih.noMeja} (${orderTerpilih.namaPemesan})",
  );
  print("Status: ${orderTerpilih.status.name.toUpperCase()}");
  print("--------------------------------------------------");

  if (orderTerpilih.status == StatusOrder.waiting) {
    stdout.write("Pesanan siap dimasak? (y/n): ");
    String konfirmasi = stdin.readLineSync()?.toLowerCase() ?? 'n';
    if (konfirmasi == 'y') {
      orderTerpilih.status = StatusOrder.cooking;
      print("\nKoki sedang memasak.");
    }
  } else if (orderTerpilih.status == StatusOrder.cooking) {
    stdout.write("\nPesanan sudah siap? (y/n): ");
    String konfirmasi = stdin.readLineSync()?.toLowerCase() ?? 'n';
    if (konfirmasi == 'y') {
      orderTerpilih.status = StatusOrder.ready;

      antreanDapurUtama.dequeue();

      simpanSemuaAntrean();

      print("\nPesanan selesai! Siap dihidangkan.");
    }
  }

  print("\nTekan Enter untuk kembali...");
  stdin.readLineSync();
}
