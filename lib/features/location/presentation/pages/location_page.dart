import 'package:flutter/material.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../controllers/location_providers.dart';

import '../widgets/location_card.dart';

import '../widgets/gps_track_map.dart';

class LocationPage extends ConsumerWidget {

  const LocationPage({super.key});

  @override
  Widget build(
    BuildContext context,
    WidgetRef ref,
  ) {

    final state =
        ref.watch(locationControllerProvider);

    final controller =
        ref.read(
          locationControllerProvider.notifier,
        );

    // =====================================================
    // HISTORIAL DRIFT
    // =====================================================

    final driftHistoryAsync =
        ref.watch(locationHistoryDriftProvider);

    return Scaffold(

      appBar: AppBar(
        title: const Text(
          'Tracking GPS en Tiempo Real',
        ),
      ),

      body: SingleChildScrollView(

        padding: const EdgeInsets.all(16),

        child: Column(

          crossAxisAlignment:
              CrossAxisAlignment.start,

          children: [

            /// =====================================================
            /// LOADING
            /// =====================================================
            if (state.loading)

              const Center(
                child:
                    CircularProgressIndicator(),
              ),

            /// =====================================================
            /// ERROR
            /// =====================================================
            if (state.errorMessage != null)

              Padding(

                padding:
                    const EdgeInsets.only(
                  bottom: 16,
                ),

                child: Text(
                  state.errorMessage!,

                  style: const TextStyle(
                    color: Colors.red,
                  ),
                ),
              ),

            /// =====================================================
            /// MAPA GPS + HISTORIAL DRIFT
            /// =====================================================

            driftHistoryAsync.when(

              data: (driftHistory) {

                return GpsTrackMap(

                  currentLocation:
                      state.currentLocation,

                  locationHistory:
                      state.locationHistory,

                  // ⭐ HISTORIAL GUARDADO EN DRIFT
                  driftHistory:
                      driftHistory,
                );
              },

              loading: () {

                return const Center(
                  child:
                      CircularProgressIndicator(),
                );
              },

              error: (e, _) {

                return Text('$e');
              },
            ),

            const SizedBox(height: 20),

            /// =====================================================
            /// INFORMACIÓN GPS
            /// =====================================================
            LocationCard(
              location:
                  state.currentLocation,
            ),

            const SizedBox(height: 20),

            /// =====================================================
            /// BOTONES
            /// =====================================================
            Wrap(

              spacing: 10,
              runSpacing: 10,

              children: [

                /// ===============================================
                /// OBTENER UBICACIÓN ACTUAL
                /// ===============================================
                ElevatedButton.icon(

                  onPressed: () {

                    controller
                        .getCurrentLocation();
                  },

                  icon: const Icon(
                    Icons.my_location,
                  ),

                  label: const Text(
                    'Ubicación actual',
                  ),
                ),

                /// ===============================================
                /// INICIAR TRACKING
                /// ===============================================
                ElevatedButton.icon(

                  onPressed: () {

                    controller.startTracking();
                  },

                  icon: const Icon(
                    Icons.play_arrow,
                  ),

                  label: const Text(
                    'Iniciar tracking',
                  ),
                ),

                /// ===============================================
                /// DETENER TRACKING
                /// ===============================================
                ElevatedButton.icon(

                  onPressed: () {

                    controller.stopTracking();
                  },

                  icon: const Icon(
                    Icons.stop,
                  ),

                  label: const Text(
                    'Detener',
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20),

            /// =====================================================
            /// HISTORIAL
            /// =====================================================
            Card(

              child: Padding(

                padding:
                    const EdgeInsets.all(16),

                child: Row(

                  children: [

                    const Icon(
                      Icons.route,
                    ),

                    const SizedBox(width: 10),

                    Text(
                      'Puntos registrados: '
                      '${state.locationHistory.length}',
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}