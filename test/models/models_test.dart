// Domain model unit tests for FindBack.
// Pure Dart tests - no Flutter or Firebase dependencies.

import 'package:test/test.dart';
import 'package:findback/models/auth_session.dart';
import 'package:findback/models/claim.dart';
import 'package:findback/models/claim_status.dart';
import 'package:findback/models/item_category.dart';
import 'package:findback/models/listing.dart';
import 'package:findback/models/listing_status.dart';
import 'package:findback/models/listing_type.dart';
import 'package:findback/models/user_profile.dart';

void main() {
  group('ListingType', () {
    test('has correct label and name for lost', () {
      expect(ListingType.lost.label, equals('Lost'));
      expect(ListingType.lost.name, equals('lost'));
    });

    test('has correct label and name for found', () {
      expect(ListingType.found.label, equals('Found'));
      expect(ListingType.found.name, equals('found'));
    });

    test('enum has exactly two values', () {
      expect(ListingType.values.length, equals(2));
    });
  });

  group('ListingStatus', () {
    test('has correct label and name for all values', () {
      expect(ListingStatus.open.label, equals('Open'));
      expect(ListingStatus.open.name, equals('open'));
      expect(ListingStatus.resolved.label, equals('Resolved'));
      expect(ListingStatus.resolved.name, equals('resolved'));
      expect(ListingStatus.closed.label, equals('Closed'));
      expect(ListingStatus.closed.name, equals('closed'));
    });

    test('isTerminal returns true for resolved and closed', () {
      expect(ListingStatus.resolved.isTerminal, isTrue);
      expect(ListingStatus.closed.isTerminal, isTrue);
      expect(ListingStatus.open.isTerminal, isFalse);
    });

    test('enum has exactly three values', () {
      expect(ListingStatus.values.length, equals(3));
    });
  });

  group('ClaimStatus', () {
    test('has correct label and name for all values', () {
      expect(ClaimStatus.pending.label, equals('Pending'));
      expect(ClaimStatus.pending.name, equals('pending'));
      expect(ClaimStatus.accepted.label, equals('Accepted'));
      expect(ClaimStatus.accepted.name, equals('accepted'));
      expect(ClaimStatus.rejected.label, equals('Rejected'));
      expect(ClaimStatus.rejected.name, equals('rejected'));
    });

    test('isDecided returns true for accepted and rejected', () {
      expect(ClaimStatus.accepted.isDecided, isTrue);
      expect(ClaimStatus.rejected.isDecided, isTrue);
      expect(ClaimStatus.pending.isDecided, isFalse);
    });

    test('enum has exactly three values', () {
      expect(ClaimStatus.values.length, equals(3));
    });
  });

  group('ItemCategory', () {
    test('has correct label and name for all values', () {
      expect(ItemCategory.electronics.label, equals('Electronics'));
      expect(ItemCategory.electronics.name, equals('electronics'));
      expect(
        ItemCategory.clothingAccessories.label,
        equals('Clothing & Accessories'),
      );
      expect(
        ItemCategory.clothingAccessories.name,
        equals('clothingAccessories'),
      );
      expect(ItemCategory.keys.label, equals('Keys'));
      expect(ItemCategory.keys.name, equals('keys'));
      expect(ItemCategory.documents.label, equals('Documents'));
      expect(ItemCategory.documents.name, equals('documents'));
      expect(ItemCategory.bags.label, equals('Bags'));
      expect(ItemCategory.bags.name, equals('bags'));
      expect(ItemCategory.jewelry.label, equals('Jewelry'));
      expect(ItemCategory.jewelry.name, equals('jewelry'));
      expect(ItemCategory.books.label, equals('Books'));
      expect(ItemCategory.books.name, equals('books'));
      expect(ItemCategory.other.label, equals('Other'));
      expect(ItemCategory.other.name, equals('other'));
    });

    test('has iconCodePoint for all values', () {
      for (final cat in ItemCategory.values) {
        expect(cat.iconCodePoint, greaterThan(0));
      }
    });

    test('enum has exactly eight values', () {
      expect(ItemCategory.values.length, equals(8));
    });
  });

  group('AuthSession', () {
    test('can be constructed with uid and email', () {
      final session = AuthSession(uid: 'user123', email: 'test@example.com');
      expect(session.uid, equals('user123'));
      expect(session.email, equals('test@example.com'));
    });

    test('is immutable (all fields final)', () {
      const session = AuthSession(uid: 'user123', email: 'test@example.com');
      expect(session.uid, equals('user123'));
      expect(session.email, equals('test@example.com'));
    });
  });

  group('UserProfile', () {
    test('can be constructed with all fields', () {
      final now = DateTime.now();
      final profile = UserProfile(
        uid: 'user123',
        displayName: 'John Doe',
        email: 'john@example.com',
        phone: '+1234567890',
        createdAt: now,
      );
      expect(profile.uid, equals('user123'));
      expect(profile.displayName, equals('John Doe'));
      expect(profile.email, equals('john@example.com'));
      expect(profile.phone, equals('+1234567890'));
      expect(profile.createdAt, equals(now));
    });

    test('phone is optional', () {
      final profile = UserProfile(
        uid: 'user123',
        displayName: 'John Doe',
        email: 'john@example.com',
        phone: null,
        createdAt: DateTime.now(),
      );
      expect(profile.phone, isNull);
    });

    test('hasPhone returns true when phone is set and non-empty', () {
      final profile = UserProfile(
        uid: 'user123',
        displayName: 'John Doe',
        email: 'john@example.com',
        phone: '+1234567890',
        createdAt: DateTime.now(),
      );
      expect(profile.hasPhone, isTrue);
    });

    test('hasPhone returns false when phone is null', () {
      final profile = UserProfile(
        uid: 'user123',
        displayName: 'John Doe',
        email: 'john@example.com',
        phone: null,
        createdAt: DateTime.now(),
      );
      expect(profile.hasPhone, isFalse);
    });

    test('hasPhone returns false when phone is empty string', () {
      final profile = UserProfile(
        uid: 'user123',
        displayName: 'John Doe',
        email: 'john@example.com',
        phone: '',
        createdAt: DateTime.now(),
      );
      expect(profile.hasPhone, isFalse);
    });

    test('toMap serializes all fields correctly', () {
      final now = DateTime(2026, 1, 15, 10, 30);
      final profile = UserProfile(
        uid: 'user123',
        displayName: 'John Doe',
        email: 'john@example.com',
        phone: '+1234567890',
        createdAt: now,
      );
      final map = profile.toMap();
      expect(map['displayName'], equals('John Doe'));
      expect(map['email'], equals('john@example.com'));
      expect(map['phone'], equals('+1234567890'));
      expect(map['createdAt'], equals(now));
    });

    test('toMap handles null phone as empty string', () {
      final profile = UserProfile(
        uid: 'user123',
        displayName: 'John Doe',
        email: 'john@example.com',
        phone: null,
        createdAt: DateTime.now(),
      );
      final map = profile.toMap();
      expect(map['phone'], equals(''));
    });

    test('fromMap deserializes correctly', () {
      final now = DateTime(2026, 1, 15, 10, 30);
      final map = {
        'displayName': 'John Doe',
        'email': 'john@example.com',
        'phone': '+1234567890',
        'createdAt': now,
      };
      final profile = UserProfile.fromMap('user123', map);
      expect(profile.uid, equals('user123'));
      expect(profile.displayName, equals('John Doe'));
      expect(profile.email, equals('john@example.com'));
      expect(profile.phone, equals('+1234567890'));
      expect(profile.createdAt, equals(now));
    });

    test('fromMap handles null phone', () {
      final map = {
        'displayName': 'John Doe',
        'email': 'john@example.com',
        'phone': null,
        'createdAt': DateTime.now(),
      };
      final profile = UserProfile.fromMap('user123', map);
      expect(profile.phone, isNull);
    });

    test('fromMap handles empty string phone as null', () {
      final map = {
        'displayName': 'John Doe',
        'email': 'john@example.com',
        'phone': '',
        'createdAt': DateTime.now(),
      };
      final profile = UserProfile.fromMap('user123', map);
      expect(profile.phone, isNull);
    });

    test('round-trip: toMap -> fromMap preserves data', () {
      final original = UserProfile(
        uid: 'user123',
        displayName: 'John Doe',
        email: 'john@example.com',
        phone: '+1234567890',
        createdAt: DateTime(2026, 1, 15, 10, 30),
      );
      final map = original.toMap();
      final restored = UserProfile.fromMap('user123', map);
      expect(restored.uid, equals(original.uid));
      expect(restored.displayName, equals(original.displayName));
      expect(restored.email, equals(original.email));
      expect(restored.phone, equals(original.phone));
      expect(restored.createdAt, equals(original.createdAt));
    });
  });

  group('Listing - base class and factory', () {
    test('Listing is abstract and cannot be instantiated', () {
      // The Listing class is abstract; attempting to instantiate it directly
      // is a compile-time error. This test verifies the factory method exists
      // and the subclasses are the only instantiable types.
      final lost = LostItem(
        id: '1',
        ownerId: 'user1',
        ownerName: 'Owner',
        status: ListingStatus.open,
        title: 'Test',
        description: 'Description',
        category: ItemCategory.other,
        location: 'Location',
        eventDate: DateTime.now(),
        createdAt: DateTime.now(),
      );
      final found = FoundItem(
        id: '1',
        ownerId: 'user1',
        ownerName: 'Owner',
        status: ListingStatus.open,
        title: 'Test',
        description: 'Description',
        category: ItemCategory.other,
        location: 'Location',
        eventDate: DateTime.now(),
        createdAt: DateTime.now(),
      );
      expect(lost, isA<LostItem>());
      expect(found, isA<FoundItem>());
      // lost and found are subtypes of Listing by inheritance
      expect(lost, isA<Listing>());
      expect(found, isA<Listing>());
    });

    test('fromMap dispatches to LostItem when type is lost', () {
      final map = {
        'type': 'lost',
        'ownerId': 'user1',
        'ownerName': 'Owner',
        'status': 'open',
        'title': 'Lost Item',
        'description': 'Description',
        'category': 'electronics',
        'location': 'Library',
        'eventDate': DateTime(2026, 1, 10),
        'createdAt': DateTime(2026, 1, 15),
        'updatedAt': null,
        'resolvedClaimId': null,
      };
      final listing = Listing.fromMap('listing1', map);
      expect(listing, isA<LostItem>());
      expect(listing.type, equals(ListingType.lost));
    });

    test('fromMap dispatches to FoundItem when type is found', () {
      final map = {
        'type': 'found',
        'ownerId': 'user1',
        'ownerName': 'Owner',
        'status': 'open',
        'title': 'Found Item',
        'description': 'Description',
        'category': 'books',
        'location': 'Cafeteria',
        'eventDate': DateTime(2026, 1, 10),
        'createdAt': DateTime(2026, 1, 15),
        'updatedAt': null,
        'resolvedClaimId': null,
      };
      final listing = Listing.fromMap('listing1', map);
      expect(listing, isA<FoundItem>());
      expect(listing.type, equals(ListingType.found));
    });

    test('fromMap throws on unknown type', () {
      final map = {
        'type': 'unknown',
        'ownerId': 'user1',
        'ownerName': 'Owner',
        'status': 'open',
        'title': 'Test',
        'description': 'Description',
        'category': 'other',
        'location': 'Location',
        'eventDate': DateTime(2026, 1, 10),
        'createdAt': DateTime(2026, 1, 15),
      };
      expect(() => Listing.fromMap('listing1', map), throwsArgumentError);
    });
  });

  group('LostItem', () {
    final now = DateTime(2026, 1, 15, 10, 30);
    final eventDate = DateTime(2026, 1, 10, 14, 0);

    LostItem createLostItem({String? id}) => LostItem(
      id: id ?? 'listing1',
      ownerId: 'user1',
      ownerName: 'Owner',
      status: ListingStatus.open,
      title: 'Lost Laptop',
      description: 'Black MacBook Pro 16 inch',
      category: ItemCategory.electronics,
      location: 'Library',
      eventDate: eventDate,
      createdAt: now,
    );

    test('can be constructed with all required fields', () {
      final item = createLostItem();
      expect(item.id, equals('listing1'));
      expect(item.ownerId, equals('user1'));
      expect(item.ownerName, equals('Owner'));
      expect(item.status, equals(ListingStatus.open));
      expect(item.title, equals('Lost Laptop'));
      expect(item.description, equals('Black MacBook Pro 16 inch'));
      expect(item.category, equals(ItemCategory.electronics));
      expect(item.location, equals('Library'));
      expect(item.eventDate, equals(eventDate));
      expect(item.createdAt, equals(now));
      expect(item.updatedAt, isNull);
      expect(item.resolvedClaimId, isNull);
    });

    test('type returns ListingType.lost', () {
      expect(createLostItem().type, equals(ListingType.lost));
    });

    test('typeLabel returns Lost', () {
      expect(createLostItem().typeLabel, equals('Lost'));
    });

    test('canBeClaimedBy returns false', () {
      expect(createLostItem().canBeClaimedBy('anyUser'), isFalse);
    });

    test('isClaimable returns false', () {
      expect(createLostItem().isClaimable, isFalse);
    });

    test('canBeManuallyResolved returns true when open', () {
      expect(createLostItem().canBeManuallyResolved, isTrue);
    });

    test('canBeManuallyResolved returns false when resolved', () {
      final item = createLostItem();
      final resolvedItem = LostItem(
        id: item.id,
        ownerId: item.ownerId,
        ownerName: item.ownerName,
        status: ListingStatus.resolved,
        title: item.title,
        description: item.description,
        category: item.category,
        location: item.location,
        eventDate: item.eventDate,
        createdAt: item.createdAt,
      );
      expect(resolvedItem.canBeManuallyResolved, isFalse);
    });

    test('canBeManuallyResolved returns false when closed', () {
      final item = createLostItem();
      final closedItem = LostItem(
        id: item.id,
        ownerId: item.ownerId,
        ownerName: item.ownerName,
        status: ListingStatus.closed,
        title: item.title,
        description: item.description,
        category: item.category,
        location: item.location,
        eventDate: item.eventDate,
        createdAt: item.createdAt,
      );
      expect(closedItem.canBeManuallyResolved, isFalse);
    });

    test('canBeClosed returns true when open', () {
      expect(createLostItem().canBeClosed, isTrue);
    });

    test('canBeClosed returns false when resolved', () {
      final item = LostItem(
        id: '1',
        ownerId: 'user1',
        ownerName: 'Owner',
        status: ListingStatus.resolved,
        title: 'Test',
        description: 'Desc',
        category: ItemCategory.other,
        location: 'Loc',
        eventDate: DateTime.now(),
        createdAt: DateTime.now(),
      );
      expect(item.canBeClosed, isFalse);
    });

    test('canBeClosed returns false when closed', () {
      final item = LostItem(
        id: '1',
        ownerId: 'user1',
        ownerName: 'Owner',
        status: ListingStatus.closed,
        title: 'Test',
        description: 'Desc',
        category: ItemCategory.other,
        location: 'Loc',
        eventDate: DateTime.now(),
        createdAt: DateTime.now(),
      );
      expect(item.canBeClosed, isFalse);
    });

    test('toMap serializes all fields correctly', () {
      final item = createLostItem();
      final map = item.toMap();
      expect(map['ownerId'], equals('user1'));
      expect(map['ownerName'], equals('Owner'));
      expect(map['status'], equals('open'));
      expect(map['title'], equals('Lost Laptop'));
      expect(map['description'], equals('Black MacBook Pro 16 inch'));
      expect(map['category'], equals('electronics'));
      expect(map['location'], equals('Library'));
      expect(map['eventDate'], equals(eventDate));
      expect(map['createdAt'], equals(now));
      expect(map['updatedAt'], isNull);
      expect(map['resolvedClaimId'], isNull);
    });

    test('fromMap deserializes correctly', () {
      final map = {
        'ownerId': 'user1',
        'ownerName': 'Owner',
        'status': 'open',
        'title': 'Lost Laptop',
        'description': 'Black MacBook Pro 16 inch',
        'category': 'electronics',
        'location': 'Library',
        'eventDate': DateTime(2026, 1, 10, 14, 0),
        'createdAt': DateTime(2026, 1, 15, 10, 30),
        'updatedAt': null,
        'resolvedClaimId': null,
      };
      final item = LostItem.fromMap('listing1', map);
      expect(item.id, equals('listing1'));
      expect(item.ownerId, equals('user1'));
      expect(item.ownerName, equals('Owner'));
      expect(item.status, equals(ListingStatus.open));
      expect(item.title, equals('Lost Laptop'));
      expect(item.category, equals(ItemCategory.electronics));
      expect(item.location, equals('Library'));
    });

    test('fromMap handles optional updatedAt and resolvedClaimId', () {
      final map = {
        'ownerId': 'user1',
        'ownerName': 'Owner',
        'status': 'resolved',
        'title': 'Lost Laptop',
        'description': 'Black MacBook Pro 16 inch',
        'category': 'electronics',
        'location': 'Library',
        'eventDate': DateTime(2026, 1, 10, 14, 0),
        'createdAt': DateTime(2026, 1, 15, 10, 30),
        'updatedAt': DateTime(2026, 1, 16, 12, 0),
        'resolvedClaimId': 'claim123',
      };
      final item = LostItem.fromMap('listing1', map);
      expect(item.updatedAt, equals(DateTime(2026, 1, 16, 12, 0)));
      expect(item.resolvedClaimId, equals('claim123'));
    });

    test('round-trip: toMap -> fromMap preserves data', () {
      final original = createLostItem();
      final map = original.toMap();
      final restored = LostItem.fromMap('listing1', map);
      expect(restored.id, equals(original.id));
      expect(restored.ownerId, equals(original.ownerId));
      expect(restored.ownerName, equals(original.ownerName));
      expect(restored.status, equals(original.status));
      expect(restored.title, equals(original.title));
      expect(restored.description, equals(original.description));
      expect(restored.category, equals(original.category));
      expect(restored.location, equals(original.location));
      expect(restored.eventDate, equals(original.eventDate));
      expect(restored.createdAt, equals(original.createdAt));
      expect(restored.updatedAt, equals(original.updatedAt));
      expect(restored.resolvedClaimId, equals(original.resolvedClaimId));
    });
  });

  group('FoundItem', () {
    final now = DateTime(2026, 1, 15, 10, 30);
    final eventDate = DateTime(2026, 1, 10, 14, 0);

    FoundItem createFoundItem({
      String? id,
      ListingStatus status = ListingStatus.open,
    }) => FoundItem(
      id: id ?? 'listing1',
      ownerId: 'user1',
      ownerName: 'Owner',
      status: status,
      title: 'Found Keys',
      description: 'Set of car keys with red fob',
      category: ItemCategory.keys,
      location: 'Cafeteria',
      eventDate: eventDate,
      createdAt: now,
    );

    test('can be constructed with all required fields', () {
      final item = createFoundItem();
      expect(item.id, equals('listing1'));
      expect(item.ownerId, equals('user1'));
      expect(item.ownerName, equals('Owner'));
      expect(item.status, equals(ListingStatus.open));
      expect(item.title, equals('Found Keys'));
      expect(item.description, equals('Set of car keys with red fob'));
      expect(item.category, equals(ItemCategory.keys));
      expect(item.location, equals('Cafeteria'));
      expect(item.eventDate, equals(eventDate));
      expect(item.createdAt, equals(now));
      expect(item.updatedAt, isNull);
      expect(item.resolvedClaimId, isNull);
    });

    test('type returns ListingType.found', () {
      expect(createFoundItem().type, equals(ListingType.found));
    });

    test('typeLabel returns Found', () {
      expect(createFoundItem().typeLabel, equals('Found'));
    });

    test('canBeClaimedBy returns true for other user when open', () {
      final item = createFoundItem();
      expect(item.canBeClaimedBy('user2'), isTrue);
    });

    test('canBeClaimedBy returns false for owner', () {
      final item = createFoundItem();
      expect(item.canBeClaimedBy('user1'), isFalse);
    });

    test('canBeClaimedBy returns false when closed', () {
      final item = createFoundItem(status: ListingStatus.closed);
      expect(item.canBeClaimedBy('user2'), isFalse);
    });

    test('canBeClaimedBy returns false when resolved', () {
      final item = createFoundItem(status: ListingStatus.resolved);
      expect(item.canBeClaimedBy('user2'), isFalse);
    });

    test('isClaimable returns true when open', () {
      expect(createFoundItem().isClaimable, isTrue);
    });

    test('isClaimable returns false when closed', () {
      expect(
        createFoundItem(status: ListingStatus.closed).isClaimable,
        isFalse,
      );
    });

    test('isClaimable returns false when resolved', () {
      expect(
        createFoundItem(status: ListingStatus.resolved).isClaimable,
        isFalse,
      );
    });

    test('canBeManuallyResolved always returns false', () {
      expect(createFoundItem().canBeManuallyResolved, isFalse);
      expect(
        createFoundItem(status: ListingStatus.closed).canBeManuallyResolved,
        isFalse,
      );
      expect(
        createFoundItem(status: ListingStatus.resolved).canBeManuallyResolved,
        isFalse,
      );
    });

    test('canBeClosed returns true when open', () {
      expect(createFoundItem().canBeClosed, isTrue);
    });

    test('canBeClosed returns false when resolved', () {
      expect(
        createFoundItem(status: ListingStatus.resolved).canBeClosed,
        isFalse,
      );
    });

    test('canBeClosed returns false when closed', () {
      expect(
        createFoundItem(status: ListingStatus.closed).canBeClosed,
        isFalse,
      );
    });

    test('toMap serializes all fields correctly', () {
      final item = createFoundItem();
      final map = item.toMap();
      expect(map['ownerId'], equals('user1'));
      expect(map['ownerName'], equals('Owner'));
      expect(map['status'], equals('open'));
      expect(map['title'], equals('Found Keys'));
      expect(map['description'], equals('Set of car keys with red fob'));
      expect(map['category'], equals('keys'));
      expect(map['location'], equals('Cafeteria'));
      expect(map['eventDate'], equals(eventDate));
      expect(map['createdAt'], equals(now));
      expect(map['updatedAt'], isNull);
      expect(map['resolvedClaimId'], isNull);
    });

    test('fromMap deserializes correctly', () {
      final map = {
        'ownerId': 'user1',
        'ownerName': 'Owner',
        'status': 'open',
        'title': 'Found Keys',
        'description': 'Set of car keys with red fob',
        'category': 'keys',
        'location': 'Cafeteria',
        'eventDate': DateTime(2026, 1, 10, 14, 0),
        'createdAt': DateTime(2026, 1, 15, 10, 30),
        'updatedAt': null,
        'resolvedClaimId': null,
      };
      final item = FoundItem.fromMap('listing1', map);
      expect(item.id, equals('listing1'));
      expect(item.ownerId, equals('user1'));
      expect(item.ownerName, equals('Owner'));
      expect(item.status, equals(ListingStatus.open));
      expect(item.title, equals('Found Keys'));
      expect(item.category, equals(ItemCategory.keys));
      expect(item.location, equals('Cafeteria'));
    });

    test('fromMap handles optional updatedAt and resolvedClaimId', () {
      final map = {
        'ownerId': 'user1',
        'ownerName': 'Owner',
        'status': 'resolved',
        'title': 'Found Keys',
        'description': 'Set of car keys with red fob',
        'category': 'keys',
        'location': 'Cafeteria',
        'eventDate': DateTime(2026, 1, 10, 14, 0),
        'createdAt': DateTime(2026, 1, 15, 10, 30),
        'updatedAt': DateTime(2026, 1, 16, 12, 0),
        'resolvedClaimId': 'claim123',
      };
      final item = FoundItem.fromMap('listing1', map);
      expect(item.updatedAt, equals(DateTime(2026, 1, 16, 12, 0)));
      expect(item.resolvedClaimId, equals('claim123'));
    });

    test('round-trip: toMap -> fromMap preserves data', () {
      final original = createFoundItem();
      final map = original.toMap();
      final restored = FoundItem.fromMap('listing1', map);
      expect(restored.id, equals(original.id));
      expect(restored.ownerId, equals(original.ownerId));
      expect(restored.ownerName, equals(original.ownerName));
      expect(restored.status, equals(original.status));
      expect(restored.title, equals(original.title));
      expect(restored.description, equals(original.description));
      expect(restored.category, equals(original.category));
      expect(restored.location, equals(original.location));
      expect(restored.eventDate, equals(original.eventDate));
      expect(restored.createdAt, equals(original.createdAt));
      expect(restored.updatedAt, equals(original.updatedAt));
      expect(restored.resolvedClaimId, equals(original.resolvedClaimId));
    });
  });

  group('Claim', () {
    final now = DateTime(2026, 1, 15, 10, 30);
    final decidedAt = DateTime(2026, 1, 16, 12, 0);

    Claim createClaim({
      String status = 'pending',
      String? claimantContact,
      String? ownerHandoverNote,
      DateTime? decidedAtValue,
    }) => Claim(
      id: 'claim1',
      listingId: 'listing1',
      listingOwnerId: 'user1',
      listingTitle: 'Found Keys',
      claimantId: 'user2',
      claimantName: 'Claimer',
      message: 'These are my keys, I lost them on Monday',
      claimantContact: claimantContact,
      status: ClaimStatus.values.byName(status),
      ownerHandoverNote: ownerHandoverNote,
      createdAt: now,
      decidedAt: decidedAtValue,
    );

    test('can be constructed with all required fields', () {
      final claim = createClaim();
      expect(claim.id, equals('claim1'));
      expect(claim.listingId, equals('listing1'));
      expect(claim.listingOwnerId, equals('user1'));
      expect(claim.listingTitle, equals('Found Keys'));
      expect(claim.claimantId, equals('user2'));
      expect(claim.claimantName, equals('Claimer'));
      expect(claim.message, equals('These are my keys, I lost them on Monday'));
      expect(claim.claimantContact, isNull);
      expect(claim.status, equals(ClaimStatus.pending));
      expect(claim.ownerHandoverNote, isNull);
      expect(claim.createdAt, equals(now));
      expect(claim.decidedAt, isNull);
    });

    test('isPending returns true for pending status', () {
      expect(createClaim().isPending, isTrue);
    });

    test('isPending returns false for accepted status', () {
      expect(createClaim(status: 'accepted').isPending, isFalse);
    });

    test('isPending returns false for rejected status', () {
      expect(createClaim(status: 'rejected').isPending, isFalse);
    });

    test('isDecided returns true for accepted status', () {
      expect(createClaim(status: 'accepted').isDecided, isTrue);
    });

    test('isDecided returns true for rejected status', () {
      expect(createClaim(status: 'rejected').isDecided, isTrue);
    });

    test('isDecided returns false for pending status', () {
      expect(createClaim().isDecided, isFalse);
    });

    test('toMap serializes all fields correctly', () {
      final claim = createClaim(
        claimantContact: 'john@example.com',
        ownerHandoverNote: 'Available at front desk',
        status: 'accepted',
        decidedAtValue: decidedAt,
      );
      final map = claim.toMap();
      expect(map['listingId'], equals('listing1'));
      expect(map['listingOwnerId'], equals('user1'));
      expect(map['listingTitle'], equals('Found Keys'));
      expect(map['claimantId'], equals('user2'));
      expect(map['claimantName'], equals('Claimer'));
      expect(
        map['message'],
        equals('These are my keys, I lost them on Monday'),
      );
      expect(map['claimantContact'], equals('john@example.com'));
      expect(map['status'], equals('accepted'));
      expect(map['ownerHandoverNote'], equals('Available at front desk'));
      expect(map['createdAt'], equals(now));
      expect(map['decidedAt'], equals(decidedAt));
    });

    test('toMap handles null optional fields as empty strings', () {
      final claim = createClaim();
      final map = claim.toMap();
      expect(map['claimantContact'], equals(''));
      expect(map['ownerHandoverNote'], equals(''));
    });

    test('fromMap deserializes correctly', () {
      final map = {
        'listingId': 'listing1',
        'listingOwnerId': 'user1',
        'listingTitle': 'Found Keys',
        'claimantId': 'user2',
        'claimantName': 'Claimer',
        'message': 'These are my keys, I lost them on Monday',
        'claimantContact': 'john@example.com',
        'status': 'pending',
        'ownerHandoverNote': '',
        'createdAt': DateTime(2026, 1, 15, 10, 30),
        'decidedAt': null,
      };
      final claim = Claim.fromMap('claim1', map);
      expect(claim.id, equals('claim1'));
      expect(claim.listingId, equals('listing1'));
      expect(claim.listingOwnerId, equals('user1'));
      expect(claim.listingTitle, equals('Found Keys'));
      expect(claim.claimantId, equals('user2'));
      expect(claim.claimantName, equals('Claimer'));
      expect(claim.message, equals('These are my keys, I lost them on Monday'));
      expect(claim.claimantContact, equals('john@example.com'));
      expect(claim.status, equals(ClaimStatus.pending));
      expect(claim.ownerHandoverNote, isNull);
      expect(claim.decidedAt, isNull);
    });

    test('fromMap handles empty string optional fields as null', () {
      final map = {
        'listingId': 'listing1',
        'listingOwnerId': 'user1',
        'listingTitle': 'Found Keys',
        'claimantId': 'user2',
        'claimantName': 'Claimer',
        'message': 'These are my keys',
        'claimantContact': '',
        'status': 'pending',
        'ownerHandoverNote': '',
        'createdAt': DateTime(2026, 1, 15, 10, 30),
        'decidedAt': null,
      };
      final claim = Claim.fromMap('claim1', map);
      expect(claim.claimantContact, isNull);
      expect(claim.ownerHandoverNote, isNull);
    });

    test('fromMap handles decidedAt and ownerHandoverNote', () {
      final map = {
        'listingId': 'listing1',
        'listingOwnerId': 'user1',
        'listingTitle': 'Found Keys',
        'claimantId': 'user2',
        'claimantName': 'Claimer',
        'message': 'These are my keys',
        'claimantContact': 'john@example.com',
        'status': 'accepted',
        'ownerHandoverNote': 'Available at front desk',
        'createdAt': DateTime(2026, 1, 15, 10, 30),
        'decidedAt': DateTime(2026, 1, 16, 12, 0),
      };
      final claim = Claim.fromMap('claim1', map);
      expect(claim.status, equals(ClaimStatus.accepted));
      expect(claim.ownerHandoverNote, equals('Available at front desk'));
      expect(claim.decidedAt, equals(DateTime(2026, 1, 16, 12, 0)));
    });

    test('round-trip: toMap -> fromMap preserves data', () {
      final original = createClaim(
        claimantContact: 'john@example.com',
        ownerHandoverNote: 'Available at front desk',
        status: 'accepted',
        decidedAtValue: decidedAt,
      );
      final map = original.toMap();
      final restored = Claim.fromMap('claim1', map);
      expect(restored.id, equals(original.id));
      expect(restored.listingId, equals(original.listingId));
      expect(restored.listingOwnerId, equals(original.listingOwnerId));
      expect(restored.listingTitle, equals(original.listingTitle));
      expect(restored.claimantId, equals(original.claimantId));
      expect(restored.claimantName, equals(original.claimantName));
      expect(restored.message, equals(original.message));
      expect(restored.claimantContact, equals(original.claimantContact));
      expect(restored.status, equals(original.status));
      expect(restored.ownerHandoverNote, equals(original.ownerHandoverNote));
      expect(restored.createdAt, equals(original.createdAt));
      expect(restored.decidedAt, equals(original.decidedAt));
    });
  });

  group('Listing status transition behavior', () {
    test('LostItem can transition from open to resolved (recovered)', () {
      final item = LostItem(
        id: '1',
        ownerId: 'user1',
        ownerName: 'Owner',
        status: ListingStatus.open,
        title: 'Test',
        description: 'Desc',
        category: ItemCategory.other,
        location: 'Loc',
        eventDate: DateTime.now(),
        createdAt: DateTime.now(),
      );
      expect(item.status, equals(ListingStatus.open));
      expect(item.canBeManuallyResolved, isTrue);
    });

    test('LostItem can transition from open to closed (withdrawn)', () {
      final item = LostItem(
        id: '1',
        ownerId: 'user1',
        ownerName: 'Owner',
        status: ListingStatus.open,
        title: 'Test',
        description: 'Desc',
        category: ItemCategory.other,
        location: 'Loc',
        eventDate: DateTime.now(),
        createdAt: DateTime.now(),
      );
      expect(item.canBeClosed, isTrue);
    });

    test('FoundItem cannot be manually resolved', () {
      final item = FoundItem(
        id: '1',
        ownerId: 'user1',
        ownerName: 'Owner',
        status: ListingStatus.open,
        title: 'Test',
        description: 'Desc',
        category: ItemCategory.other,
        location: 'Loc',
        eventDate: DateTime.now(),
        createdAt: DateTime.now(),
      );
      expect(item.canBeManuallyResolved, isFalse);
    });

    test('FoundItem can be closed when open', () {
      final item = FoundItem(
        id: '1',
        ownerId: 'user1',
        ownerName: 'Owner',
        status: ListingStatus.open,
        title: 'Test',
        description: 'Desc',
        category: ItemCategory.other,
        location: 'Loc',
        eventDate: DateTime.now(),
        createdAt: DateTime.now(),
      );
      expect(item.canBeClosed, isTrue);
    });

    test('resolved and closed are terminal states', () {
      expect(ListingStatus.resolved.isTerminal, isTrue);
      expect(ListingStatus.closed.isTerminal, isTrue);
      expect(ListingStatus.open.isTerminal, isFalse);
    });
  });

  group('Claim decision behavior', () {
    test('pending claims can be decided', () {
      final claim = Claim(
        id: '1',
        listingId: 'listing1',
        listingOwnerId: 'user1',
        listingTitle: 'Test',
        claimantId: 'user2',
        claimantName: 'Claimer',
        message: 'Test message',
        status: ClaimStatus.pending,
        createdAt: DateTime.now(),
      );
      expect(claim.isPending, isTrue);
      expect(claim.isDecided, isFalse);
    });

    test('accepted claim is decided', () {
      final claim = Claim(
        id: '1',
        listingId: 'listing1',
        listingOwnerId: 'user1',
        listingTitle: 'Test',
        claimantId: 'user2',
        claimantName: 'Claimer',
        message: 'Test message',
        status: ClaimStatus.accepted,
        createdAt: DateTime.now(),
        decidedAt: DateTime.now(),
      );
      expect(claim.isDecided, isTrue);
      expect(claim.isPending, isFalse);
    });

    test('rejected claim is decided', () {
      final claim = Claim(
        id: '1',
        listingId: 'listing1',
        listingOwnerId: 'user1',
        listingTitle: 'Test',
        claimantId: 'user2',
        claimantName: 'Claimer',
        message: 'Test message',
        status: ClaimStatus.rejected,
        createdAt: DateTime.now(),
        decidedAt: DateTime.now(),
      );
      expect(claim.isDecided, isTrue);
      expect(claim.isPending, isFalse);
    });
  });

  group('DateTime serialization uses plain Dart types', () {
    test('Listing.toMap uses DateTime (not Timestamp)', () {
      final item = LostItem(
        id: '1',
        ownerId: 'user1',
        ownerName: 'Owner',
        status: ListingStatus.open,
        title: 'Test',
        description: 'Desc',
        category: ItemCategory.other,
        location: 'Loc',
        eventDate: DateTime(2026, 1, 10, 14, 0),
        createdAt: DateTime(2026, 1, 15, 10, 30),
      );
      final map = item.toMap();
      expect(map['eventDate'], isA<DateTime>());
      expect(map['createdAt'], isA<DateTime>());
    });

    test('Claim.toMap uses DateTime (not Timestamp)', () {
      final claim = Claim(
        id: '1',
        listingId: 'listing1',
        listingOwnerId: 'user1',
        listingTitle: 'Test',
        claimantId: 'user2',
        claimantName: 'Claimer',
        message: 'Test message',
        status: ClaimStatus.pending,
        createdAt: DateTime(2026, 1, 15, 10, 30),
      );
      final map = claim.toMap();
      expect(map['createdAt'], isA<DateTime>());
    });

    test('UserProfile.toMap uses DateTime (not Timestamp)', () {
      final profile = UserProfile(
        uid: 'user1',
        displayName: 'John',
        email: 'john@example.com',
        createdAt: DateTime(2026, 1, 15, 10, 30),
      );
      final map = profile.toMap();
      expect(map['createdAt'], isA<DateTime>());
    });
  });

  group('Optional fields and null handling', () {
    test('Listing optional fields default to null', () {
      final item = LostItem(
        id: '1',
        ownerId: 'user1',
        ownerName: 'Owner',
        status: ListingStatus.open,
        title: 'Test',
        description: 'Desc',
        category: ItemCategory.other,
        location: 'Loc',
        eventDate: DateTime.now(),
        createdAt: DateTime.now(),
      );
      expect(item.updatedAt, isNull);
      expect(item.resolvedClaimId, isNull);
    });

    test('Claim optional fields default to null', () {
      final claim = Claim(
        id: '1',
        listingId: 'listing1',
        listingOwnerId: 'user1',
        listingTitle: 'Test',
        claimantId: 'user2',
        claimantName: 'Claimer',
        message: 'Test message',
        status: ClaimStatus.pending,
        createdAt: DateTime.now(),
      );
      expect(claim.claimantContact, isNull);
      expect(claim.ownerHandoverNote, isNull);
      expect(claim.decidedAt, isNull);
    });

    test('UserProfile phone is optional', () {
      final profile = UserProfile(
        uid: 'user1',
        displayName: 'John',
        email: 'john@example.com',
        phone: null,
        createdAt: DateTime.now(),
      );
      expect(profile.phone, isNull);
    });
  });
}
