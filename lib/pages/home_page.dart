import 'dart:io';
import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import '../models/wisata.dart';
import 'add_edit_page.dart';
import 'map_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _db = DatabaseHelper.instance;
  List<Wisata> _daftarWisata = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  @override
  void dispose() {
    _db.close();
    super.dispose();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    final data = await _db.getAllWisata();
    setState(() {
      _daftarWisata = data;
      _isLoading = false;
    });
  }

  Future<void> _hapusWisata(Wisata wisata) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Tempat?'),
        content: Text('"${wisata.nama}" akan dihapus.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Batal')),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (confirm == true) {
      await _db.deleteWisata(wisata.id!);
      _loadData();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('"${wisata.nama}" berhasil dihapus'),
          backgroundColor: Colors.red,
        ));
      }
    }
  }

  Future<void> _tambahWisata() async {
    final result = await Navigator.push<bool>(
      context, MaterialPageRoute(builder: (_) => const AddEditPage()));
    if (result == true) _loadData();
  }

  Future<void> _editWisata(Wisata wisata) async {
    final result = await Navigator.push<bool>(
      context, MaterialPageRoute(builder: (_) => AddEditPage(wisata: wisata)));
    if (result == true) _loadData();
  }

  void _bukaPeta() {
    Navigator.push(context,
        MaterialPageRoute(builder: (_) => MapPage(daftarWisata: _daftarWisata)));
  }

  void _lihatDiPeta(Wisata wisata) {
    Navigator.push(context,
        MaterialPageRoute(builder: (_) => MapPage(daftarWisata: _daftarWisata, focusWisata: wisata)));
  }

  Widget _buildRatingStars(double rating) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(5, (i) {
        if (i < rating.floor()) return const Icon(Icons.star, color: Colors.amber, size: 14);
        if (i < rating) return const Icon(Icons.star_half, color: Colors.amber, size: 14);
        return const Icon(Icons.star_border, color: Colors.amber, size: 14);
      }),
    );
  }

  Widget _buildFoto(Wisata wisata) {
    if (wisata.fotoPath != null && wisata.fotoPath!.isNotEmpty) {
      return ClipRRect(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
        child: Image.file(File(wisata.fotoPath!),
            height: 150, width: double.infinity, fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => _fotoPlaceholder()),
      );
    }
    return _fotoPlaceholder();
  }

  Widget _fotoPlaceholder() {
    return Container(
      height: 100,
      decoration: BoxDecoration(
        color: Colors.green.shade50,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
      ),
      child: Center(child: Icon(Icons.landscape, size: 48, color: Colors.green.shade200)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: AppBar(
        title: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Pernah Ke Situ', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
          Text('Jurnal Wisatamu', style: TextStyle(fontSize: 12, color: Colors.white70)),
        ]),
        backgroundColor: const Color(0xFF2E7D32),
        foregroundColor: Colors.white,
        actions: [
          if (_daftarWisata.isNotEmpty)
            IconButton(icon: const Icon(Icons.map), onPressed: _bukaPeta),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _daftarWisata.isEmpty
              ? Center(
                  child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                    Icon(Icons.travel_explore, size: 80, color: Colors.grey.shade300),
                    const SizedBox(height: 16),
                    Text('Belum ada tempat wisata',
                        style: TextStyle(fontSize: 18, color: Colors.grey.shade500, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    Text('Tap tombol + untuk menambahkan',
                        style: TextStyle(color: Colors.grey.shade400)),
                    const SizedBox(height: 24),
                    ElevatedButton.icon(
                      onPressed: _tambahWisata,
                      icon: const Icon(Icons.add_location),
                      label: const Text('Tambah Sekarang'),
                      style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF2E7D32), foregroundColor: Colors.white),
                    ),
                  ]),
                )
              : Column(children: [
                  Container(
                    margin: const EdgeInsets.all(12),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    decoration: BoxDecoration(
                        color: const Color(0xFF2E7D32), borderRadius: BorderRadius.circular(12)),
                    child: Row(children: [
                      const Icon(Icons.travel_explore, color: Colors.white, size: 28),
                      const SizedBox(width: 12),
                      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text('${_daftarWisata.length} Tempat Dikunjungi',
                            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                        const Text('Tap ikon peta untuk lihat semua',
                            style: TextStyle(color: Colors.white70, fontSize: 12)),
                      ]),
                      const Spacer(),
                      IconButton(icon: const Icon(Icons.map, color: Colors.white), onPressed: _bukaPeta),
                    ]),
                  ),
                  Expanded(
                    child: RefreshIndicator(
                      onRefresh: _loadData,
                      child: ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        itemCount: _daftarWisata.length,
                        itemBuilder: (ctx, i) {
                          final wisata = _daftarWisata[i];
                          return Card(
                            margin: const EdgeInsets.only(bottom: 12),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            elevation: 2,
                            clipBehavior: Clip.antiAlias,
                            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                              _buildFoto(wisata),
                              Padding(
                                padding: const EdgeInsets.all(12),
                                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                  Row(children: [
                                    const Icon(Icons.place, color: Color(0xFF2E7D32), size: 18),
                                    const SizedBox(width: 4),
                                    Expanded(child: Text(wisata.nama,
                                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold))),
                                    PopupMenuButton<String>(
                                      onSelected: (val) {
                                        if (val == 'edit') _editWisata(wisata);
                                        if (val == 'hapus') _hapusWisata(wisata);
                                        if (val == 'peta') _lihatDiPeta(wisata);
                                      },
                                      itemBuilder: (_) => [
                                        const PopupMenuItem(value: 'peta',
                                            child: Row(children: [Icon(Icons.map, color: Color(0xFF2E7D32), size: 18), SizedBox(width: 8), Text('Lihat di Peta')])),
                                        const PopupMenuItem(value: 'edit',
                                            child: Row(children: [Icon(Icons.edit, color: Colors.blue, size: 18), SizedBox(width: 8), Text('Edit')])),
                                        const PopupMenuItem(value: 'hapus',
                                            child: Row(children: [Icon(Icons.delete, color: Colors.red, size: 18), SizedBox(width: 8), Text('Hapus')])),
                                      ],
                                    ),
                                  ]),
                                  const SizedBox(height: 4),
                                  Text(wisata.deskripsi,
                                      style: const TextStyle(fontSize: 13, color: Colors.black54),
                                      maxLines: 2, overflow: TextOverflow.ellipsis),
                                  const SizedBox(height: 8),
                                  Row(children: [
                                    _buildRatingStars(wisata.rating),
                                    const SizedBox(width: 4),
                                    Text('(${wisata.rating})', style: const TextStyle(fontSize: 12, color: Colors.grey)),
                                    const Spacer(),
                                    const Icon(Icons.access_time, size: 13, color: Colors.grey),
                                    const SizedBox(width: 4),
                                    Text(wisata.tanggalKunjungan, style: const TextStyle(fontSize: 12, color: Colors.grey)),
                                  ]),
                                  const SizedBox(height: 8),
                                  SizedBox(
                                    width: double.infinity,
                                    child: OutlinedButton.icon(
                                      onPressed: () => _lihatDiPeta(wisata),
                                      icon: const Icon(Icons.map, size: 16),
                                      label: const Text('Lihat di Peta', style: TextStyle(fontSize: 13)),
                                      style: OutlinedButton.styleFrom(
                                        foregroundColor: const Color(0xFF2E7D32),
                                        side: const BorderSide(color: Color(0xFF2E7D32)),
                                        padding: const EdgeInsets.symmetric(vertical: 6),
                                      ),
                                    ),
                                  ),
                                ]),
                              ),
                            ]),
                          );
                        },
                      ),
                    ),
                  ),
                ]),
      floatingActionButton: FloatingActionButton(
        onPressed: _tambahWisata,
        backgroundColor: const Color(0xFF2E7D32),
        foregroundColor: Colors.white,
        child: const Icon(Icons.add_location_alt),
      ),
    );
  }
}