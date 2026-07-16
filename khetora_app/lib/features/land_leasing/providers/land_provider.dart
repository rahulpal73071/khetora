import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/dio_client.dart';
import '../data/models/land_listing_model.dart';
import '../data/repository/land_repository.dart';

final landRepositoryProvider = Provider((ref) => LandRepository());

class LandListState {
  final List<LandListingModel> listings;
  final bool isLoading;
  final bool isLoadingMore;
  final bool hasNext;
  final int page;
  final String? errorMessage;
  final LandListingFilters filters;

  const LandListState({
    this.listings = const [],
    this.isLoading = false,
    this.isLoadingMore = false,
    this.hasNext = false,
    this.page = 1,
    this.errorMessage,
    this.filters = const LandListingFilters(),
  });

  LandListState copyWith({
    List<LandListingModel>? listings,
    bool? isLoading,
    bool? isLoadingMore,
    bool? hasNext,
    int? page,
    String? errorMessage,
    LandListingFilters? filters,
  }) {
    return LandListState(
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

class LandListNotifier extends StateNotifier<LandListState> {
  LandListNotifier(this._repository) : super(const LandListState()) {
    loadInitial();
  }

  final LandRepository _repository;

  Future<void> loadInitial({LandListingFilters? filters}) async {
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
      state = state.copyWith(
        isLoadingMore: false,
        listings: [...state.listings, ...result.results],
        hasNext: result.hasNext,
        page: nextPage,
      );
    } catch (_) {
      state = state.copyWith(isLoadingMore: false);
    }
  }

  Future<void> refresh() => loadInitial(filters: state.filters);
}

final landListProvider = StateNotifierProvider<LandListNotifier, LandListState>((ref) {
  return LandListNotifier(ref.watch(landRepositoryProvider));
});

final landDetailProvider = FutureProvider.family<LandListingModel, int>((ref, id) async {
  return ref.watch(landRepositoryProvider).fetchDetail(id);
});

final myLandListingsProvider = FutureProvider<List<LandListingModel>>((ref) async {
  return ref.watch(landRepositoryProvider).fetchMyListings();
});

class CreateLandListingState {
  final bool isSubmitting;
  final String? errorMessage;
  const CreateLandListingState({this.isSubmitting = false, this.errorMessage});
}

class CreateLandListingNotifier extends StateNotifier<CreateLandListingState> {
  CreateLandListingNotifier(this._repository) : super(const CreateLandListingState());
  final LandRepository _repository;

  Future<bool> submit({required Map<String, dynamic> fields, required List<File> images}) async {
    state = const CreateLandListingState(isSubmitting: true);
    try {
      await _repository.createListing(fields: fields, images: images);
      state = const CreateLandListingState(isSubmitting: false);
      return true;
    } catch (e) {
      state = CreateLandListingState(isSubmitting: false, errorMessage: DioClient.toApiException(e).message);
      return false;
    }
  }
}

final createLandListingProvider = StateNotifierProvider.autoDispose<CreateLandListingNotifier, CreateLandListingState>((ref) {
  return CreateLandListingNotifier(ref.watch(landRepositoryProvider));
});
