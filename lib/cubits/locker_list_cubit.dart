import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../models/locker_model.dart';
import '../services/supabase_api_service.dart';
import '../services/locker_realtime_service.dart';

// ============================================
// STATES
// ============================================

abstract class LockerListState {}

class LockerListInitial extends LockerListState {}

class LockerListLoading extends LockerListState {
  final bool isFirstFetch;

  LockerListLoading({this.isFirstFetch = true});
}

class LockerListLoaded extends LockerListState {
  final List<LockerModel> lockers;
  final Map<String, int> statistics;
  final int currentPage;
  final int totalPages;
  final int totalCount;
  final bool hasNextPage;
  final bool hasPreviousPage;
  final bool isLoadingMore;
  final String searchQuery;
  final bool? isPremiumFilter;
  final LockerStatus? statusFilter;

  LockerListLoaded({
    required this.lockers,
    required this.statistics,
    required this.currentPage,
    required this.totalPages,
    required this.totalCount,
    required this.hasNextPage,
    required this.hasPreviousPage,
    this.isLoadingMore = false,
    this.searchQuery = '',
    this.isPremiumFilter,
    this.statusFilter,
  });

  LockerListLoaded copyWith({
    List<LockerModel>? lockers,
    Map<String, int>? statistics,
    int? currentPage,
    int? totalPages,
    int? totalCount,
    bool? hasNextPage,
    bool? hasPreviousPage,
    bool? isLoadingMore,
    String? searchQuery,
    bool? isPremiumFilter,
    LockerStatus? statusFilter,
    bool clearPremiumFilter = false,
    bool clearStatusFilter = false,
  }) {
    return LockerListLoaded(
      lockers: lockers ?? this.lockers,
      statistics: statistics ?? this.statistics,
      currentPage: currentPage ?? this.currentPage,
      totalPages: totalPages ?? this.totalPages,
      totalCount: totalCount ?? this.totalCount,
      hasNextPage: hasNextPage ?? this.hasNextPage,
      hasPreviousPage: hasPreviousPage ?? this.hasPreviousPage,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      searchQuery: searchQuery ?? this.searchQuery,
      isPremiumFilter: clearPremiumFilter ? null : (isPremiumFilter ?? this.isPremiumFilter),
      statusFilter: clearStatusFilter ? null : (statusFilter ?? this.statusFilter),
    );
  }
}

class LockerListError extends LockerListState {
  final String message;

  LockerListError(this.message);
}

// ============================================
// CUBIT
// ============================================

class LockerListCubit extends Cubit<LockerListState> {
  final SupabaseApiService _apiService;
  final LockerRealtimeService _realtimeService;

  StreamSubscription<LockerChangeEvent>? _realtimeSubscription;

  int _currentPage = 0;
  final int _pageSize = 20;
  LockerStatus? _currentStatusFilter;
  bool? _currentPremiumFilter;
  String _currentSortBy = 'number';
  bool _currentSortAscending = true;
  String _currentSearchQuery = '';

  // Statistika cache
  Map<String, int>? _cachedStatistics;
  DateTime? _statisticsCacheTime;
  static const _statisticsCacheDuration = Duration(minutes: 5);

  LockerListCubit(this._apiService, this._realtimeService)
      : super(LockerListInitial()) {
    _initRealtime();
  }

  // ============================================
  // REALTIME
  // ============================================

  void _initRealtime() {
    _realtimeService.subscribe();
    _realtimeSubscription = _realtimeService.onLockerChange.listen(
      _onLockerChange,
    );
  }

  void _onLockerChange(LockerChangeEvent event) {
    if (isClosed) return;
    if (state is! LockerListLoaded) return;

    final currentState = state as LockerListLoaded;
    final lockers = List<LockerModel>.from(currentState.lockers);

    switch (event.type) {
      case ChangeType.update:
        if (event.locker == null) return;
        final index = lockers.indexWhere((l) => l.id == event.lockerId);
        if (index != -1) {
          final updatedLocker = event.locker!;
          // Filter shartlariga mos kelishini tekshirish
          if (_matchesCurrentFilter(updatedLocker)) {
            lockers[index] = updatedLocker;
          } else {
            // Endi filterlarga mos kelmaydi - ro'yxatdan olib tashlash
            lockers.removeAt(index);
          }
        } else if (_matchesCurrentFilter(event.locker!)) {
          // Yangi locker filterlarga mos - qo'shish
          lockers.add(event.locker!);
          _sortLockerList(lockers);
        }
        break;

      case ChangeType.insert:
        if (event.locker == null) return;
        if (_matchesCurrentFilter(event.locker!)) {
          lockers.add(event.locker!);
          _sortLockerList(lockers);
        }
        break;

      case ChangeType.delete:
        lockers.removeWhere((l) => l.id == event.lockerId);
        break;
    }

    // Statistika cache'ni tozalash - yangi ma'lumot kerak
    _cachedStatistics = null;

    emit(currentState.copyWith(lockers: lockers, totalCount: lockers.length));
  }

  /// Locker list'ni joriy sort parametrlariga ko'ra tartiblash
  void _sortLockerList(List<LockerModel> lockers) {
    if (_currentSortBy == 'number') {
      lockers.sort((a, b) {
        final cmp = a.number.compareTo(b.number);
        return _currentSortAscending ? cmp : -cmp;
      });
    } else if (_currentSortBy == 'price') {
      lockers.sort((a, b) {
        final cmp = a.price.compareTo(b.price);
        return _currentSortAscending ? cmp : -cmp;
      });
    }
  }

  /// Locker joriy filterlarga mos kelishini tekshirish
  bool _matchesCurrentFilter(LockerModel locker) {
    // Premium filter
    if (_currentPremiumFilter != null &&
        locker.isPremium != _currentPremiumFilter) {
      return false;
    }
    // Status filter
    if (_currentStatusFilter != null && locker.status != _currentStatusFilter) {
      return false;
    }
    // Search filter
    if (_currentSearchQuery.isNotEmpty) {
      if (!locker.number.toLowerCase().contains(
        _currentSearchQuery.toLowerCase(),
      )) {
        return false;
      }
    }
    return true;
  }

  // ============================================
  // STATISTIKA CACHE
  // ============================================

  Future<Map<String, int>> _getStatistics({bool forceRefresh = false}) async {
    final now = DateTime.now();
    if (!forceRefresh &&
        _cachedStatistics != null &&
        _statisticsCacheTime != null &&
        now.difference(_statisticsCacheTime!) < _statisticsCacheDuration) {
      return _cachedStatistics!;
    }
    _cachedStatistics = await _apiService.getLockerStatistics();
    _statisticsCacheTime = now;
    return _cachedStatistics!;
  }

  // ============================================
  // LOAD METHODS - FIXED
  // ============================================

  Future<void> loadPremiumLockers() async {
    // MUHIM: Barcha filterlarni tozalash va faqat keraklilarini o'rnatish
    _currentStatusFilter = LockerStatus.available;
    _currentPremiumFilter = true;
    _currentSearchQuery = '';
    _currentPage = 0;

    await loadLockers(
      isPremiumFilter: true,
      statusFilter: LockerStatus.available,
    );
  }

  Future<void> loadNonPremiumLockers() async {
    // MUHIM: Barcha filterlarni tozalash va faqat keraklilarini o'rnatish
    _currentStatusFilter = LockerStatus.available;
    _currentPremiumFilter = false;
    _currentSearchQuery = '';
    _currentPage = 0;

    await loadLockers(
      isPremiumFilter: false,
      statusFilter: LockerStatus.available,
    );
  }

  Future<void> loadOccupiedLockers() async {
    // MUHIM: Barcha filterlarni tozalash va faqat keraklilarini o'rnatish
    _currentStatusFilter = LockerStatus.active;
    _currentPremiumFilter = null;
    _currentSearchQuery = '';
    _currentPage = 0;

    await loadLockers(
      statusFilter: LockerStatus.active,
      isPremiumFilter: null,
    );
  }

  Future<void> loadAvailableLockers() async {
    // MUHIM: Barcha filterlarni tozalash va faqat keraklilarini o'rnatish
    _currentStatusFilter = LockerStatus.available;
    _currentPremiumFilter = null;
    _currentSearchQuery = '';
    _currentPage = 0;

    await loadLockers(
      statusFilter: LockerStatus.available,
      isPremiumFilter: null,
    );
  }

  Future<void> loadLockers({
    LockerStatus? statusFilter,
    bool? isPremiumFilter,
    String sortBy = 'number',
    bool ascending = true,
  }) async {
    if (isClosed) return;

    try {
      emit(LockerListLoading(isFirstFetch: true));

      // MUHIM: Parametrlarni yangilash
      _currentPage = 0;
      _currentStatusFilter = statusFilter;
      _currentPremiumFilter = isPremiumFilter;
      _currentSortBy = sortBy;
      _currentSortAscending = ascending;

      // Agar search query mavjud bo'lsa va yangi filter kelsa, searchni tozalash
      if (_currentSearchQuery.isNotEmpty) {
        _currentSearchQuery = '';
      }

      final results = await Future.wait([
        _apiService.getLockersPaginated(
          page: _currentPage,
          pageSize: _pageSize,
          statusFilter: statusFilter,
          isPremiumFilter: isPremiumFilter,
          sortBy: sortBy,
          ascending: ascending,
        ),
        _getStatistics(),
      ]);

      if (isClosed) return;

      final response = results[0] as PaginatedResponse<LockerModel>;
      final statistics = results[1] as Map<String, int>;

      emit(
        LockerListLoaded(
          lockers: response.items,
          statistics: statistics,
          currentPage: response.currentPage,
          totalPages: response.totalPages,
          totalCount: response.totalCount,
          hasNextPage: response.hasNextPage,
          hasPreviousPage: response.hasPreviousPage,
          isPremiumFilter: isPremiumFilter,
          statusFilter: statusFilter,
          searchQuery: '',
        ),
      );
    } catch (e) {
      if (isClosed) return;
      emit(LockerListError('Javonlarni yuklashda xatolik: ${e.toString()}'));
    }
  }

  // ============================================
  // PAGINATION
  // ============================================

  Future<void> loadNextPage() async {
    if (isClosed) return;
    if (state is! LockerListLoaded) return;

    final currentState = state as LockerListLoaded;
    if (!currentState.hasNextPage || currentState.isLoadingMore) return;

    try {
      emit(currentState.copyWith(isLoadingMore: true));
      _currentPage++;

      final response = await _apiService.getLockersPaginated(
        page: _currentPage,
        pageSize: _pageSize,
        statusFilter: _currentStatusFilter,
        isPremiumFilter: _currentPremiumFilter,
        sortBy: _currentSortBy,
        ascending: _currentSortAscending,
      );

      if (isClosed) return;

      final updatedLockers = [...currentState.lockers, ...response.items];

      emit(
        LockerListLoaded(
          lockers: updatedLockers,
          statistics: currentState.statistics,
          currentPage: response.currentPage,
          totalPages: response.totalPages,
          totalCount: response.totalCount,
          hasNextPage: response.hasNextPage,
          hasPreviousPage: response.hasPreviousPage,
          isLoadingMore: false,
          isPremiumFilter: _currentPremiumFilter,
          statusFilter: _currentStatusFilter,
          searchQuery: _currentSearchQuery,
        ),
      );
    } catch (e) {
      _currentPage--;
      if (isClosed) return;
      final currentState = state;
      if (currentState is LockerListLoaded) {
        emit(currentState.copyWith(isLoadingMore: false));
      }
    }
  }

  // ============================================
  // SEARCH - Filter bilan birgalikda
  // ============================================

  Future<void> searchLockers(String query) async {
    if (isClosed) return;

    _currentSearchQuery = query.trim();
    _currentPage = 0;

    if (_currentSearchQuery.isEmpty) {
      // Search bo'sh - joriy filterlar bilan qayta yuklash
      await loadLockers(
        statusFilter: _currentStatusFilter,
        isPremiumFilter: _currentPremiumFilter,
        sortBy: _currentSortBy,
        ascending: _currentSortAscending,
      );
      return;
    }

    try {
      emit(LockerListLoading(isFirstFetch: true));

      final results = await Future.wait([
        _apiService.searchLockersWithFilter(
          query: _currentSearchQuery,
          page: 0,
          pageSize: _pageSize,
          isPremiumFilter: _currentPremiumFilter,
          statusFilter: _currentStatusFilter,
        ),
        _getStatistics(),
      ]);

      if (isClosed) return;

      final response = results[0] as PaginatedResponse<LockerModel>;
      final statistics = results[1] as Map<String, int>;

      emit(
        LockerListLoaded(
          lockers: response.items,
          statistics: statistics,
          currentPage: response.currentPage,
          totalPages: response.totalPages,
          totalCount: response.totalCount,
          hasNextPage: response.hasNextPage,
          hasPreviousPage: response.hasPreviousPage,
          searchQuery: _currentSearchQuery,
          isPremiumFilter: _currentPremiumFilter,
          statusFilter: _currentStatusFilter,
        ),
      );
    } catch (e) {
      if (isClosed) return;
      emit(LockerListError('Qidiruvda xatolik: ${e.toString()}'));
    }
  }

  Future<void> loadNextSearchPage() async {
    if (isClosed) return;
    if (state is! LockerListLoaded) return;
    if (_currentSearchQuery.isEmpty) {
      loadNextPage();
      return;
    }

    final currentState = state as LockerListLoaded;
    if (!currentState.hasNextPage || currentState.isLoadingMore) return;

    try {
      emit(currentState.copyWith(isLoadingMore: true));
      _currentPage++;

      final response = await _apiService.searchLockersWithFilter(
        query: _currentSearchQuery,
        page: _currentPage,
        pageSize: _pageSize,
        isPremiumFilter: _currentPremiumFilter,
        statusFilter: _currentStatusFilter,
      );

      if (isClosed) return;

      final updatedLockers = [...currentState.lockers, ...response.items];

      emit(
        LockerListLoaded(
          lockers: updatedLockers,
          statistics: currentState.statistics,
          currentPage: response.currentPage,
          totalPages: response.totalPages,
          totalCount: response.totalCount,
          hasNextPage: response.hasNextPage,
          hasPreviousPage: response.hasPreviousPage,
          isLoadingMore: false,
          searchQuery: _currentSearchQuery,
          isPremiumFilter: _currentPremiumFilter,
          statusFilter: _currentStatusFilter,
        ),
      );
    } catch (e) {
      _currentPage--;
      if (isClosed) return;
      final currentState = state;
      if (currentState is LockerListLoaded) {
        emit(currentState.copyWith(isLoadingMore: false));
      }
    }
  }

  // ============================================
  // REFRESH & SORT
  // ============================================

  Future<void> refresh() async {
    // Statistika cache'ni tozalash
    _cachedStatistics = null;

    if (_currentSearchQuery.isNotEmpty) {
      await searchLockers(_currentSearchQuery);
    } else {
      await loadLockers(
        statusFilter: _currentStatusFilter,
        isPremiumFilter: _currentPremiumFilter,
        sortBy: _currentSortBy,
        ascending: _currentSortAscending,
      );
    }
  }

  Future<void> sortLockers({
    required String sortBy,
    bool ascending = true,
  }) async {
    _currentSortBy = sortBy;
    _currentSortAscending = ascending;
    await refresh();
  }

  // ============================================
  // UTILITY
  // ============================================

  bool get canLoadMore {
    if (state is LockerListLoaded) {
      final s = state as LockerListLoaded;
      return s.hasNextPage && !s.isLoadingMore;
    }
    return false;
  }

  int get currentLockersCount {
    if (state is LockerListLoaded) {
      return (state as LockerListLoaded).lockers.length;
    }
    return 0;
  }

  int get totalCount {
    if (state is LockerListLoaded) {
      return (state as LockerListLoaded).totalCount;
    }
    return 0;
  }

  String getPageInfo() {
    if (state is LockerListLoaded) {
      final s = state as LockerListLoaded;
      return 'Sahifa ${s.currentPage + 1} / ${s.totalPages} (Jami: ${s.totalCount})';
    }
    return '';
  }

  Future<void> resetFilters() async {
    _currentStatusFilter = null;
    _currentPremiumFilter = null;
    _currentSearchQuery = '';
    _currentPage = 0;
    await loadLockers();
  }

  void clearCache() {
    _cachedStatistics = null;
    _statisticsCacheTime = null;
  }

  @override
  Future<void> close() {
    _realtimeSubscription?.cancel();
    return super.close();
  }
}