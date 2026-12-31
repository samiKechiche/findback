/// The type of a listing: either a lost item report or a found item report.
enum ListingType { lost, found }

extension ListingTypeExtension on ListingType {
  String get label => switch (this) {
    ListingType.lost => 'Lost',
    ListingType.found => 'Found',
  };

  String get name => switch (this) {
    ListingType.lost => 'lost',
    ListingType.found => 'found',
  };
}
