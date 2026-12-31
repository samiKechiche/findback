/// The status of a listing.
enum ListingStatus { open, resolved, closed }

extension ListingStatusExtension on ListingStatus {
  String get label => switch (this) {
    ListingStatus.open => 'Open',
    ListingStatus.resolved => 'Resolved',
    ListingStatus.closed => 'Closed',
  };

  String get name => switch (this) {
    ListingStatus.open => 'open',
    ListingStatus.resolved => 'resolved',
    ListingStatus.closed => 'closed',
  };

  bool get isTerminal =>
      this == ListingStatus.resolved || this == ListingStatus.closed;
}
