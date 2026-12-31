import 'package:flutter/material.dart';

import '../models/listing.dart';
import '../models/listing_type.dart';
import '../models/listing_status.dart';
import '../models/item_category.dart';

/// Card widget for displaying a listing in lists.
class ListingCard extends StatelessWidget {
  final Listing listing;
  final bool isOwner;

  const ListingCard({super.key, required this.listing, this.isOwner = false});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      child: InkWell(
        onTap: () {
          // TODO: Navigate to listing detail
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text('Detail view coming soon')));
        },
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header: type badge, status, category
              Row(
                children: [
                  _TypeBadge(type: listing.type),
                  const SizedBox(width: 8),
                  _StatusBadge(status: listing.status),
                  const Spacer(),
                  _CategoryChip(category: listing.category),
                ],
              ),
              const SizedBox(height: 12),
              // Title
              Text(
                listing.title,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              // Description preview
              Text(
                listing.description,
                style: theme.textTheme.bodyMedium,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 12),
              // Meta info: location, date, owner
              Row(
                children: [
                  Icon(
                    Icons.location_on_outlined,
                    size: 16,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      listing.location,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Icon(
                    Icons.calendar_today_outlined,
                    size: 16,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    _formatDate(listing.eventDate),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
              if (isOwner) ...[
                const SizedBox(height: 12),
                Divider(color: theme.colorScheme.outlineVariant),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () {
                          // TODO: Show claim management for found items
                        },
                        icon: const Icon(Icons.gavel_outlined, size: 18),
                        label: const Text('Claims'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    if (listing.type == ListingType.lost &&
                        listing.status == ListingStatus.open)
                      Expanded(
                        child: FilledButton.icon(
                          onPressed: () {
                            // TODO: Mark as recovered
                          },
                          icon: const Icon(
                            Icons.check_circle_outlined,
                            size: 18,
                          ),
                          label: const Text('Recovered'),
                        ),
                      )
                    else if (listing.status == ListingStatus.open)
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () {
                            // TODO: Withdraw listing
                          },
                          icon: const Icon(Icons.close_outlined, size: 18),
                          label: const Text('Withdraw'),
                        ),
                      ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }
}

class _TypeBadge extends StatelessWidget {
  final ListingType type;

  const _TypeBadge({required this.type});

  @override
  Widget build(BuildContext context) {
    final isLost = type == ListingType.lost;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: isLost
            ? Theme.of(context).colorScheme.errorContainer
            : Theme.of(context).colorScheme.tertiaryContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        type.label,
        style: Theme.of(context).textTheme.labelMedium?.copyWith(
          color: isLost
              ? Theme.of(context).colorScheme.onErrorContainer
              : Theme.of(context).colorScheme.onTertiaryContainer,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final ListingStatus status;

  const _StatusBadge({required this.status});

  @override
  Widget build(BuildContext context) {
    Color color;
    switch (status) {
      case ListingStatus.open:
        color = Colors.green;
        break;
      case ListingStatus.resolved:
        color = Colors.blue;
        break;
      case ListingStatus.closed:
        color = Colors.grey;
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        status.label,
        style: Theme.of(context).textTheme.labelMedium
            ?.copyWith(color: color, fontWeight: FontWeight.w600),
      ),
    );
  }
}

class _CategoryChip extends StatelessWidget {
  final ItemCategory category;

  const _CategoryChip({required this.category});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _categoryIcon(category),
          const SizedBox(width: 4),
          Text(
            category.label,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }

  Widget _categoryIcon(ItemCategory category) {
    switch (category) {
      case ItemCategory.electronics:
        return const Icon(Icons.devices_outlined, size: 16);
      case ItemCategory.clothingAccessories:
        return const Icon(Icons.checkroom_outlined, size: 16);
      case ItemCategory.keys:
        return const Icon(Icons.key_outlined, size: 16);
      case ItemCategory.documents:
        return const Icon(Icons.description_outlined, size: 16);
      case ItemCategory.bags:
        return const Icon(Icons.luggage_outlined, size: 16);
      case ItemCategory.jewelry:
        return const Icon(Icons.diamond_outlined, size: 16);
      case ItemCategory.books:
        return const Icon(Icons.menu_book_outlined, size: 16);
      case ItemCategory.other:
        return const Icon(Icons.category_outlined, size: 16);
    }
  }
}
