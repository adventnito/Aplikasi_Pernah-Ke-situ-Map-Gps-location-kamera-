import 'dart:io';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import '../models/wisata.dart';
import '../database/database_helper.dart';
import 'camera_page.dart'; // 🆕 halaman kamera kustom

class AddEditPage extends StatefulWidget {
  final Wisata? wisata;
  const AddEditPage({super.key, this.wisata});

  @override
  State<AddEditPage> createState() => _AddEditPageState();
}

class _AddEditPageState extends State<AddEditPage> {
  final _formKey = GlobalKey<FormState>();
  final _namaController = TextEditingController();
  final _deskripsiController = TextEditingController();
  final _db = DatabaseHelper.instance;
  final _picker = ImagePicker();

  double _rating = 3.0;
  double? _latitude;
  double? _longitude;
  String? _fotoPath;
  bool _isLoadingGPS = false;
  bool _isSaving = false;

  bool get isEdit => widget.wisata != null;

  @override
  void initState() {
    super.initState();
    if (isEdit) {
      _namaController.text = widget.wisata!.nama;
      _deskripsiController.text = widget.wisata!.deskripsi;
      _rating = widget.wisata!.rating;
      _latitude = widget.wisata!.latitude;
      _longitude = widget.wisata!.longitude;
      _fotoPath = widget.wisata!.fotoPath;
    }
  }

  @override
  void dispose() {
    _namaController.dispose();
    _deskripsiController.dispose();
    super.dispose();
  }

  // 🔽 Tampilkan pilihan Kamera (custom) atau Galeri
  Future<void> _pilihFoto() {
    return showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Pilih Sumber Foto',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                // Opsi Kamera (langsung ke halaman kamera full-screen)
                GestureDetector(
                  onTap: () {
                    Navigator.pop(ctx);
                    _openCamera();
                  },
                  child: Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: const Color(0xFF2E7D32).withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(Icons.camera_alt,
                            size: 36, color: Color(0xFF2E7D32)),
                      ),
                      const SizedBox(height: 8),
                      const Text('Kamera',
                          style: TextStyle(fontWeight: FontWeight.w500)),
                    ],
                  ),
                ),
                // Opsi Galeri
                GestureDetector(
                  onTap: () {
                    Navigator.pop(ctx);
                    _openGallery();
                  },
                  child: Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.blue.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(Icons.photo_library,
                            size: 36, color: Colors.blue),
                      ),
                      const SizedBox(height: 8),
                      const Text('Galeri',
                          style: TextStyle(fontWeight: FontWeight.w500)),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (_fotoPath != null)
              TextButton.icon(
                onPressed: () {
                  Navigator.pop(ctx);
                  setState(() => _fotoPath = null);
                },
                icon: const Icon(Icons.delete, color: Colors.red),
                label: const Text('Hapus Foto',
                    style: TextStyle(color: Colors.red)),
              ),
          ],
        ),
      ),
    );
  }

  // 🆕 Buka kamera kustom dengan tombol flip
  Future<void> _openCamera() async {
    try {
      final String? path = await Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const CameraPage()),
      );
      if (path != null) {
        setState(() => _fotoPath = path);
        _showSnackBar('Foto berhasil diambil! 📸');
      }
    } catch (e) {
      _showSnackBar('Gagal membuka kamera: $e', isError: true);
    }
  }

  // 🆕 Buka galeri (tetap pakai image_picker)
  Future<void> _openGallery() async {
    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 80,
        maxWidth: 1080,
      );
      if (image != null) {
        setState(() => _fotoPath = image.path);
        _showSnackBar('Foto dari galeri dipilih! 🖼️');
      }
    } catch (e) {
      _showSnackBar('Gagal mengambil foto dari galeri: $e', isError: true);
    }
  }

  // ⬇️ Metode-metode lain (GPS, simpan, dll.) tetap sama seperti sebelumnya
  Future<void> _ambilLokasi() async {
  setState(() => _isLoadingGPS = true);
  try {
    // Minta permission langsung tanpa cek dulu
    LocationPermission permission = await Geolocator.requestPermission();
    
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      _showSnackBar('Permission lokasi ditolak! Buka Settings HP → Apps → Pernah Ke Situ → Izin → Lokasi → Izinkan', isError: true);
      return;
    }

    // Cek GPS aktif
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      _showSnackBar('GPS tidak aktif! Aktifkan GPS di HP', isError: true);
      return;
    }

    // Ambil posisi dengan timeout
    Position position = await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.low, // ganti ke low dulu untuk test
      timeLimit: const Duration(seconds: 30),
    );

    setState(() {
      _latitude = position.latitude;
      _longitude = position.longitude;
    });

    _showSnackBar('Lokasi berhasil diambil! 📍');
  } on PermissionDeniedException {
    _showSnackBar('Permission ditolak!', isError: true);
  } on LocationServiceDisabledException {
    _showSnackBar('GPS tidak aktif!', isError: true);
  } catch (e) {
    _showSnackBar('Error: $e', isError: true);
  } finally {
    setState(() => _isLoadingGPS = false);
  }
}

  Future<void> _simpan() async {
    if (!_formKey.currentState!.validate()) return;
    if (_latitude == null || _longitude == null) {
      _showSnackBar('Lokasi belum diambil!', isError: true);
      return;
    }
    setState(() => _isSaving = true);
    try {
      final now = DateFormat('dd MMM yyyy, HH:mm').format(DateTime.now());
      if (isEdit) {
        final updated = widget.wisata!.copyWith(
          nama: _namaController.text.trim(),
          deskripsi: _deskripsiController.text.trim(),
          rating: _rating,
          latitude: _latitude,
          longitude: _longitude,
          fotoPath: _fotoPath,
        );
        await _db.updateWisata(updated);
        _showSnackBar('Berhasil diperbarui! ✅');
      } else {
        final baru = Wisata(
          nama: _namaController.text.trim(),
          deskripsi: _deskripsiController.text.trim(),
          rating: _rating,
          latitude: _latitude!,
          longitude: _longitude!,
          tanggalKunjungan: now,
          fotoPath: _fotoPath,
        );
        await _db.insertWisata(baru);
        _showSnackBar('Tempat wisata ditambahkan! 🎉');
      }
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      _showSnackBar('Terjadi kesalahan: $e', isError: true);
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  void _showSnackBar(String msg, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg),
      backgroundColor: isError ? Colors.red : Colors.green,
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(isEdit ? 'Edit Tempat' : 'Tambah Tempat'),
        backgroundColor: const Color(0xFF2E7D32),
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Foto Tempat',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              GestureDetector(
                onTap: _pilihFoto,
                child: Container(
                  width: double.infinity,
                  height: 180,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.grey.shade300, width: 1.5),
                  ),
                  child: _fotoPath != null
                      ? ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Image.file(File(_fotoPath!), fit: BoxFit.cover),
                        )
                      : Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.add_a_photo,
                                size: 48, color: Colors.grey.shade400),
                            const SizedBox(height: 8),
                            Text(
                              'Tap untuk mengambil foto\natau pilih dari galeri',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                  color: Colors.grey.shade500, fontSize: 13),
                            ),
                          ],
                        ),
                ),
              ),
              if (_fotoPath != null)
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton.icon(
                    onPressed: _pilihFoto,
                    icon: const Icon(Icons.edit, size: 16),
                    label: const Text('Ganti Foto'),
                    style: TextButton.styleFrom(
                        foregroundColor: const Color(0xFF2E7D32)),
                  ),
                ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _namaController,
                decoration: const InputDecoration(
                  labelText: 'Nama Tempat Wisata *',
                  hintText: 'Contoh: Pantai Papuma',
                  prefixIcon: Icon(Icons.place),
                  border: OutlineInputBorder(),
                ),
                validator: (val) {
                  if (val == null || val.trim().isEmpty) return 'Nama tidak boleh kosong';
                  if (val.trim().length < 3) return 'Nama minimal 3 karakter';
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _deskripsiController,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Deskripsi / Catatan *',
                  hintText: 'Ceritakan pengalaman kamu di sana...',
                  prefixIcon: Icon(Icons.notes),
                  border: OutlineInputBorder(),
                ),
                validator: (val) {
                  if (val == null || val.trim().isEmpty) return 'Deskripsi tidak boleh kosong';
                  if (val.trim().length < 5) return 'Deskripsi minimal 5 karakter';
                  return null;
                },
              ),
              const SizedBox(height: 20),
              const Text('Rating Tempat',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              RatingBar.builder(
                initialRating: _rating,
                minRating: 1,
                direction: Axis.horizontal,
                allowHalfRating: true,
                itemCount: 5,
                itemPadding: const EdgeInsets.symmetric(horizontal: 4),
                itemBuilder: (context, _) =>
                    const Icon(Icons.star, color: Colors.amber),
                onRatingUpdate: (rating) => setState(() => _rating = rating),
              ),
              const SizedBox(height: 20),
              const Text('Lokasi GPS',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: _isLoadingGPS ? null : _ambilLokasi,
                  icon: _isLoadingGPS
                      ? const SizedBox(
                          width: 18, height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2))
                      : const Icon(Icons.gps_fixed),
                  label: Text(_isLoadingGPS
                      ? 'Mengambil lokasi...'
                      : 'Ambil Lokasi GPS'),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    side: const BorderSide(color: Color(0xFF2E7D32)),
                    foregroundColor: const Color(0xFF2E7D32),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              if (_latitude != null && _longitude != null)
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.green.shade50,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.green.shade200),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.check_circle, color: Colors.green, size: 20),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Lat: ${_latitude!.toStringAsFixed(6)}\nLng: ${_longitude!.toStringAsFixed(6)}',
                          style: const TextStyle(fontSize: 13, color: Colors.green),
                        ),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _isSaving ? null : _simpan,
                  icon: _isSaving
                      ? const SizedBox(
                          width: 18, height: 18,
                          child: CircularProgressIndicator(
                              strokeWidth: 2, color: Colors.white))
                      : Icon(isEdit ? Icons.save : Icons.add_location),
                  label: Text(
                    _isSaving
                        ? 'Menyimpan...'
                        : isEdit
                            ? 'Simpan Perubahan'
                            : 'Tambahkan Tempat',
                    style: const TextStyle(fontSize: 16),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF2E7D32),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8)),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}