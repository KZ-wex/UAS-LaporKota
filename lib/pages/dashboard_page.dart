
import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';

import 'login_page.dart';
import '../services/api_service.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage>
    with SingleTickerProviderStateMixin {
  final ApiService _apiService = ApiService();
  late final TabController _tabController;

  bool _isLoading = true;
  List<Map<String, dynamic>> _allLaporan = [];
  List<Map<String, dynamic>> _filteredLaporan = [];
  final _searchController = TextEditingController();

  final _formKey = GlobalKey<FormState>();
  final _judulController = TextEditingController();
  final _deskripsiController = TextEditingController();
  // 1. Controller untuk Latitude dan Longitude ditambahkan
  final _latController = TextEditingController();
  final _lngController = TextEditingController();
  bool _isSubmitting = false;

  XFile? _imageFile;
  Uint8List? _imageBytes;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _refreshLaporan();
    _searchController.addListener(_filterLaporan);
    _tabController.addListener(() {
      setState(() {});
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    _judulController.dispose();
    _deskripsiController.dispose();
    _searchController.dispose();
    // 2. Controller baru di-dispose untuk mencegah memory leak
    _latController.dispose();
    _lngController.dispose();
    super.dispose();
  }

  Future<void> _refreshLaporan() async {
    setState(() {
      _isLoading = true;
    });
    try {
      final data = await _apiService.getLaporan();
      setState(() {
        _allLaporan = data;
        _filteredLaporan = data;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString()), backgroundColor: Colors.red),
        );
      }
    }
  }

  void _filterLaporan() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      _filteredLaporan = _allLaporan.where((laporan) {
        final judul = laporan['judul'].toString().toLowerCase();
        final deskripsi = laporan['deskripsi'].toString().toLowerCase();
        return judul.contains(query) || deskripsi.contains(query);
      }).toList();
    });
  }
  
  Future<void> _pilihGambar() async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.gallery);

    if (image != null) {
      if (kIsWeb) {
        final bytes = await image.readAsBytes();
        setState(() {
          _imageFile = image;
          _imageBytes = bytes;
        });
      } else {
        setState(() {
          _imageFile = image;
        });
      }
    }
  }

  void _resetForm() {
    _formKey.currentState?.reset();
    _judulController.clear();
    _deskripsiController.clear();
    // 3. Form koordinat di-reset
    _latController.clear();
    _lngController.clear();
    setState(() {
      _imageFile = null;
      _imageBytes = null;
    });
  }

  Future<void> _submitLaporan() async {
    if (!_formKey.currentState!.validate()) return;
    
    setState(() { _isSubmitting = true; });
    await _apiService.addLaporan(
      _judulController.text,
      _deskripsiController.text,
    );
    await Future.delayed(const Duration(seconds: 1));
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Mode Demo: Laporan berhasil dikirim!'),
          backgroundColor: Colors.green,
        ),
      );
      _resetForm();
      _tabController.animateTo(0);
    }
    setState(() { _isSubmitting = false; });
  }

  Future<void> _logout() async {
    await FirebaseAuth.instance.signOut();
    if (mounted) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const LoginPage()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF0F2F5),
      appBar: AppBar(
        title: const Text('LaporKota', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 24)),
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF0D47A1),
        elevation: 1,
        shadowColor: Colors.grey.withOpacity(0.5),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Keluar',
            onPressed: _logout,
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          labelColor: const Color(0xFF0D47A1),
          unselectedLabelColor: Colors.grey[600],
          indicatorColor: Colors.orange,
          indicatorWeight: 3.0,
          tabs: const [
            Tab(icon: Icon(Icons.list_alt_rounded), text: "Laporan"),
            Tab(icon: Icon(Icons.add_location_alt_rounded), text: "Buat Baru"),
          ],
        ),
      ),
      floatingActionButton: _tabController.index == 0
          ? FloatingActionButton.extended(
              onPressed: () => _tabController.animateTo(1),
              backgroundColor: Colors.orange,
              icon: const Icon(Icons.edit_note_rounded),
              label: const Text("Buat Laporan"),
            )
          : null,
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildLaporanList(),
          _buildCreateReportForm(),
        ],
      ),
    );
  }

  Widget _buildLaporanList() {
    // Widget ini tidak berubah
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: TextField(
            controller: _searchController,
            decoration: InputDecoration(
              hintText: 'Cari berdasarkan judul atau deskripsi...',
              prefixIcon: const Icon(Icons.search),
              filled: true,
              fillColor: Colors.white,
              contentPadding: const EdgeInsets.symmetric(vertical: 10.0, horizontal: 15.0),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(30.0),
                borderSide: BorderSide.none,
              ),
            ),
          ),
        ),
        Expanded(
          child: _isLoading
              ? const Center(child: CircularProgressIndicator())
              : RefreshIndicator(
                  onRefresh: _refreshLaporan,
                  child: _filteredLaporan.isEmpty
                      ? Center(
                          child: Text(
                            _searchController.text.isEmpty
                                ? "Belum ada laporan."
                                : "Laporan tidak ditemukan.",
                            style: const TextStyle(color: Colors.grey),
                          ),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.fromLTRB(16, 8, 16, 80),
                          itemCount: _filteredLaporan.length,
                          itemBuilder: (context, index) {
                            final item = _filteredLaporan[index];
                            final lokasi = item['lokasi'] as Map<String, dynamic>? ?? {};
                            final lat = lokasi['lat'] ?? '-';
                            final lng = lokasi['lng'] ?? '-';

                            return Card(
                              margin: const EdgeInsets.only(bottom: 12),
                              elevation: 2,
                              shadowColor: Colors.black.withOpacity(0.1),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              child: Padding(
                                padding: const EdgeInsets.all(12.0),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(8.0),
                                      child: Image.network(
                                        item['imageUrl'] ?? '',
                                        width: 80,
                                        height: 80,
                                        fit: BoxFit.cover,
                                        errorBuilder: (context, error, stackTrace) => 
                                          Container(width: 80, height: 80, color: Colors.grey[200], child: const Icon(Icons.broken_image, color: Colors.grey)),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(item['judul'] ?? 'Tanpa Judul', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                                          const SizedBox(height: 4),
                                          Text(item['deskripsi'] ?? 'Tanpa deskripsi', maxLines: 2, overflow: TextOverflow.ellipsis),
                                          const SizedBox(height: 6),
                                          Text(
                                            'Lokasi: $lat, $lng',
                                            style: TextStyle(fontSize: 12, color: Colors.grey.shade600, fontStyle: FontStyle.italic),
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    _buildStatusChip(item['status'] ?? 'Baru'),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                ),
        ),
      ],
    );
  }

  // 4. Widget form diubah untuk menambahkan input koordinat
  Widget _buildCreateReportForm() {
    return Form(
      key: _formKey,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextFormField(
              controller: _judulController,
              decoration: const InputDecoration(labelText: 'Judul Laporan', border: OutlineInputBorder()),
              validator: (value) => value!.trim().isEmpty ? 'Judul tidak boleh kosong' : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _deskripsiController,
              decoration: const InputDecoration(labelText: 'Deskripsi Detail', border: OutlineInputBorder()),
              maxLines: 4,
              validator: (value) => value!.trim().isEmpty ? 'Deskripsi tidak boleh kosong' : null,
            ),
            const SizedBox(height: 16),
            // Baris baru untuk input Latitude dan Longitude
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _latController,
                    decoration: const InputDecoration(labelText: 'Latitude', border: OutlineInputBorder()),
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    // Validasi sederhana untuk demo
                    validator: (value) => value!.trim().isEmpty ? 'Wajib diisi' : null,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: TextFormField(
                    controller: _lngController,
                    decoration: const InputDecoration(labelText: 'Longitude', border: OutlineInputBorder()),
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    validator: (value) => value!.trim().isEmpty ? 'Wajib diisi' : null,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            const Text("Foto Bukti (Opsional untuk Demo)", style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            _buildImagePickerWidget(),
            const SizedBox(height: 24),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)
              ),
              onPressed: _isSubmitting ? null : _submitLaporan,
              child: _isSubmitting 
                  ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 3)) 
                  : const Text("KIRIM LAPORAN"),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildImagePickerWidget() {
    // Widget ini tidak berubah
    return GestureDetector(
      onTap: _pilihGambar,
      child: Container(
        height: 200,
        decoration: BoxDecoration(
          color: Colors.grey[200],
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.shade400, width: 1),
        ),
        child: _imageFile == null
            ? const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.camera_alt_outlined, size: 50, color: Colors.grey),
                    SizedBox(height: 8),
                    Text("Ketuk untuk memilih gambar", style: TextStyle(color: Colors.grey)),
                  ],
                ),
              )
            : Stack(
                fit: StackFit.expand,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: kIsWeb && _imageBytes != null
                        ? Image.memory(_imageBytes!, fit: BoxFit.cover)
                        : Image.file(File(_imageFile!.path), fit: BoxFit.cover),
                  ),
                  Positioned(
                    top: 8,
                    right: 8,
                    child: InkWell(
                      onTap: () => setState(() { _imageFile = null; _imageBytes = null; }),
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: const BoxDecoration(color: Colors.black54, shape: BoxShape.circle),
                        child: const Icon(Icons.close, color: Colors.white, size: 18),
                      ),
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  Widget _buildStatusChip(String status) {
    // Widget ini tidak berubah
    Color chipColor;
    switch (status.toLowerCase()) {
      case 'selesai':
        chipColor = Colors.green.shade100;
        break;
      case 'diproses':
        chipColor = Colors.orange.shade100;
        break;
      default:
        chipColor = Colors.blue.shade100;
    }
    return Chip(
      label: Text(status), 
      backgroundColor: chipColor,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
    );
  }
}
