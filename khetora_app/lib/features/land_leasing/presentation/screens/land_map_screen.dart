import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';

import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/loading_widget.dart';
import '../../providers/land_provider.dart';

/// Map view of all land listings using OpenStreetMap tiles via flutter_map,
/// per the spec's "Map View" / "Nearby Land" requirement (no Google Maps
/// API key needed - OSM tiles are free).
class LandMapScreen extends ConsumerWidget {
  const LandMapScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(landListProvider);

    final markers = state.listings
        .map((listing) => Marker(
              point: LatLng(listing.latitude, listing.longitude),
              width: 44,
              height: 44,
              child: GestureDetector(
                onTap: () => context.push(AppRoutes.landDetail.replaceFirst(':id', listing.id.toString())),
                child: const Icon(Icons.location_on, color: AppColors.primary, size: 40),
              ),
            ))
        .toList();

    final center = markers.isNotEmpty ? LatLng(state.listings.first.latitude, state.listings.first.longitude) : const LatLng(28.6139, 77.2090); // fallback: New Delhi

    return Scaffold(
      appBar: AppBar(title: const Text('Land Near You')),
      body: state.isLoading
          ? const LoadingSpinner()
          : FlutterMap(
              options: MapOptions(initialCenter: center, initialZoom: 10),
              children: [
                TileLayer(
                  urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                  userAgentPackageName: 'com.khetora.app',
                ),
                MarkerLayer(markers: markers),
              ],
            ),
    );
  }
}
