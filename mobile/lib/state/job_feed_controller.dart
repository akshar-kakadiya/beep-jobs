import 'dart:async';
import 'dart:collection';

import 'package:flutter/foundation.dart';

import '../models/job.dart';
import '../services/job_api_service.dart';

/// State controller for searching, filtering, and bookmarking jobs.
class JobFeedController extends ChangeNotifier {
  JobFeedController({
    required this.apiService,
    this.searchDebounceDuration = const Duration(milliseconds: 280),
  });

  static const List<String> _defaultCities = [
    'Bengaluru',
    'Gurugram',
    'Hyderabad',
    'Mumbai',
    'New Delhi',
    'Pune',
    'Remote',
  ];

  final JobApiService apiService;
  final Duration searchDebounceDuration;

  List<Job> _jobs = const [];
  final Set<String> _discoveredCities = {..._defaultCities};
  final Set<String> _savedJobIds = <String>{};

  String? _selectedCity;
  String _searchQuery = '';
  bool _fresherOnly = true;
  bool _savedOnly = false;
  bool _isLoading = false;
  bool _isRefreshing = false;
  String? _errorMessage;
  DateTime? _lastUpdated;

  Timer? _searchDebounce;
  int _requestSequence = 0;

  String get baseUrl => apiService.baseUrl;

  UnmodifiableListView<Job> get visibleJobs {
    if (!_savedOnly) {
      return UnmodifiableListView(_jobs);
    }
    return UnmodifiableListView(
      _jobs.where((job) => _savedJobIds.contains(job.id)),
    );
  }

  int get totalLoadedCount => _jobs.length;

  int get savedCount => _savedJobIds.length;

  List<String> get availableCities {
    final sorted = _discoveredCities.toList()..sort();
    return List.unmodifiable(sorted);
  }

  String? get selectedCity => _selectedCity;
  String get searchQuery => _searchQuery;
  bool get fresherOnly => _fresherOnly;
  bool get savedOnly => _savedOnly;
  bool get isLoading => _isLoading;
  bool get isRefreshing => _isRefreshing;
  String? get errorMessage => _errorMessage;
  DateTime? get lastUpdated => _lastUpdated;

  bool get hasActiveFilters =>
      _selectedCity != null ||
      _searchQuery.trim().isNotEmpty ||
      !_fresherOnly ||
      _savedOnly;

  bool isSaved(String jobId) => _savedJobIds.contains(jobId);

  /// Initial load of the feed.
  Future<void> loadInitial() => _fetch(showFullLoading: _jobs.isEmpty);

  /// Pull-to-refresh reload preserving current list until data arrives.
  Future<void> refresh() => _fetch(showFullLoading: false, isRefresh: true);

  /// Updates the search query and debounces API calls.
  void onSearchChanged(String value) {
    if (value == _searchQuery) return;
    _searchQuery = value;
    notifyListeners();

    _searchDebounce?.cancel();
    _searchDebounce = Timer(searchDebounceDuration, () {
      _fetch(showFullLoading: false);
    });
  }

  /// Immediately executes the current search query (e.g., keyboard submit).
  Future<void> submitSearch() {
    _searchDebounce?.cancel();
    return _fetch(showFullLoading: false);
  }

  /// Clears the search input and refreshes results.
  Future<void> clearSearch() {
    _searchDebounce?.cancel();
    if (_searchQuery.isEmpty) return Future.value();
    _searchQuery = '';
    notifyListeners();
    return _fetch(showFullLoading: false);
  }

  /// Selects a normalized city filter, or `null` for all cities.
  Future<void> selectCity(String? city) {
    final normalized = (city == null || city.trim().isEmpty) ? null : city.trim();
    if (normalized == _selectedCity) return Future.value();
    _selectedCity = normalized;
    notifyListeners();
    return _fetch(showFullLoading: false);
  }

  /// Toggles whether only fresher-friendly roles (`<= 1 yr` / Internship / Fresher)
  /// are requested from the backend.
  Future<void> setFresherOnly(bool value) {
    if (value == _fresherOnly) return Future.value();
    _fresherOnly = value;
    notifyListeners();
    return _fetch(showFullLoading: false);
  }

  /// Toggles filtering the feed to locally bookmarked jobs.
  void toggleSavedOnly() {
    _savedOnly = !_savedOnly;
    notifyListeners();
  }

  /// Toggles bookmark state for a specific job ID.
  void toggleBookmark(String jobId) {
    if (_savedJobIds.contains(jobId)) {
      _savedJobIds.remove(jobId);
    } else {
      _savedJobIds.add(jobId);
    }
    notifyListeners();
  }

  /// Resets all filters to the default fresher-first view.
  Future<void> resetFilters() {
    _searchDebounce?.cancel();
    _selectedCity = null;
    _searchQuery = '';
    _fresherOnly = true;
    _savedOnly = false;
    notifyListeners();
    return _fetch(showFullLoading: _jobs.isEmpty);
  }

  /// Updates the backend API URL and reloads the feed.
  Future<void> updateBaseUrl(String newBaseUrl) {
    apiService.updateBaseUrl(newBaseUrl);
    _errorMessage = null;
    notifyListeners();
    return _fetch(showFullLoading: true);
  }

  Future<void> _fetch({
    required bool showFullLoading,
    bool isRefresh = false,
  }) async {
    final currentSeq = ++_requestSequence;
    if (showFullLoading) {
      _isLoading = true;
    }
    if (isRefresh) {
      _isRefreshing = true;
    }
    _errorMessage = null;
    notifyListeners();

    try {
      final fetched = await apiService.fetchJobs(
        city: _selectedCity,
        query: _searchQuery,
        fresherOnly: _fresherOnly,
      );

      // Ignore stale responses from earlier queries.
      if (currentSeq != _requestSequence) return;

      _jobs = fetched;
      for (final job in fetched) {
        if (job.city.isNotEmpty) {
          _discoveredCities.add(job.city);
        }
      }
      _lastUpdated = DateTime.now();
      _errorMessage = null;
    } on JobApiException catch (e) {
      if (currentSeq != _requestSequence) return;
      _errorMessage = e.message;
    } catch (e) {
      if (currentSeq != _requestSequence) return;
      _errorMessage = 'Unexpected error while loading jobs.';
    } finally {
      if (currentSeq == _requestSequence) {
        _isLoading = false;
        _isRefreshing = false;
        notifyListeners();
      }
    }
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    apiService.dispose();
    super.dispose();
  }
}
