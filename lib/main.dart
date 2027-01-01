import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';

import 'firebase_options.dart';
import 'app.dart';
import 'models/claim.dart';
import 'repositories/firebase_auth_repository.dart';
import 'repositories/firestore_listing_repository.dart';
import 'repositories/claim_repository.dart';
import 'providers/auth_provider.dart';
import 'providers/listings_provider.dart';
import 'providers/claims_provider.dart';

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
          create: (_) => ListingsProvider(FirestoreListingRepository()),
        ),
        ChangeNotifierProvider(
          create: (_) => ClaimsProvider(_PlaceholderClaimRepository()),
        ),
      ],
      child: const App(),
    );
  }
}
