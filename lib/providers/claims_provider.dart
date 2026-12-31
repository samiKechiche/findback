import 'package:flutter/foundation.dart';

import '../models/claim.dart';
import '../repositories/claim_repository.dart';

/// Placeholder provider for claims state.
/// Day 6-7 will implement full functionality.
class ClaimsProvider extends ChangeNotifier {
  // ignore: unused_field
  final ClaimRepository _repository;

  final List<Claim> _received = [];
  final List<Claim> _submitted = [];
  bool _isLoading = false; // ignore: prefer_final_fields
  String? _error;

  ClaimsProvider(this._repository);

  List<Claim> get received => List.unmodifiable(_received);
  List<Claim> get submitted => List.unmodifiable(_submitted);
  bool get isLoading => _isLoading;
  String? get error => _error;

  // Placeholder methods - to be implemented in Day 6-7
  Future<void> submitClaim({
    required String listingId,
    required String message,
    String? contact,
  }) async {
    // TODO: Implement in Day 6
  }

  Future<void> acceptClaim({
    required String claimId,
    String? handoverNote,
  }) async {
    // TODO: Implement in Day 7
  }

  Future<void> rejectClaim(String claimId) async {
    // TODO: Implement in Day 7
  }
}
