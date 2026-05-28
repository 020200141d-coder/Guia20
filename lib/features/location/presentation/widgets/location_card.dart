import 'package:flutter/material.dart';

import '../../domain/entities/location_entity.dart';

class LocationCard extends StatelessWidget {

  final LocationEntity? location;

  const LocationCard({
    super.key,
    required this.location,
  });

  @override
  Widget build(BuildContext context) {

    if (location == null) {

      return const Card(

        child: Padding(
          padding: EdgeInsets.all(16),

          child: Text(
            'No hay ubicación disponible',
          ),
        ),
      );
    }

    return Card(

      elevation: 4,

      child: Padding(

        padding: const EdgeInsets.all(16),

        child: Column(
          crossAxisAlignment:
              CrossAxisAlignment.start,

          children: [

            /// =====================================================
            /// TÍTULO
            /// =====================================================
            const Text(
              'Información GPS',

              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 16),

            /// =====================================================
            /// LATITUD
            /// =====================================================
            Text(
              'Latitud: '
              '${location!.latitude}',
            ),

            /// =====================================================
            /// LONGITUD
            /// =====================================================
            Text(
              'Longitud: '
              '${location!.longitude}',
            ),

            /// =====================================================
            /// PRECISIÓN
            /// =====================================================
            Text(
              'Precisión: '
              '${location!.accuracy?.toStringAsFixed(2) ?? '-'} m',
            ),

            /// =====================================================
            /// ALTITUD
            /// =====================================================
            Text(
              'Altitud: '
              '${location!.altitude?.toStringAsFixed(2) ?? '-'} m',
            ),

            /// =====================================================
            /// VELOCIDAD
            /// =====================================================
            Text(
              'Velocidad: '
              '${location!.speed?.toStringAsFixed(2) ?? '-'} m/s',
            ),

            const SizedBox(height: 10),

            /// =====================================================
            /// ESTADO GPS
            /// =====================================================
            Row(

              children: [

                Icon(
                  location!.isAccurate
                      ? Icons.gps_fixed
                      : Icons.gps_off,

                  color: location!.isAccurate
                      ? Colors.green
                      : Colors.red,
                ),

                const SizedBox(width: 8),

                Text(
                  location!.isAccurate
                      ? 'GPS preciso'
                      : 'GPS impreciso',
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}