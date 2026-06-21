import 'data_menu.dart';
import 'dart:io';

import 'file_queue.dart';

void programKasir() {
  bool programKasirBerjalan = true;

  while (programKasirBerjalan) {
    bersihkanLayar();
    print("=======================================");
    print("         KASIR - OMAH MANGAN PW        ");
    print("=======================================");
    print("1. Pesanan Baru");
    print("2. Antrean");
    print("3. Undo Pesanan");
    print("4. Keluar");
    print("-----------------------");
    stdout.write("Pilih: ");
    String? pilihan = stdin.readLineSync();

    switch (pilihan) {
      case '1':
        prosesInputPesanan();
        break;

      case '2':
        bersihkanLayar();
        print("=========================================");
        print("              ANTREAN DAPUR              ");
        print("=========================================");

        if (antreanDapurUtama.length == 0) {
          print("\n=== BELUM ADA PESANAN ===");
        } else {
          var daftarAntrean = antreanDapurUtama.toList();

          for (int i = 0; i < daftarAntrean.length; i++) {
            var order = daftarAntrean[i];
            print(
              "[Antrean #${i + 1}] Meja: ${order.noMeja} | Atas Nama: ${order.namaPemesan} | Status: ${order.status.name.toUpperCase()}",
            );
          }
        }
        stdout.write("[Tekan Enter untuk kembali...]");
        stdin.readLineSync();
        break;

      case '3':
        prosesUndoPesanan();
        break;

      case '4':
        programKasirBerjalan = false;
        print("Keluar dari kasir.");
        break;

      default:
        print("Pilihan tidak valid. Tekan Enter untuk memilih lagi...");
        stdin.readLineSync();
    }
  }
}

void prosesInputPesanan() {
  print("=====================================");
  print("             FORM PESANAN            ");
  print("=====================================");

  stdout.write("No. Meja: ");
  int noMeja = int.parse(stdin.readLineSync() ?? '0');

  stdout.write("Nama Pemesan: ");
  String? namaPemesan = stdin.readLineSync() ?? '0';

  List<OrderItem> keranjangPesanan = [];
  bool sedangPilihMenu = true;

  while (sedangPilihMenu) {
    bersihkanLayar();
    print("==============================");
    print("        PILIH KATEGORI        ");
    print("==============================");
    print("1. Makanan");
    print("2. Minuman");
    print("------------------------------");
    stdout.write("Pilih kategori: ");
    String? pilihKategori = stdin.readLineSync();

    Map<String, Menu> MenuTersedia = {};

    if (pilihKategori == '1') {
      MenuTersedia = MenuMakanan;
      print("\n--- DAFTAR MENU MAKANAN ---");
    } else if (pilihKategori == '2') {
      MenuTersedia = MenuMinuman;
      print("\n--- DAFTAR MENU MINUMAN ---");
    } else {
      print("\nPilihan tidak valid. Tekan Enter untuk memilih lagi...");
      stdin.readLineSync();
      continue;
    }

    // menampilkan menu sesuai kategori
    MenuTersedia.forEach((id, item) {
      print("[${item.id}] ${item.nama} - ${item.harga}");
    });

    print("------------------------------------------------");

    stdout.write("Masukkan ID Menu: ");
    String? idMenu = stdin.readLineSync() ?? '';

    if (!MenuTersedia.containsKey(idMenu)) {
      print("\nID Menu tidak ditemukan. Tekan Enter...");
      stdin.readLineSync();
      continue;
    }

    Menu MenuTerpilih = MenuTersedia[idMenu]!;

    stdout.write("Jumlah porsi: ");
    int jumlahPorsi = int.parse(stdin.readLineSync() ?? '1');

    stdout.write("Catatan: ");
    String? catatanMenu = stdin.readLineSync() ?? '-';

    keranjangPesanan.add(OrderItem(MenuTerpilih, jumlahPorsi, catatanMenu));

    stdout.write("\nTambah menu lain? (y/n): ");
    String? tambahMenu = stdin.readLineSync() ?? 'n';
    if (tambahMenu != 'y') {
      sedangPilihMenu = false;
    }
  }

  bersihkanLayar();
  print("=====================================");
  print("           SET TARGET WAKTU          ");
  print("=====================================");
  stdout.write("\nSet target waktu: ");
  int targetWaktu = int.parse(
    stdin.readLineSync() ?? '15',
  ); 

  bersihkanLayar();
  print("=====================================");
  print("           NOTA PEMBAYARAN           ");
  print("=====================================");
  print("No. Meja: ${noMeja}");
  print("Nama Pemesan: ${namaPemesan}");
  print("Estimasi Waktu: ${targetWaktu}");
  print("-------------------------------------");

  int totalBayar = 0;
  for (var item in keranjangPesanan) {
    int subTotal = item.pesanMenu.harga * item.jumlah;
    totalBayar += subTotal;
    print("${item.pesanMenu.nama} x${item.jumlah} | Rp $subTotal");
    if (item.catatan != '-') print("  * Catatan: ${item.catatan}");
  }

  print("==========================");
  print("TOTAL BAYAR: ${totalBayar}");
  print("==========================");

  stdout.write("Konfirmasi Pembayaran & Kirim ke Dapur? (y/n): ");
  String? konfirmasi = stdin.readLineSync()?.toLowerCase() ?? 'n';

  if (konfirmasi == 'y') {
    antreanDapurUtama.enqueue(
      Order(noMeja, namaPemesan, keranjangPesanan, targetWaktu),
    );
    stackUndoKasir.add(
      Order(noMeja, namaPemesan, keranjangPesanan, targetWaktu),
    );

    simpanSemuaAntrean();
    print("\n[SUKSES] Pesanan atas nama ${namaPemesan} dibuatkan!");
  } else {
    print("\n[BATAL] pesanan dibatalkan.");
  }

  print("\nTekan Enter untuk kembali...");
  stdin.readLineSync();
}

void prosesUndoPesanan() {
  bersihkanLayar();
  print("=======================");
  print("     UNDO PESANAN      ");
  print("=======================");

  if (stackUndoKasir.isEmpty) {
    print("\nTidak ada transaksi.");
    print("Tekan Enter untuk kembali...");
    stdin.readLineSync();
    return;
  }

  Order pesananTerakhir = stackUndoKasir.removeLast();
  var daftarAntrean = antreanDapurUtama.toList();
  daftarAntrean.removeWhere(
    (order) =>
        order.noMeja == pesananTerakhir.noMeja &&
        order.namaPemesan == pesananTerakhir.namaPemesan &&
        order.waktuPesan == pesananTerakhir.waktuPesan,
  );

  antreanDapurUtama = Queue<Order>(50);
  for (var order in daftarAntrean) {
    antreanDapurUtama.enqueue(order);
  }


  simpanSemuaAntrean();
  print("Undo berhasil! Data berhasil dihapus.");

  stdout.write("Tekan Enter untuk kembali...");
  stdin.readLineSync();
}
