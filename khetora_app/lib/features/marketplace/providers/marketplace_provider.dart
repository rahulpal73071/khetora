import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/dio_client.dart';
import '../data/models/crop_listing_model.dart';
import '../data/repository/marketplace_repository.dart';

final marketplaceRepositoryProvider = Provider((ref) => MarketplaceRepository());

class CropListState {
  final List<CropListingModel> listings;
  final bool isLoading;
  final bool isLoadingMore;
  final bool hasNext;
  final int page;
  final String? errorMessage;
  final CropFilters filters;

  const CropListState({
    this.listings = const [],
    this.isLoading = false,
    this.isLoadingMore = false,
    this.hasNext = false,
    this.page = 1,
    this.errorMessage,
    this.filters = const CropFilters(),
  });

  CropListState copyWith({List<CropListingModel>? listings, bool? isLoading, bool? isLoadingMore, bool? hasNext, int? page, String? errorMessage, CropFilters? filters}) {
    return CropListState(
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

class CropListNotifier extends StateNotifier<CropListState> {
  CropListNotifier(this._repository) : super(const CropListState()) {
    loadInitial();
  }

  final MarketplaceRepository _repository;

  Future<void> loadInitial({CropFilters? filters}) async {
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

final cropListProvider = StateNotifierProvider<CropListNotifier, CropListState>((ref) {
  return CropListNotifier(ref.watch(marketplaceRepositoryProvider));
});

final cropDetailProvider = FutureProvider.family<CropListingModel, int>((ref, id) async {
  return ref.watch(marketplaceRepositoryProvider).fetchDetail(id);
});

final myCropListingsProvider = FutureProvider<List<CropListingModel>>((ref) async {
  return ref.watch(marketplaceRepositoryProvider).fetchMyListings();
});

class CreateCropState {
  final bool isSubmitting;
  final String? errorMessage;
  const CreateCropState({this.isSubmitting = false, this.errorMessage});
}

class CreateCropNotifier extends StateNotifier<CreateCropState> {
  CreateCropNotifier(this._repository) : super(const CreateCropState());
  final MarketplaceRepository _repository;

  Future<bool> submit({required Map<String, dynamic> fields, required List<File> images}) async {
    state = const CreateCropState(isSubmitting: true);
    try {
      await _repository.createListing(fields: fields, images: images);
      state = const CreateCropState(isSubmitting: false);
      return true;
    } catch (e) {
      state = CreateCropState(isSubmitting: false, errorMessage: DioClient.toApiException(e).message);
      return false;
    }
  }
}

final createCropProvider = StateNotifierProvider.autoDispose<CreateCropNotifier, CreateCropState>((ref) {
  return CreateCropNotifier(ref.watch(marketplaceRepositoryProvider));
});
