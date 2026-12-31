/// The status of a claim on a found item listing.
enum ClaimStatus { pending, accepted, rejected }

extension ClaimStatusExtension on ClaimStatus {
  String get label => switch (this) {
    ClaimStatus.pending => 'Pending',
    ClaimStatus.accepted => 'Accepted',
    ClaimStatus.rejected => 'Rejected',
  };

  String get name => switch (this) {
    ClaimStatus.pending => 'pending',
    ClaimStatus.accepted => 'accepted',
    ClaimStatus.rejected => 'rejected',
  };

  bool get isDecided =>
      this == ClaimStatus.accepted || this == ClaimStatus.rejected;
}
