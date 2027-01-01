import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';

import 'firebase_options.dart';
import 'app.dart';
import 'models/listing.dart';
import 'models/listing_type.dart';
import 'models/item_category.dart';
import 'models/claim.dart';
import 'repositories/firebase_auth_repository.dart';
import 'repositories/listing_repository.dart';
import 'repositories/claim_repository.dart';
import 'providers/auth_provider.dart';
import 'providers/listings_provider.dart';
import 'providers/claims_provider.dart';

/// Placeholder ListingRepository for Day 1 (Day 4 will implement).
class _PlaceholderListingRepository implements ListingRepository {
  @override
  Stream<List<Listing>> watchOpenListings() => Stream.value([]);

  @override
  Stream<List<Listing>> watchListingsOf(String ownerId) => Stream.value([]);

  @override
  Future<Listing?> getListing(String id) async =>
      throw UnimplementedError('Day 4');

  @override
  Future<void> createListing({
    required ListingType type,
    required String title,
    required ItemCategory category,
    required String description,
    required String location,
    required DateTime eventDate,
  }) async => throw UnimplementedError('Day 4');

  @override
  Future<void> markRecovered(String listingId) async =>
      throw UnimplementedError('Day 4');

  @override
  Future<void> closeListing(String listingId) async =>
      throw UnimplementedError('Day 4');
}

/// Placeholder ClaimRepository for Day 1 (Day 6-7 will implement).
class _PlaceholderClaimRepository implements ClaimRepository {
  @override
  Stream<List<Claim>> watchSubmittedBy(String claimantId) => Stream.value([]);

  @override
  Stream<List<Claim>> watchReceivedBy(String ownerId) => Stream.value([]);

  @override
  Future<void> submitClaim({
    required String listingId,
    required String message,
    String? contact,
  }) async => throw UnimplementedError('Day 6');

  @override
  Future<void> acceptClaim({
    required String claimId,
    String? handoverNote,
  }) async => throw UnimplementedError('Day 7');

  @override
  Future<void> rejectClaim(String claimId) async =>
      throw UnimplementedError('Day 7');
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Firebase
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  runApp(const FindBackApp());
}

class FindBackApp extends StatelessWidget {
  const FindBackApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => AuthProvider(FirebaseAuthRepository()),
        ),
        ChangeNotifierProvider(
          create: (_) => ListingsProvider(_PlaceholderListingRepository()),
        ),
        ChangeNotifierProvider(
          create: (_) => ClaimsProvider(_PlaceholderClaimRepository()),
        ),
      ],
      child: const App(),
    );
  }
}
