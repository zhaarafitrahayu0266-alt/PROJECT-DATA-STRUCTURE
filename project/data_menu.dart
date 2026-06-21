import 'dart:io';

import 'file_queue.dart';

enum StatusOrder { waiting, cooking, ready }

class Menu {
  String id;
  String nama;
  int harga;

  Menu(this.id, this.nama, this.harga);
}

class OrderItem {
  Menu pesanMenu;
  int jumlah;
  String catatan;

  OrderItem(this.pesanMenu, this.jumlah, this.catatan);
}

class Order {
  int noMeja;
  String namaPemesan;
  List<OrderItem> itemPesanan; 
  DateTime waktuPesan;
  int targetMemasak;
  StatusOrder status;

  Order(this.noMeja, this.namaPemesan, this.itemPesanan, this.targetMemasak)
    : waktuPesan = DateTime.now(),
      status = StatusOrder.waiting;
}

Queue<Order> antreanDapurUtama = Queue<Order>(50);

List<Order> stackUndoKasir = [];

Map<String, Menu> MenuMakanan = {
  'M01': Menu('M01', 'Nasi Goreng', 13000),
  'M02': Menu('M02', 'Nasi Goreng Jumbo', 16000),
  'M03': Menu('M03', 'Nasi Goreng Udang', 18000),
  'M04': Menu('M04', 'Nasi Goreng Ayam Krispi', 21000),
  'M05': Menu('M05', 'Bakmie Original', 13000),
  'M06': Menu('M06', 'Bakmie Jumbo', 16000),
  'M07': Menu('M07', 'Bakmie Udang', 18000),
  'M08': Menu('M08', 'Bakmie Ayam Krispi', 21000),
  'M09': Menu('M09', 'Capcay', 22000),
  'M10': Menu('M10', 'Fuyunghai', 25000),
  'M11': Menu('M11', 'Koloke', 30000),
};

Map<String, Menu> MenuMinuman = {
  'N01': Menu('N01', 'Es Teh', 3000),
  'N02': Menu('N02', 'Es Jeruk', 5000),
  'N03': Menu('N03', 'Es Susu', 6000),
  'N04': Menu('N04', 'Teh Hangat', 3000),
  'N05': Menu('N05', 'Jeruk Hangat', 4000),
  'N06': Menu('N06', 'Kopi Hitam', 3000),
  'N07': Menu('N07', 'Kopi Susu', 5000),
};

void bersihkanLayar() {
  stdout.write("\x1B[2J\x1B[H");
}

const String FileRumahMakan = 'database_omahmanganpw.csv';

void simpanSemuaAntrean() {
  final file = File(FileRumahMakan);
  StringBuffer isiCsv = StringBuffer();

  isiCsv.writeln(
    'noMeja,namaPemesan,waktuPesan,targetMemasak,status,itemPesanan',
  );

  var daftarAntrean = antreanDapurUtama.toList();

  for (var order in daftarAntrean) {
    List<String> teks = order.itemPesanan.map((item) {
      return '${item.pesanMenu.id}#${item.jumlah}#${item.catatan}';
    }).toList();

    String gabung = teks.join(';');

    isiCsv.writeln(
      '${order.noMeja},${order.namaPemesan},${order.waktuPesan.toIso8601String()},${order.targetMemasak},${order.status.name},$gabung',
    );
  }

  file.writeAsStringSync(isiCsv.toString());
}

void muatDataDariCsv() {
  final file = File(FileRumahMakan);

  if (!file.existsSync()) return;
  List<String> baris = file.readAsLinesSync();
  if (baris.length <= 1) return;

  antreanDapurUtama = Queue<Order>(50); 
  for (int i = 1; i < baris.length; i++) {
    if (baris[i].trim().isEmpty) continue;

    List<String> kolom = baris[i].split(',');

    int noMeja = int.parse(kolom[0]);
    String namaPemesan = kolom[1];
    DateTime waktuPesan = DateTime.parse(kolom[2]);
    int targetMemasak = int.parse(kolom[3]);

    StatusOrder status = StatusOrder.values.firstWhere(
      (e) => e.name.toLowerCase() == kolom[4].toLowerCase(),
      orElse: () => StatusOrder.waiting,
    );

    List<OrderItem> keranjangPesanan = [];
    if (kolom.length > 5 && kolom[5].isNotEmpty) {
      
      List<String> daftarItemString = kolom[5].split(';');
      for (var itemStr in daftarItemString) {
        List<String> detailItem = itemStr.split('#');
        String idMenu = detailItem[0];
        int jumlah = int.parse(detailItem[1]);
        String catatan = detailItem[2];

        Menu? menuTerpilih = MenuMakanan[idMenu] ?? MenuMinuman[idMenu];

        if (menuTerpilih != null) {
          keranjangPesanan.add(OrderItem(menuTerpilih, jumlah, catatan));
        }
      }
    }

    Order orderLama = Order(
      noMeja,
      namaPemesan,
      keranjangPesanan,
      targetMemasak,
    );
    orderLama.waktuPesan = waktuPesan;
    orderLama.status = status;

    antreanDapurUtama.enqueue(orderLama);
  }
}
