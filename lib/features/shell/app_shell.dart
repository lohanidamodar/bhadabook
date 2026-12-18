import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/tokens.dart';
import '../../core/util/responsive.dart';
import '../../l10n/app_localizations.dart';

/// One navigation destination.
class ShellDestination {
  const ShellDestination({required this.label, required this.icon});

  final String label;
  final IconData icon;
}

/// The app's navigation chrome.
///
/// Owns the [Scaffold], the [AppBar] and the navigation surfaces; destinations
/// supply body content only. That split is what lets the drawer be reachable
/// from every destination — a nested Scaffold would capture the hamburger and
/// find no drawer on it.
///
/// Each navigation surface and the content area is its own
/// [FocusTraversalGroup], so Tab finishes the navigation before it enters the
/// content. Without them, Tab follows reading order, row by row across the
/// whole window, and once a screen has something focusable level with the
/// top of the navigation (a search field, a row of filters) it alternates
/// between the two.
///
/// Adapts by width: a bottom bar on a phone, a rail once there is room.
class AppShell extends StatelessWidget {
  const AppShell({required this.navigationShell, super.key});

  final StatefulNavigationShell navigationShell;

  /// Destinations, in branch order. Settings is always last — the router
  /// builds its branches in exactly this order.
  static List<ShellDestination> destinationsOf(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return [
      ShellDestination(label: l10n.navLedger, icon: Icons.circle_outlined),
      ShellDestination(label: l10n.navMeter, icon: Icons.circle_outlined),
      ShellDestination(label: l10n.navSettings, icon: Icons.settings_outlined),
    ];
  }

  void _go(int index) {
    navigationShell.goBranch(
      index,
      // Tapping the active destination returns to that branch's root, which
      // is what every platform's tab bar does.
      initialLocation: index == navigationShell.currentIndex,
    );
  }

  @override
  Widget build(BuildContext context) {
    final destinations = destinationsOf(context);
    final index = navigationShell.currentIndex;
    final useRail = context.useRail;

    return Scaffold(
      appBar: AppBar(title: Text(destinations[index].label)),
      // Modal on a phone; the wide layout below shows it inline instead.
      drawer: useRail
          ? null
          : _AppDrawer(
              destinations: destinations,
              selectedIndex: index,
              onSelected: (i) {
                Navigator.of(context).pop();
                _go(i);
              },
            ),
      body: Row(
        children: [
          if (useRail) ...[
            FocusTraversalGroup(
              child: NavigationRail(
                selectedIndex: index,
                onDestinationSelected: _go,
                labelType: context.isExpanded
                    ? NavigationRailLabelType.none
                    : NavigationRailLabelType.all,
                extended: context.isExpanded,
                destinations: [
                  for (final destination in destinations)
                    NavigationRailDestination(
                      icon: Icon(destination.icon),
                      label: Text(destination.label),
                    ),
                ],
              ),
            ),
            const VerticalDivider(width: 1),
          ],
          Expanded(child: FocusTraversalGroup(child: navigationShell)),
        ],
      ),
      bottomNavigationBar: useRail
          ? null
          : FocusTraversalGroup(
              child: NavigationBar(
                selectedIndex: index,
                onDestinationSelected: _go,
                destinations: [
                  for (final destination in destinations)
                    NavigationDestination(
                      icon: Icon(destination.icon),
                      label: destination.label,
                    ),
                ],
              ),
            ),
    );
  }
}

class _AppDrawer extends StatelessWidget {
  const _AppDrawer({
    required this.destinations,
    required this.selectedIndex,
    required this.onSelected,
  });

  final List<ShellDestination> destinations;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return NavigationDrawer(
      selectedIndex: selectedIndex,
      onDestinationSelected: onSelected,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            Spacing.xl,
            Spacing.xl,
            Spacing.lg,
            Spacing.lg,
          ),
          child: Text(
            AppLocalizations.of(context).appTitle,
            style: theme.textTheme.titleLarge,
          ),
        ),
        for (final destination in destinations)
          NavigationDrawerDestination(
            icon: Icon(destination.icon),
            label: Text(destination.label),
          ),
      ],
    );
  }
}
