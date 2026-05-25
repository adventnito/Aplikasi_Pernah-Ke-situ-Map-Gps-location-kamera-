import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../models/wisata.dart';

class MapPage extends StatefulWidget {
  final List<Wisata> daftarWisata;
  final Wisata? focusWisata;

  const MapPage({super.key, required this.daftarWisata, this.focusWisata});

  @override
  State<MapPage> createState() => _MapPageState();
}

class _MapPageState extends State<MapPage> {
  final MapController _mapController = MapController();
  Wisata? _selectedWisata;

  LatLng get _initialCenter {
    if (widget.focusWisata != null)
      return LatLng(widget.focusWisata!.latitude, widget.focusWisata!.longitude);
    if (widget.daftarWisata.isNotEmpty)
      return LatLng(widget.daftarWisata.first.latitude, widget.daftarWisata.first.longitude);
    return const LatLng(-2.5, 118.0);
  }

  double get _initialZoom => widget.focusWisata != null ? 15.0 : 5.0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Peta Wisataku'),
        backgroundColor: const Color(0xFF2E7D32),
        foregroundColor: Colors.white,
      ),
      body: Stack(children: [
        FlutterMap(
          mapController: _mapController,
          options: MapOptions(
            initialCenter: _initialCenter,
            initialZoom: _initialZoom,
            onTap: (_, __) => setState(() => _selectedWisata = null),
          ),
          children: [
            TileLayer(
              urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
              userAgentPackageName: 'com.example.pernah_ke_situ',
            ),
            MarkerLayer(
              markers: widget.daftarWisata.map((wisata) {
                final isSelected = _selectedWisata?.id == wisata.id;
                return Marker(
                  point: LatLng(wisata.latitude, wisata.longitude),
                  width: 40, height: 40,
                  child: GestureDetector(
                    onTap: () {
                      setState(() => _selectedWisata = wisata);
                      _mapController.move(LatLng(wisata.latitude, wisata.longitude), 15.0);
                    },
                    child: Icon(Icons.location_pin,
                        color: isSelected ? Colors.orange : const Color(0xFF2E7D32),
                        size: isSelected ? 44 : 36,
                        shadows: const [Shadow(blurRadius: 4, color: Colors.black38)]),
                  ),
                );
              }).toList(),
            ),
          ],
        ),
        if (_selectedWisata != null)
          Positioned(
            bottom: 20, left: 16, right: 16,
            child: Card(
              elevation: 8,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
                  Row(children: [
                    const Icon(Icons.place, color: Color(0xFF2E7D32), size: 20),
                    const SizedBox(width: 6),
                    Expanded(child: Text(_selectedWisata!.nama,
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold))),
                    IconButton(
                      icon: const Icon(Icons.close, size: 18),
                      onPressed: () => setState(() => _selectedWisata = null),
                      padding: EdgeInsets.zero, constraints: const BoxConstraints(),
                    ),
                  ]),
                  const SizedBox(height: 4),
                  Text(_selectedWisata!.deskripsi,
                      style: const TextStyle(fontSize: 13, color: Colors.grey),
                      maxLines: 2, overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 6),
                  Row(children: [
                    const Icon(Icons.star, color: Colors.amber, size: 16),
                    const SizedBox(width: 4),
                    Text('${_selectedWisata!.rating}', style: const TextStyle(fontSize: 13)),
                    const Spacer(),
                    const Icon(Icons.calendar_today, size: 14, color: Colors.grey),
                    const SizedBox(width: 4),
                    Text(_selectedWisata!.tanggalKunjungan,
                        style: const TextStyle(fontSize: 12, color: Colors.grey)),
                  ]),
                ]),
              ),
            ),
          ),
        Positioned(
          top: 10, left: 16, right: 16,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.9),
              borderRadius: BorderRadius.circular(20),
              boxShadow: const [BoxShadow(blurRadius: 4, color: Colors.black26)],
            ),
            child: Text('📍 ${widget.daftarWisata.length} tempat wisata tersimpan',
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
          ),
        ),
      ]),
    );
  }
}