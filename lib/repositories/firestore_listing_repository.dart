import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/listing.dart';
import '../models/listing_type.dart';
import '../models/listing_status.dart';
import '../models/item_category.dart';
import 'listing_repository.dart';

/// Firebase implementation of [ListingRepository].
/// Firebase-specific types (DocumentSnapshot, Timestamp, Query) never leak outside this class.
class FirestoreListingRepository implements ListingRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  /// Gets the current authenticated user's UID.
  String get _currentUid {
    final user = _auth.currentUser;
    if (user == null) {
      throw Exception('No authenticated user');
    }
    return user.uid;
  }

  /// Gets the current authenticated user's display name.
  /// Prefers Firestore user profile, falls back to Firebase Auth displayName,
  /// then to a generic fallback.
  Future<String> _getCurrentDisplayName() async {
    final user = _auth.currentUser;
    if (user == null) {
      throw Exception('No authenticated user');
    }

    // 1. Try Firestore user profile (most reliable)
    try {
      final userDoc = await _firestore.collection('users').doc(user.uid).get();
      if (userDoc.exists) {
        final data = userDoc.data()!;
        final displayName = data['displayName'];
        if (displayName is String) {
          final trimmed = displayName.trim();
          if (trimmed.isNotEmpty) {
            return trimmed;
          }
        }
      }
    } catch (_) {
      // Ignore and fall through
    }

    // 2. Try Firebase Auth displayName
    if (user.displayName != null) {
      final trimmed = user.displayName!.trim();
      if (trimmed.isNotEmpty) {
        return trimmed;
      }
    }

    // 3. Generic fallback
    return 'FindBack user';
  }

  @override
  Stream<List<Listing>> watchOpenListings() {
    return _firestore
        .collection('listings')
        .where('status', isEqualTo: ListingStatus.open.name)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs.map(_listingFromDocument).toList());
  }

  @override
  Stream<List<Listing>> watchListingsOf(String ownerId) {
    return _firestore
        .collection('listings')
        .where('ownerId', isEqualTo: ownerId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs.map(_listingFromDocument).toList());
  }

  @override
  Future<Listing?> getListing(String id) async {
    final doc = await _firestore.collection('listings').doc(id).get();
    if (!doc.exists) return null;
    return _listingFromDocument(doc);
  }

  @override
  Future<String> createListing({
    required ListingType type,
    required String title,
    required ItemCategory category,
    required String description,
    required String location,
    required DateTime eventDate,
  }) async {
    final ownerId = _currentUid;
    final ownerName = await _getCurrentDisplayName();

    final listing = (type == ListingType.lost)
        ? LostItem(
            id: '', // Will be set by Firestore
            ownerId: ownerId,
            ownerName: ownerName,
            status: ListingStatus.open,
            title: title,
            description: description,
            category: category,
            location: location,
            eventDate: eventDate,
            createdAt: DateTime.now(),
          )
        : FoundItem(
            id: '',
            ownerId: ownerId,
            ownerName: ownerName,
            status: ListingStatus.open,
            title: title,
            description: description,
            category: category,
            location: location,
            eventDate: eventDate,
            createdAt: DateTime.now(),
          );

    // Use server timestamp for createdAt to satisfy Firestore rules (createdAt == request.time)
    final listingData = Map<String, dynamic>.from(listing.toMap());
    listingData['type'] = listing.type.name;
    listingData['createdAt'] = FieldValue.serverTimestamp();

    final docRef = await _firestore.collection('listings').add(listingData);
    return docRef.id;
  }

  @override
  Future<void> markRecovered(String listingId) async {
    final uid = _currentUid;

    // Verify ownership and that it's a lost item in open status
    final docRef = _firestore.collection('listings').doc(listingId);
    final doc = await docRef.get();

    if (!doc.exists) {
      throw Exception('Listing not found');
    }

    final data = doc.data()!;
    if (data['ownerId'] != uid) {
      throw Exception('Only the owner can mark this listing as recovered');
    }
    if (data['type'] != ListingType.lost.name) {
      throw Exception('Only lost items can be marked as recovered');
    }
    if (data['status'] != ListingStatus.open.name) {
      throw Exception('Only open listings can be marked as recovered');
    }

    await docRef.update({
      'status': ListingStatus.resolved.name,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  @override
  Future<void> closeListing(String listingId) async {
    final uid = _currentUid;

    // Verify ownership and that the listing is open
    final docRef = _firestore.collection('listings').doc(listingId);
    final doc = await docRef.get();

    if (!doc.exists) {
      throw Exception('Listing not found');
    }

    final data = doc.data()!;
    if (data['ownerId'] != uid) {
      throw Exception('Only the owner can close this listing');
    }
    if (data['status'] != ListingStatus.open.name) {
      throw Exception('Only open listings can be closed');
    }

    await docRef.update({
      'status': ListingStatus.closed.name,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  /// Converts a Firestore document to a [Listing] (LostItem or FoundItem).
  Listing _listingFromDocument(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = Map<String, dynamic>.from(doc.data()!);
    data['id'] = doc.id;

    // Convert Firestore Timestamps to DateTime for the pure-Dart model.
    // Handle pending server timestamps (unresolved FieldValue sentinels) by
    // using a temporary local display value for documents with pending writes.
    final createdAt = data['createdAt'];
    if (createdAt is Timestamp) {
      data['createdAt'] = createdAt.toDate();
    } else if (createdAt is! DateTime) {
      // Unresolved server timestamp or missing/invalid value.
      if (doc.metadata.hasPendingWrites) {
        // Pending write: use temporary local display value.
        data['createdAt'] = DateTime.now();
      } else {
        throw FormatException(
          'createdAt is missing or invalid and document has no pending writes',
        );
      }
    }

    // updatedAt is optional.
    final updatedAt = data['updatedAt'];
    if (updatedAt is Timestamp) {
      data['updatedAt'] = updatedAt.toDate();
    } else if (updatedAt is! DateTime && updatedAt != null) {
      throw FormatException(
        'updatedAt is present but is not a Timestamp or DateTime',
      );
    }

    // eventDate is stored as Timestamp in Firestore
    final eventDate = data['eventDate'];
    if (eventDate is Timestamp) {
      data['eventDate'] = eventDate.toDate();
    } else if (eventDate is! DateTime) {
      throw FormatException('eventDate is missing or invalid');
    }

    return Listing.fromMap(doc.id, data);
  }
}
