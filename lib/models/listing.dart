import 'listing_type.dart';
import 'listing_status.dart';
import 'item_category.dart';

/// Abstract base class for both LostItem and FoundItem.
/// Cannot be instantiated directly; use [Listing.fromMap] which dispatches on 'type'.
abstract class Listing {
  final String id;
  final String ownerId;
  final String ownerName;
  final ListingStatus status;
  final String title;
  final String description;
  final ItemCategory category;
  final String location;
  final DateTime eventDate;
  final DateTime createdAt;
  final DateTime? updatedAt;
  final String? resolvedClaimId;

  const Listing({
    required this.id,
    required this.ownerId,
    required this.ownerName,
    required this.status,
    required this.title,
    required this.description,
    required this.category,
    required this.location,
    required this.eventDate,
    required this.createdAt,
    this.updatedAt,
    this.resolvedClaimId,
  });

  /// The concrete type of this listing (lost or found).
  ListingType get type;

  /// Whether this listing can be claimed by the given user.
  bool canBeClaimedBy(String userId) => false;

  /// Whether this listing can be manually resolved (marked recovered) by the owner.
  bool get canBeManuallyResolved => false;

  /// Whether this listing can be closed/withdrawn by the owner.
  bool get canBeClosed => status == ListingStatus.open;

  /// Human-readable label for the listing type.
  String get typeLabel => type.label;

  /// Whether the listing is available for claims (found items only, open status).
  bool get isClaimable => false;

  /// Creates a Listing from a Firestore document map.
  /// Dispatches to [LostItem] or [FoundItem] based on the 'type' field.
  factory Listing.fromMap(String id, Map<String, dynamic> map) {
    final typeName = map['type'] as String;
    switch (typeName) {
      case 'lost':
        return LostItem.fromMap(id, map);
      case 'found':
        return FoundItem.fromMap(id, map);
      default:
        throw ArgumentError('Unknown listing type: $typeName');
    }
  }

  Map<String, dynamic> toMap() {
    return {
      'ownerId': ownerId,
      'ownerName': ownerName,
      'status': status.name,
      'title': title,
      'description': description,
      'category': category.name,
      'location': location,
      'eventDate': eventDate,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
      'resolvedClaimId': resolvedClaimId,
    };
  }
}

/// A lost item report — the owner lost something and wants it back.
class LostItem extends Listing {
  const LostItem({
    required super.id,
    required super.ownerId,
    required super.ownerName,
    required super.status,
    required super.title,
    required super.description,
    required super.category,
    required super.location,
    required super.eventDate,
    required super.createdAt,
    super.updatedAt,
    super.resolvedClaimId,
  });

  @override
  ListingType get type => ListingType.lost;

  @override
  bool get canBeManuallyResolved => status == ListingStatus.open;

  @override
  bool get isClaimable => false;

  factory LostItem.fromMap(String id, Map<String, dynamic> map) {
    return LostItem(
      id: id,
      ownerId: map['ownerId'] as String,
      ownerName: map['ownerName'] as String,
      status: ListingStatus.values.byName(map['status'] as String),
      title: map['title'] as String,
      description: map['description'] as String,
      category: ItemCategory.values.byName(map['category'] as String),
      location: map['location'] as String,
      eventDate: map['eventDate'] as DateTime,
      createdAt: map['createdAt'] as DateTime,
      updatedAt: map['updatedAt'] as DateTime?,
      resolvedClaimId: map['resolvedClaimId'] as String?,
    );
  }
}

/// A found item report — someone found an item and wants to return it.
class FoundItem extends Listing {
  const FoundItem({
    required super.id,
    required super.ownerId,
    required super.ownerName,
    required super.status,
    required super.title,
    required super.description,
    required super.category,
    required super.location,
    required super.eventDate,
    required super.createdAt,
    super.updatedAt,
    super.resolvedClaimId,
  });

  @override
  ListingType get type => ListingType.found;

  @override
  bool canBeClaimedBy(String userId) =>
      status == ListingStatus.open && userId != ownerId;

  @override
  bool get canBeManuallyResolved => false; // Resolved only via accepted claim

  @override
  bool get isClaimable => status == ListingStatus.open;

  factory FoundItem.fromMap(String id, Map<String, dynamic> map) {
    return FoundItem(
      id: id,
      ownerId: map['ownerId'] as String,
      ownerName: map['ownerName'] as String,
      status: ListingStatus.values.byName(map['status'] as String),
      title: map['title'] as String,
      description: map['description'] as String,
      category: ItemCategory.values.byName(map['category'] as String),
      location: map['location'] as String,
      eventDate: map['eventDate'] as DateTime,
      createdAt: map['createdAt'] as DateTime,
      updatedAt: map['updatedAt'] as DateTime?,
      resolvedClaimId: map['resolvedClaimId'] as String?,
    );
  }
}
