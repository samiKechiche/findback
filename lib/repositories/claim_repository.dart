import '../models/claim.dart';

/// Abstract contract for claim operations.
abstract class ClaimRepository {
  /// Stream of claims submitted by the given user, ordered by creation date descending.
  Stream<List<Claim>> watchSubmittedBy(String claimantId);

  /// Stream of claims received on the given user's listings, ordered by creation date descending.
  Stream<List<Claim>> watchReceivedBy(String ownerId);

  /// Submit a new claim on a found item listing.
  Future<void> submitClaim({
    required String listingId,
    required String message,
    String? contact,
  });

  /// Accept a claim, resolving the associated found listing atomically.
  Future<void> acceptClaim({required String claimId, String? handoverNote});

  /// Reject a claim.
  Future<void> rejectClaim(String claimId);
}
