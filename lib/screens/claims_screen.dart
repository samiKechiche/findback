import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/claims_provider.dart';

/// Claims screen with Received and My Submitted tabs.
class ClaimsScreen extends StatelessWidget {
  const ClaimsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ClaimsProvider>();

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Claims'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Received'),
              Tab(text: 'My Submitted'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            // Received claims
            _ClaimsList(
              claims: provider.received,
              emptyMessage: 'No claims received on your listings',
            ),
            // Submitted claims
            _ClaimsList(
              claims: provider.submitted,
              emptyMessage: 'You haven\'t submitted any claims yet',
            ),
          ],
        ),
      ),
    );
  }
}

class _ClaimsList extends StatelessWidget {
  final List claims;
  final String emptyMessage;

  const _ClaimsList({required this.claims, required this.emptyMessage});

  @override
  Widget build(BuildContext context) {
    if (claims.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.gavel_outlined,
              size: 64,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
            const SizedBox(height: 16),
            Text(
              emptyMessage,
              style: Theme.of(context).textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: claims.length,
      itemBuilder: (context, index) {
        // TODO: Implement ClaimCard widget
        return Card(
          child: ListTile(
            title: Text('Claim ${index + 1}'),
            subtitle: const Text('Placeholder - to be implemented in Day 6-7'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              // TODO: Navigate to claim detail
            },
          ),
        );
      },
    );
  }
}
