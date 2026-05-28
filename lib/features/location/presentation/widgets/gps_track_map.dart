import 'package:flutter/material.dart';

import 'package:flutter_map/flutter_map.dart';

import 'package:latlong2/latlong.dart';

import '../../domain/entities/location_entity.dart';

class GpsTrackMap extends StatelessWidget {

  final LocationEntity? currentLocation;

  final List<LocationEntity> locationHistory;

  // ⭐ NUEVO: historial guardado en Drift
  final List<LocationEntity> driftHistory;

  const GpsTrackMap({
    super.key,
    required this.currentLocation,
    required this.locationHistory,

    // ⭐ NUEVO
    this.driftHistory = const [],
  });

  @override
  Widget build(BuildContext context) {

    // ==========================================================
    // SI NO HAY UBICACIÓN
    // ==========================================================

    if (currentLocation == null) {

      return Container(

        height: 300,

        decoration: BoxDecoration(

          borderRadius: BorderRadius.circular(16),

          color: Colors.grey.shade200,
        ),

        child: const Center(

          child: Text(
            'Sin ubicación GPS',
          ),
        ),
      );
    }

    // ==========================================================
    // UBICACIÓN ACTUAL
    // ==========================================================

    final currentLatLng = LatLng(
      currentLocation!.latitude,
      currentLocation!.longitude,
    );

    // ==========================================================
    // RUTA ACTUAL (AZUL)
    // ==========================================================

    final currentRoute = locationHistory.map((e) {

      return LatLng(
        e.latitude,
        e.longitude,
      );

    }).toList();

    // ==========================================================
    // RUTA HISTÓRICA DRIFT (GRIS)
    // ==========================================================

    final driftRoute = driftHistory.map((e) {

      return LatLng(
        e.latitude,
        e.longitude,
      );

    }).toList();

    return SizedBox(

      height: 300,

      child: ClipRRect(

        borderRadius: BorderRadius.circular(16),

        child: FlutterMap(

          options: MapOptions(

            initialCenter: currentLatLng,

            initialZoom: 15,
          ),

          children: [

            // ==================================================
            // MAPA BASE
            // ==================================================

            TileLayer(

              urlTemplate:
                  'https://tile.openstreetmap.org/{z}/{x}/{y}.png',

              userAgentPackageName:
                  'com.example.artesanias_andinas',
            ),

            // ==================================================
            // RUTA HISTÓRICA DRIFT (GRIS)
            // ==================================================

            if (driftRoute.length >= 2)

              PolylineLayer(

                polylines: [

                  Polyline(

                    points: driftRoute,

                    strokeWidth: 4,

                    color: Colors.grey,
                  ),
                ],
              ),

            // ==================================================
            // RUTA ACTUAL (AZUL)
            // ==================================================

            if (currentRoute.length >= 2)

              PolylineLayer(

                polylines: [

                  Polyline(

                    points: currentRoute,

                    strokeWidth: 5,

                    color: Colors.blue,
                  ),
                ],
              ),

            // ==================================================
            // MARCADOR ACTUAL
            // ==================================================

            MarkerLayer(

              markers: [

                Marker(

                  point: currentLatLng,

                  width: 50,

                  height: 50,

                  child: const Icon(

                    Icons.location_pin,

                    color: Colors.red,

                    size: 40,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}