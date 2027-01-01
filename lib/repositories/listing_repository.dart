import '../models/listing.dart';
import '../models/listing_type.dart';
import '../models/item_category.dart';

/// Abstract contract for listing operations.
abstract class ListingRepository {
  /// Stream of all open listings, ordered by creation date descending.
  Stream<List<Listing>> watchOpenListings();

  /// Stream of listings owned by the given user, ordered by creation date descending.
  Stream<List<Listing>> watchListingsOf(String ownerId);

  /// Get a single listing by ID.
  Future<Listing?> getListing(String id);

  /// Create a new listing (lost or found).
  /// Returns the generated Firestore document ID.
  Future<String> createListing({
    required ListingType type,
    required String title,
    required ItemCategory category,
    required String description,
    required String location,
    required DateTime eventDate,
  });

  /// Mark a lost listing as recovered (resolved).
  Future<void> markRecovered(String listingId);

  /// Close/withdraw an open listing (lost or found).
  Future<void> closeListing(String listingId);
}
