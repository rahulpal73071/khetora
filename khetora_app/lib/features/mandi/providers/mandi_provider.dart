import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/models/mandi_price_model.dart';
import '../data/repository/mandi_repository.dart';

final mandiRepositoryProvider = Provider((ref) => MandiRepository());

final mandiFilterProvider = StateProvider<MandiFilters>((ref) => const MandiFilters());

final mandiPricesProvider = FutureProvider<List<MandiPriceModel>>((ref) async {
  final filters = ref.watch(mandiFilterProvider);
  return ref.watch(mandiRepositoryProvider).fetchPrices(filters: filters);
});
