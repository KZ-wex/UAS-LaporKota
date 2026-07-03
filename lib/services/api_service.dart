
import 'dart:async';
import 'package:flutter/foundation.dart';

class ApiService {
  // Data dummy diperbanyak menjadi 10 item untuk keperluan demo
  final List<Map<String, dynamic>> _dummyLaporan = [
    {
      "id": 1,
      "judul": "Jalan Berlubang di Jl. Sudirman",
      "deskripsi": "Ada banyak lubang besar di dekat halte bus, sangat membahayakan pengendara motor.",
      "status": "Diproses",
      "imageUrl": "https://asset.kompas.com/crops/OQe9gJPA_FR1y9bs2dO_2s3_PlM=/0x0:1000x667/750x500/data/photo/2023/04/28/644b9a117a581.jpg",
      "lokasi": {"lat": -6.225, "lng": 106.822}
    },
    {
      "id": 2,
      "judul": "Tumpukan Sampah Liar",
      "deskripsi": "Sampah sudah menumpuk selama seminggu di dekat Pasar Minggu dan menimbulkan bau tidak sedap.",
      "status": "Selesai",
      "imageUrl": "https://asset.kompas.com/crops/L4g_qV0SOJW4D_0e-vFGf_4u_Wo=/0x0:1000x667/750x500/data/photo/2023/05/29/64740263a207a.jpg",
      "lokasi": {"lat": -6.288, "lng": 106.841}
    },
    {
      "id": 3,
      "judul": "Lampu Jalan Padam di Taman Kota",
      "deskripsi": "Seluruh lampu di area taman kota padam, membuat area menjadi gelap dan rawan kejahatan.",
      "status": "Baru",
      "imageUrl": "https://cdn-2.tstatic.net/tribunnews/foto/bank/images/ilustrasi-lampu-jalan_20171227_213303.jpg",
      "lokasi": {"lat": -6.175, "lng": 106.827}
    },
    {
      "id": 4,
      "judul": "Parkir Liar di Bahu Jalan",
      "deskripsi": "Banyak mobil parkir sembarangan di sepanjang Jalan Gatot Subroto, menyebabkan kemacetan parah.",
      "status": "Baru",
      "imageUrl": "https://cdn-2.tstatic.net/jakarta/foto/bank/images/parkir-liar-di-jalan-jatinegara-barat-kamis-2282019.jpg",
      "lokasi": {"lat": -6.229, "lng": 106.845}
    },
    {
      "id": 5,
      "judul": "Genangan Air Setelah Hujan",
      "deskripsi": "Terjadi genangan air setinggi 30 cm di depan Mall Kelapa Gading setelah hujan sebentar.",
      "status": "Diproses",
      "imageUrl": "https://cdn0-production-images-kly.akamaized.net/f-RVz13J716T_c1K2tsUvN4wHNc=/1200x675/smart/filters:quality(75):strip_icc():format(jpeg)/kly-media-production/medias/4054238/original/064278900_1655181710-20220614-Banjir-Drainase-Buruk-Jakarta-Angga-4.jpg",
      "lokasi": {"lat": -6.158, "lng": 106.908}
    },
    {
      "id": 6,
      "judul": "Trotoar Rusak dan Berbahaya",
      "deskripsi": "Paving block di trotoar depan Stasiun Tanah Abang banyak yang pecah dan hilang.",
      "status": "Selesai",
      "imageUrl": "https://cdn.antaranews.com/cache/800x533/2023/02/09/WhatsApp-Image-2023-02-09-at-15.01.59.jpeg",
      "lokasi": {"lat": -6.186, "lng": 106.814}
    },
    {
      "id": 7,
      "judul": "Vandalisme di Tembok Underpass",
      "deskripsi": "Banyak coretan dan grafiti tidak senonoh di tembok Underpass Manggarai.",
      "status": "Baru",
      "imageUrl": "https://img.beritasatu.com/cache/beritasatu/600x350-2/1622384950.jpg",
      "lokasi": {"lat": -6.208, "lng": 106.849}
    },
    {
      "id": 8,
      "judul": "Pohon Tumbang Menutupi Jalan",
      "deskripsi": "Sebuah pohon besar tumbang di Jalan Radio Dalam, lalu lintas macet total.",
      "status": "Selesai",
      "imageUrl": "https://cdn-2.tstatic.net/bali/foto/bank/images/pohon-tumbang-di-jalan-raya-gunung-agung-denpasar-utara-pada-kamis-23-desember-2021.jpg",
      "lokasi": {"lat": -6.257, "lng": 106.782}
    },
    {
      "id": 9,
      "judul": "Fasilitas Halte Bus Rusak",
      "deskripsi": "Atap dan kursi di Halte Busway Cawang UKI rusak parah dan tidak bisa digunakan.",
      "status": "Diproses",
      "imageUrl": "https://cdn.idntimes.com/content-images/post/20191008/72005072-140596957134812-328639536856214197-n-c03531b285749a035a11fa35824c8cf7.jpg",
      "lokasi": {"lat": -6.246, "lng": 106.871}
    },
    {
      "id": 10,
      "judul": "Pengemis Memaksa di Lampu Merah",
      "deskripsi": "Di perempatan Kuningan, ada pengemis yang memaksa dan mengetuk-ngetuk kaca mobil.",
      "status": "Baru",
      "imageUrl": "https://awsimages.detik.net.id/community/media/visual/2023/03/30/pengemis-di-perempatan-kuningan-jaksel-yang-viral-karena-memaksa-minta-sedekah-ditangkap_169.jpeg?w=700&q=90",
      "lokasi": {"lat": -6.223, "lng": 106.829}
    }
  ];

  // Fungsi ini sekarang akan selalu mengembalikan data dummy untuk keperluan demo.
  Future<List<Map<String, dynamic>>> getLaporan() async {
    // Menimulasikan sedikit jeda jaringan agar terlihat seperti mengambil data sungguhan
    await Future.delayed(const Duration(milliseconds: 500));
    return _dummyLaporan;
  }

  // Fungsi ini tidak akan melakukan apa-apa agar tidak error saat demo
  Future<void> addLaporan(String judul, String deskripsi, {String? imageUrl}) async {
    debugPrint("Mode Demo: addLaporan dipanggil tetapi tidak melakukan aksi.");
    await Future.delayed(const Duration(seconds: 1));
    return;
  }
}
