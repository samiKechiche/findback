import 'package:flutter/foundation.dart';

import '../models/listing.dart';
import '../models/listing_type.dart';
import '../models/item_category.dart';
import '../repositories/listing_repository.dart';

/// Placeholder provider for listings state.
/// Day 4 will implement full functionality with streams and filtering.
class ListingsProvider extends ChangeNotifier {
  // ignore: unused_field
  final ListingRepository _repository;

  final List<Listing> _openListings = [];
  final List<Listing> _myReports = [];
  bool _isLoading = false; // ignore: prefer_final_fields
  String? _error;

  ListingType? _typeFilter;
  ItemCategory? _categoryFilter;
  String _searchQuery = '';

  ListingsProvider(this._repository);

  List<Listing> get openListings => List.unmodifiable(_openListings);
  List<Listing> get myReports => List.unmodifiable(_myReports);
  bool get isLoading => _isLoading;
  String? get error => _error;

  ListingType? get typeFilter => _typeFilter;
  ItemCategory? get categoryFilter => _categoryFilter;
  String get searchQuery => _searchQuery;

  List<Listing> get filteredOpenListings {
    var result = _openListings;
    if (_typeFilter != null) {
      result = result.where((l) => l.type == _typeFilter).toList();
    }
    if (_categoryFilter != null) {
      result = result.where((l) => l.category == _categoryFilter).toList();
    }
    if (_searchQuery.isNotEmpty) {
      final query = _searchQuery.toLowerCase();
      result = result
          .where(
            (l) =>
                l.title.toLowerCase().contains(query) ||
                l.description.toLowerCase().contains(query),
          )
          .toList();
    }
    return result;
  }

  void setTypeFilter(ListingType? type) {
    _typeFilter = type;
    notifyListeners();
  }

  void setCategoryFilter(ItemCategory? category) {
    _categoryFilter = category;
    notifyListeners();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void clearFilters() {
    _typeFilter = null;
    _categoryFilter = null;
    _searchQuery = '';
    notifyListeners();
  }

  // Placeholder methods - to be implemented in Day 4
  Future<String> createListing({
    required ListingType type,
    required String title,
    required ItemCategory category,
    required String description,
    required String location,
    required DateTime eventDate,
  }) async {
    // TODO: Implement in Day 4
    throw UnimplementedError('Day 4');
  }

  Future<void> markRecovered(String listingId) async {
    // TODO: Implement in Day 4
  }

  Future<void> closeListing(String listingId) async {
    // TODO: Implement in Day 4
  }
}
