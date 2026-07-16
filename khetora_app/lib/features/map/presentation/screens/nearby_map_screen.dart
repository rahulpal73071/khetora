import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';

import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/loading_widget.dart';
import '../../../equipment_rental/data/repository/equipment_repository.dart';
import '../../../equipment_rental/providers/equipment_provider.dart';
import '../../../land_leasing/data/repository/land_repository.dart';
import '../../../land_leasing/providers/land_provider.dart';
import '../../../marketplace/data/repository/marketplace_repository.dart';
import '../../../marketplace/providers/marketplace_provider.dart';
import '../../../weather/providers/weather_provider.dart';
import '../../../equipment_rental/data/models/equipment_model.dart';
import '../../../land_leasing/data/models/land_listing_model.dart';
import '../../../marketplace/data/models/crop_listing_model.dart';

/// Combined "Nearby" map: land, equipment, and sellers all shown together
/// with color/icon-coded markers, using free OpenStreetMap tiles.
class NearbyMapScreen extends ConsumerStatefulWidget {
  const NearbyMapScreen({super.key});

  @override
  ConsumerState<NearbyMapScreen> createState() => _NearbyMapScreenState();
}

class _NearbyMapScreenState extends ConsumerState<NearbyMapScreen> {
  final Set<String> _visibleTypes = {'land', 'equipment', 'crop'};

  @override
  Widget build(BuildContext context) {
    final positionAsync = ref.watch(currentPositionProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Nearby')),
      body: positionAsync.when(
        loading: () => const LoadingSpinner(),
        error: (_, __) => _buildMap(null),
        data:
            (position) => _buildMap(
              position == null
                  ? null
                  : LatLng(position.latitude, position.longitude),
            ),
      ),
    );
  }

  Widget _buildMap(LatLng? userLocation) {
    final center = userLocation ?? const LatLng(28.6139, 77.2090);

    return FutureBuilder(
      future: Future.wait<dynamic>([
        ref
            .read(landRepositoryProvider)
            .fetchListings(
              filters: LandListingFilters(
                lat: userLocation?.latitude,
                lng: userLocation?.longitude,
              ),
            ),
        ref
            .read(equipmentRepositoryProvider)
            .fetchListings(
              filters: EquipmentFilters(
                lat: userLocation?.latitude,
                lng: userLocation?.longitude,
              ),
            ),
        ref
            .read(marketplaceRepositoryProvider)
            .fetchListings(
              filters: CropFilters(
                lat: userLocation?.latitude,
                lng: userLocation?.longitude,
              ),
            ),
      ]),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const LoadingSpinner();
        final landResults =
            (snapshot.data![0] as PaginatedResult<LandListingModel>).results;
        final equipmentResults =
            (snapshot.data![1] as PaginatedResult<EquipmentModel>).results;
        final cropResults =
            (snapshot.data![2] as PaginatedResult<CropListingModel>).results;
        final markers = <Marker>[
          if (userLocation != null)
            Marker(
              point: userLocation,
              width: 24,
              height: 24,
              child: const Icon(Icons.my_location, color: AppColors.info),
            ),
          if (_visibleTypes.contains('land'))
            ...landResults.map(
              (l) => Marker(
                point: LatLng(l.latitude, l.longitude),
                width: 40,
                height: 40,
                child: GestureDetector(
                  onTap:
                      () => context.push(
                        AppRoutes.landDetail.replaceFirst(
                          ':id',
                          l.id.toString(),
                        ),
                      ),
                  child: const Icon(
                    Icons.landscape,
                    color: AppColors.primary,
                    size: 34,
                  ),
                ),
              ),
            ),
          if (_visibleTypes.contains('equipment'))
            ...equipmentResults.map(
              (e) => Marker(
                point: LatLng(e.latitude, e.longitude),
                width: 40,
                height: 40,
                child: GestureDetector(
                  onTap:
                      () => context.push(
                        AppRoutes.equipmentDetail.replaceFirst(
                          ':id',
                          e.id.toString(),
                        ),
                      ),
                  child: const Icon(
                    Icons.agriculture,
                    color: AppColors.accentDark,
                    size: 34,
                  ),
                ),
              ),
            ),
          if (_visibleTypes.contains('crop'))
            ...cropResults.map(
              (c) => Marker(
                point: LatLng(c.latitude, c.longitude),
                width: 40,
                height: 40,
                child: GestureDetector(
                  onTap:
                      () => context.push(
                        AppRoutes.cropDetail.replaceFirst(
                          ':id',
                          c.id.toString(),
                        ),
                      ),
                  child: const Icon(
                    Icons.grass,
                    color: AppColors.warning,
                    size: 34,
                  ),
                ),
              ),
            ),
        ];

        return Stack(
          children: [
            FlutterMap(
              options: MapOptions(
                initialCenter: center,
                initialZoom: userLocation != null ? 12 : 6,
              ),
              children: [
                TileLayer(
                  urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                  userAgentPackageName: 'com.khetora.app',
                ),
                MarkerLayer(markers: markers),
              ],
            ),
            Positioned(
              top: 12,
              left: 12,
              right: 12,
              child: Wrap(
                spacing: 8,
                children: [
                  _filterChip('Land', 'land', AppColors.primary),
                  _filterChip('Equipment', 'equipment', AppColors.accentDark),
                  _filterChip('Crops', 'crop', AppColors.warning),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _filterChip(String label, String type, Color color) {
    final isActive = _visibleTypes.contains(type);
    return FilterChip(
      label: Text(label),
      selected: isActive,
      selectedColor: color.withValues(alpha: 0.2),
      onSelected:
          (selected) => setState(
            () =>
                selected ? _visibleTypes.add(type) : _visibleTypes.remove(type),
          ),
    );
  }
}
