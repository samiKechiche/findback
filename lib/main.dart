import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';

import 'firebase_options.dart';
import 'app.dart';
import 'models/auth_session.dart';
import 'models/user_profile.dart';
import 'models/listing.dart';
import 'models/listing_type.dart';
import 'models/item_category.dart';
import 'models/claim.dart';
import 'repositories/auth_repository.dart';
import 'repositories/listing_repository.dart';
import 'repositories/claim_repository.dart';
import 'providers/auth_provider.dart';
import 'providers/listings_provider.dart';
import 'providers/claims_provider.dart';

// Firebase Auth and Firestore implementations will be added in Day 3-4
// For Day 1, we use placeholder implementations that throw UnimplementedError

/// Placeholder AuthRepository for Day 1.
class _PlaceholderAuthRepository implements AuthRepository {
  @override
  Stream<AuthSession?> watchAuthState() => Stream.value(null);

  @override
  Future<void> register({
    required String displayName,
    required String email,
    required String password,
  }) async => throw UnimplementedError('Day 3');

  @override
  Future<void> signIn({
    required String email,
    required String password,
  }) async => throw UnimplementedError('Day 3');

  @override
  Future<void> sendPasswordReset(String email) async =>
      throw UnimplementedError('Day 3');

  @override
  Future<void> signOut() async => throw UnimplementedError('Day 3');

  @override
  Future<UserProfile?> loadProfile(String uid) async =>
      throw UnimplementedError('Day 3');

  @override
  Future<void> updateProfile({
    required String displayName,
    String? phone,
  }) async => throw UnimplementedError('Day 3');

  @override
  Future<void> createProfileForExistingUser({
    required String uid,
    required String email,
    required String displayName,
    String? phone,
  }) async => throw UnimplementedError('Day 3');
}

/// Placeholder ListingRepository for Day 1.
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

/// Placeholder ClaimRepository for Day 1.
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
          create: (_) => AuthProvider(_PlaceholderAuthRepository()),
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
