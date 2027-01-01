// App smoke test for FindBack.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:findback/repositories/auth_repository.dart';
import 'package:findback/repositories/listing_repository.dart';
import 'package:findback/repositories/claim_repository.dart';
import 'package:findback/providers/auth_provider.dart';
import 'package:findback/providers/listings_provider.dart';
import 'package:findback/providers/claims_provider.dart';
import 'package:findback/models/auth_session.dart';
import 'package:findback/models/user_profile.dart';
import 'package:findback/models/listing.dart';
import 'package:findback/models/listing_type.dart';
import 'package:findback/models/item_category.dart';
import 'package:findback/models/claim.dart';
import 'package:findback/app.dart';

// Placeholder AuthRepository for testing.
class _TestAuthRepository implements AuthRepository {
  @override
  Stream<AuthSession?> watchAuthState() => Stream.value(null);

  @override
  Future<AuthSession> register({
    required String displayName,
    required String email,
    required String password,
  }) async => throw UnimplementedError('Test');

  @override
  Future<void> signIn({
    required String email,
    required String password,
  }) async => throw UnimplementedError('Test');

  @override
  Future<void> sendPasswordReset(String email) async =>
      throw UnimplementedError('Test');

  @override
  Future<void> signOut() async => throw UnimplementedError('Test');

  @override
  Future<UserProfile?> loadProfile(String uid) async =>
      throw UnimplementedError('Test');

  @override
  Future<void> updateProfile({
    required String displayName,
    String? phone,
  }) async => throw UnimplementedError('Test');

  @override
  Future<AuthSession> createProfileForExistingUser({
    required String displayName,
    String? phone,
  }) async => throw UnimplementedError('Test');
}

// Placeholder ListingRepository for testing.
class _TestListingRepository implements ListingRepository {
  @override
  Stream<List<Listing>> watchOpenListings() => Stream.value([]);

  @override
  Stream<List<Listing>> watchListingsOf(String ownerId) => Stream.value([]);

  @override
  Future<Listing?> getListing(String id) async =>
      throw UnimplementedError('Test');

  @override
  Future<String> createListing({
    required ListingType type,
    required String title,
    required ItemCategory category,
    required String description,
    required String location,
    required DateTime eventDate,
  }) async => throw UnimplementedError('Test');

  @override
  Future<void> markRecovered(String listingId) async =>
      throw UnimplementedError('Test');

  @override
  Future<void> closeListing(String listingId) async =>
      throw UnimplementedError('Test');
}

// Placeholder ClaimRepository for testing.
class _TestClaimRepository implements ClaimRepository {
  @override
  Stream<List<Claim>> watchSubmittedBy(String claimantId) => Stream.value([]);

  @override
  Stream<List<Claim>> watchReceivedBy(String ownerId) => Stream.value([]);

  @override
  Future<void> submitClaim({
    required String listingId,
    required String message,
    String? contact,
  }) async => throw UnimplementedError('Test');

  @override
  Future<void> acceptClaim({
    required String claimId,
    String? handoverNote,
  }) async => throw UnimplementedError('Test');

  @override
  Future<void> rejectClaim(String claimId) async =>
      throw UnimplementedError('Test');
}

/// Test app that uses placeholder repositories (no Firebase) but real App widget.
class _TestApp extends StatelessWidget {
  const _TestApp();

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => AuthProvider(_TestAuthRepository()),
        ),
        ChangeNotifierProvider(
          create: (_) => ListingsProvider(_TestListingRepository()),
        ),
        ChangeNotifierProvider(
          create: (_) => ClaimsProvider(_TestClaimRepository()),
        ),
      ],
      child: const App(),
    );
  }
}

void main() {
  testWidgets('App launches and shows login screen when unauthenticated', (
    WidgetTester tester,
  ) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const _TestApp());

    // Wait for the auth state to settle (splash -> login)
    await tester.pumpAndSettle();

    // Verify that the login screen is shown (unauthenticated state).
    // Check for the AppBar title "Login" (only one AppBar should exist)
    expect(find.byType(AppBar), findsOneWidget);
    expect(find.text('Welcome back'), findsOneWidget);
  });

  testWidgets('Navigate to register screen', (WidgetTester tester) async {
    await tester.pumpWidget(const _TestApp());

    // Wait for the auth state to settle (splash -> login)
    await tester.pumpAndSettle();

    // Tap the register link (the button at the bottom - use last to avoid AppBar title)
    await tester.tap(find.text('Register').last);
    await tester.pumpAndSettle();

    // Verify register screen is shown
    expect(find.text('Create an account'), findsOneWidget);
    expect(find.byType(AppBar), findsOneWidget);

    // Go back to login
    await tester.tap(find.text('Login').last);
    await tester.pumpAndSettle();

    expect(find.text('Welcome back'), findsOneWidget);
  });
}
