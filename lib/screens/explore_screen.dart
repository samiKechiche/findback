import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/listing_type.dart';
import '../models/item_category.dart';
import '../providers/listings_provider.dart';
import '../widgets/listing_card.dart';

/// Explore screen with search, filters, and listing cards.
class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key});

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  final _searchController = TextEditingController();
  ListingType? _typeFilter;
  ItemCategory? _categoryFilter;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ListingsProvider>();
    final listings = provider.filteredOpenListings;

    return Column(
      children: [
        // Search and filters
        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  labelText: 'Search',
                  hintText: 'Search by title, description...',
                  prefixIcon: const Icon(Icons.search),
                  border: const OutlineInputBorder(),
                  suffixIcon: _searchController.text.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear),
                          onPressed: () {
                            _searchController.clear();
                            provider.setSearchQuery('');
                          },
                        )
                      : null,
                ),
                onChanged: provider.setSearchQuery,
              ),
              const SizedBox(height: 12),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    // Type filter
                    _FilterChip(
                      label: 'All',
                      selected: _typeFilter == null,
                      onSelected: () {
                        setState(() => _typeFilter = null);
                        provider.setTypeFilter(null);
                      },
                    ),
                    const SizedBox(width: 8),
                    _FilterChip(
                      label: 'Lost',
                      selected: _typeFilter == ListingType.lost,
                      onSelected: () {
                        setState(() => _typeFilter = ListingType.lost);
                        provider.setTypeFilter(ListingType.lost);
                      },
                    ),
                    const SizedBox(width: 8),
                    _FilterChip(
                      label: 'Found',
                      selected: _typeFilter == ListingType.found,
                      onSelected: () {
                        setState(() => _typeFilter = ListingType.found);
                        provider.setTypeFilter(ListingType.found);
                      },
                    ),
                    const SizedBox(width: 16),
                    // Category filter
                    _FilterChip(
                      label: 'All Categories',
                      selected: _categoryFilter == null,
                      onSelected: () {
                        setState(() => _categoryFilter = null);
                        provider.setCategoryFilter(null);
                      },
                    ),
                    ...ItemCategory.values.map(
                      (cat) => Padding(
                        padding: const EdgeInsets.only(left: 8),
                        child: _FilterChip(
                          label: cat.label,
                          selected: _categoryFilter == cat,
                          onSelected: () {
                            setState(() => _categoryFilter = cat);
                            provider.setCategoryFilter(cat);
                          },
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        // Listing list
        Expanded(
          child: provider.isLoading
              ? const Center(child: CircularProgressIndicator())
              : listings.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.search_off,
                        size: 64,
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'No listings found',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Try adjusting your filters or search',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: listings.length,
                  itemBuilder: (context, index) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: ListingCard(listing: listings[index]),
                    );
                  },
                ),
        ),
      ],
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onSelected;

  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return FilterChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onSelected(),
      showCheckmark: false,
    );
  }
}
