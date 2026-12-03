import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

class PetaPage extends StatelessWidget {
  const PetaPage({super.key});

  // Pusat awal peta: Bandar Lampung
  static const LatLng _pusatAwal = LatLng(-5.3826432, 105.2564987);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Peta Lingkungan'),
        backgroundColor: Colors.green.shade700,
        foregroundColor: Colors.white,
      ),
      body: FlutterMap(
        options: MapOptions(initialCenter: _pusatAwal, initialZoom: 17),
        children: [
          TileLayer(
            urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
            userAgentPackageName: 'com.example.eco_map',
          ),
          SimpleAttributionLayer(
            alignment: Alignment.bottomLeft,
            builder: (context) => const Text('OpenStreetMap contributors'),
          ),
        ],
      ),
    );
  }
}
