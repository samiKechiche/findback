import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import 'dashboard_screen.dart';
import 'explore_screen.dart';
import 'my_reports_screen.dart';
import 'profile_screen.dart';

/// Main authenticated home shell with bottom navigation bar and navigation drawer.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;

  static final List<Widget> _screens = [
    const DashboardScreen(),
    const ExploreScreen(),
    const MyReportsScreen(),
    const ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: _getAppBarTitle(),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => Navigator.pushNamed(context, '/create'),
            tooltip: 'Create report',
          ),
        ],
      ),
      drawer: _buildDrawer(context),
      body: _screens[_selectedIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) =>
            setState(() => _selectedIndex = index),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            selectedIcon: Icon(Icons.dashboard),
            label: 'Dashboard',
          ),
          NavigationDestination(
            icon: Icon(Icons.explore_outlined),
            selectedIcon: Icon(Icons.explore),
            label: 'Explore',
          ),
          NavigationDestination(
            icon: Icon(Icons.assignment_outlined),
            selectedIcon: Icon(Icons.assignment),
            label: 'My Reports',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outlined),
            selectedIcon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.pushNamed(context, '/create'),
        icon: const Icon(Icons.add),
        label: const Text('Report'),
      ),
    );
  }

  Widget _getAppBarTitle() {
    switch (_selectedIndex) {
      case 0:
        return const Text('Dashboard');
      case 1:
        return const Text('Explore');
      case 2:
        return const Text('My Reports');
      case 3:
        return const Text('Profile');
      default:
        return const Text('FindBack');
    }
  }

  Widget _buildDrawer(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    return Drawer(
      child: SafeArea(
        child: Column(
          children: [
            DrawerHeader(
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primaryContainer,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  CircleAvatar(
                    radius: 30,
                    backgroundColor: Theme.of(context).colorScheme.primary,
                    child: Text(
                      authProvider.profile?.displayName.isNotEmpty == true
                          ? authProvider.profile!.displayName[0].toUpperCase()
                          : '?',
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.onPrimary,
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    authProvider.profile?.displayName ?? 'Unknown',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  Text(
                    authProvider.profile?.email ?? '',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: EdgeInsets.zero,
                children: [
                  _DrawerTile(
                    icon: Icons.dashboard_outlined,
                    label: 'Dashboard',
                    onTap: () => _navigateTo(0, context),
                  ),
                  _DrawerTile(
                    icon: Icons.explore_outlined,
                    label: 'Explore',
                    onTap: () => _navigateTo(1, context),
                  ),
                  _DrawerTile(
                    icon: Icons.add_circle_outline,
                    label: 'Create Report',
                    onTap: () => Navigator.pushNamed(context, '/create'),
                  ),
                  _DrawerTile(
                    icon: Icons.assignment_outlined,
                    label: 'My Reports',
                    onTap: () => _navigateTo(2, context),
                  ),
                  _DrawerTile(
                    icon: Icons.gavel_outlined,
                    label: 'Claims',
                    onTap: () => Navigator.pushNamed(context, '/claims'),
                  ),
                  const Divider(),
                  _DrawerTile(
                    icon: Icons.person_outlined,
                    label: 'Profile',
                    onTap: () => _navigateTo(3, context),
                  ),
                ],
              ),
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.logout_outlined),
              title: const Text('Logout'),
              onTap: () async {
                Navigator.pop(context);
                await context.read<AuthProvider>().signOut();
              },
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  void _navigateTo(int index, BuildContext context) {
    Navigator.pop(context);
    setState(() => _selectedIndex = index);
  }
}

class _DrawerTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _DrawerTile({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(leading: Icon(icon), title: Text(label), onTap: onTap);
  }
}
