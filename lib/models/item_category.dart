/// The category of an item in a listing.
enum ItemCategory {
  electronics,
  clothingAccessories,
  keys,
  documents,
  bags,
  jewelry,
  books,
  other,
}

extension ItemCategoryExtension on ItemCategory {
  String get label => switch (this) {
    ItemCategory.electronics => 'Electronics',
    ItemCategory.clothingAccessories => 'Clothing & Accessories',
    ItemCategory.keys => 'Keys',
    ItemCategory.documents => 'Documents',
    ItemCategory.bags => 'Bags',
    ItemCategory.jewelry => 'Jewelry',
    ItemCategory.books => 'Books',
    ItemCategory.other => 'Other',
  };

  String get name => switch (this) {
    ItemCategory.electronics => 'electronics',
    ItemCategory.clothingAccessories => 'clothingAccessories',
    ItemCategory.keys => 'keys',
    ItemCategory.documents => 'documents',
    ItemCategory.bags => 'bags',
    ItemCategory.jewelry => 'jewelry',
    ItemCategory.books => 'books',
    ItemCategory.other => 'other',
  };

  // Material Icons for each category
  int get iconCodePoint => switch (this) {
    ItemCategory.electronics => 0xe32c, // Icons.devices
    ItemCategory.clothingAccessories => 0xe323, // Icons.checkroom
    ItemCategory.keys => 0xe8c9, // Icons.key
    ItemCategory.documents => 0xe8aa, // Icons.description
    ItemCategory.bags => 0xe8f1, // Icons.luggage
    ItemCategory.jewelry => 0xe41a, // Icons.diamond
    ItemCategory.books => 0xe868, // Icons.menu_book
    ItemCategory.other => 0xe5d5, // Icons.category
  };
}
