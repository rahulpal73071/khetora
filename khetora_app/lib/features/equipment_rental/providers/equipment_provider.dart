import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/dio_client.dart';
import '../data/models/equipment_model.dart';
import '../data/repository/equipment_repository.dart';

final equipmentRepositoryProvider = Provider((ref) => EquipmentRepository());

class EquipmentListState {
  final List<EquipmentModel> listings;
  final bool isLoading;
  final bool isLoadingMore;
  final bool hasNext;
  final int page;
  final String? errorMessage;
  final EquipmentFilters filters;

  const EquipmentListState({
    this.listings = const [],
    this.isLoading = false,
    this.isLoadingMore = false,
    this.hasNext = false,
    this.page = 1,
    this.errorMessage,
    this.filters = const EquipmentFilters(),
  });

  EquipmentListState copyWith({
    List<EquipmentModel>? listings,
    bool? isLoading,
    bool? isLoadingMore,
    bool? hasNext,
    int? page,
    String? errorMessage,
    EquipmentFilters? filters,
  }) {
    return EquipmentListState(
      listings: listings ?? this.listings,
      isLoading: isLoading ?? this.isLoading,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      hasNext: hasNext ?? this.hasNext,
      page: page ?? this.page,
      errorMessage: errorMessage,
      filters: filters ?? this.filters,
    );
  }
}

class EquipmentListNotifier extends StateNotifier<EquipmentListState> {
  EquipmentListNotifier(this._repository) : super(const EquipmentListState()) {
    loadInitial();
  }

  final EquipmentRepository _repository;

  Future<void> loadInitial({EquipmentFilters? filters}) async {
    state = state.copyWith(isLoading: true, errorMessage: null, filters: filters ?? state.filters, page: 1);
    try {
      final result = await _repository.fetchListings(filters: filters ?? state.filters, page: 1);
      state = state.copyWith(isLoading: false, listings: result.results, hasNext: result.hasNext, page: 1);
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: DioClient.toApiException(e).message);
    }
  }

  Future<void> loadMore() async {
    if (!state.hasNext || state.isLoadingMore) return;
    state = state.copyWith(isLoadingMore: true);
    try {
      final nextPage = state.page + 1;
      final result = await _repository.fetchListings(filters: state.filters, page: nextPage);
      state = state.copyWith(isLoadingMore: false, listings: [...state.listings, ...result.results], hasNext: result.hasNext, page: nextPage);
    } catch (_) {
      state = state.copyWith(isLoadingMore: false);
    }
  }

  Future<void> refresh() => loadInitial(filters: state.filters);
}

final equipmentListProvider = StateNotifierProvider<EquipmentListNotifier, EquipmentListState>((ref) {
  return EquipmentListNotifier(ref.watch(equipmentRepositoryProvider));
});

final equipmentDetailProvider = FutureProvider.family<EquipmentModel, int>((ref, id) async {
  return ref.watch(equipmentRepositoryProvider).fetchDetail(id);
});

final myEquipmentListingsProvider = FutureProvider<List<EquipmentModel>>((ref) async {
  return ref.watch(equipmentRepositoryProvider).fetchMyListings();
});

class CreateEquipmentState {
  final bool isSubmitting;
  final String? errorMessage;
  const CreateEquipmentState({this.isSubmitting = false, this.errorMessage});
}

class CreateEquipmentNotifier extends StateNotifier<CreateEquipmentState> {
  CreateEquipmentNotifier(this._repository) : super(const CreateEquipmentState());
  final EquipmentRepository _repository;

  Future<bool> submit({required Map<String, dynamic> fields, required List<File> images}) async {
    state = const CreateEquipmentState(isSubmitting: true);
    try {
      await _repository.createListing(fields: fields, images: images);
      state = const CreateEquipmentState(isSubmitting: false);
      return true;
    } catch (e) {
      state = CreateEquipmentState(isSubmitting: false, errorMessage: DioClient.toApiException(e).message);
      return false;
    }
  }
}

final createEquipmentProvider = StateNotifierProvider.autoDispose<CreateEquipmentNotifier, CreateEquipmentState>((ref) {
  return CreateEquipmentNotifier(ref.watch(equipmentRepositoryProvider));
});
