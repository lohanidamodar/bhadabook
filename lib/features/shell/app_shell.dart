import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/settings/app_settings.dart';
import '../../core/settings/settings_controller.dart';
import '../../core/theme/tokens.dart';
import '../../core/util/responsive.dart';
import '../../l10n/app_localizations.dart';
import '../ledger/widgets/add_room_dialog.dart';

/// One navigation destination.
class ShellDestination {
  const ShellDestination({
    required this.label,
    required this.icon,
    required this.selectedIcon,
  });

  final String label;
  final IconData icon;
  final IconData selectedIcon;
}

/// The app's adaptive navigation chrome.
///
/// Owns the [Scaffold], the [AppBar], global desktop keyboard shortcuts
/// (`Cmd/Ctrl + K` to add a room), and the three responsive navigation
/// surfaces:
/// - Compact (`< 600px`): bottom [NavigationBar] + modal drawer + quick-entry FAB
/// - Medium (`600–1023px`): [NavigationRail]
/// - Expanded (`>= 1024px`): persistent inline [NavigationDrawer]
class AppShell extends ConsumerWidget {
  const AppShell({required this.navigationShell, super.key});

  final StatefulNavigationShell navigationShell;

  /// Destinations, in branch order. Settings is always last — the router
  /// builds its branches in exactly this order.
  static List<ShellDestination> destinationsOf(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return [
      ShellDestination(
        label: l10n.navLedger,
        icon: Icons.apartment_outlined,
        selectedIcon: Icons.apartment,
      ),
      ShellDestination(
        label: l10n.navMeter,
        icon: Icons.electric_meter_outlined,
        selectedIcon: Icons.electric_meter,
      ),
      ShellDestination(
        label: l10n.navSettings,
        icon: Icons.settings_outlined,
        selectedIcon: Icons.settings,
      ),
    ];
  }

  void _go(int index) {
    navigationShell.goBranch(
      index,
      initialLocation: index == navigationShell.currentIndex,
    );
  }

  void _toggleTheme(BuildContext context, WidgetRef ref) {
    final brightness = Theme.of(context).brightness;
    final next = brightness == Brightness.dark
        ? AppThemeMode.light
        : AppThemeMode.dark;
    ref.read(settingsControllerProvider.notifier).setThemeMode(next);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final destinations = destinationsOf(context);
    final l10n = AppLocalizations.of(context);
    final index = navigationShell.currentIndex;
    final isCompact = context.isCompact;
    final isMedium = context.isMedium;
    final isExpanded = context.isExpanded;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return CallbackShortcuts(
      bindings: <ShortcutActivator, VoidCallback>{
        const SingleActivator(LogicalKeyboardKey.keyK, control: true): () =>
            showAddRoomDialog(context, ref),
        const SingleActivator(LogicalKeyboardKey.keyK, meta: true): () =>
            showAddRoomDialog(context, ref),
      },
      child: Focus(
        skipTraversal: true,
        child: Scaffold(
          appBar: AppBar(
            title: Text(destinations[index].label),
            actions: index == 0
                ? [
                    IconButton(
                      onPressed: () => showAddRoomDialog(context, ref),
                      tooltip: l10n.roomAddTooltip,
                      icon: const Icon(Icons.add_home_outlined),
                    ),
                    IconButton(
                      onPressed: () => _toggleTheme(context, ref),
                      tooltip: l10n.toggleThemeTooltip,
                      icon: Icon(
                        isDark
                            ? Icons.light_mode_outlined
                            : Icons.dark_mode_outlined,
                      ),
                    ),
                  ]
                : null,
          ),
          // Modal drawer on compact widths; expanded widths render it inline.
          drawer: isCompact
              ? _AppDrawer(
                  destinations: destinations,
                  selectedIndex: index,
                  onSelected: (i) {
                    Navigator.of(context).pop();
                    _go(i);
                  },
                )
              : null,
          body: Row(
            children: [
              if (isMedium) ...[
                FocusTraversalGroup(
                  child: NavigationRail(
                    selectedIndex: index,
                    onDestinationSelected: _go,
                    labelType: NavigationRailLabelType.all,
                    destinations: [
                      for (final destination in destinations)
                        NavigationRailDestination(
                          icon: Icon(destination.icon),
                          selectedIcon: Icon(destination.selectedIcon),
                          label: Text(destination.label),
                        ),
                    ],
                  ),
                ),
                const VerticalDivider(width: 1),
              ] else if (isExpanded) ...[
                FocusTraversalGroup(
                  child: _AppDrawer(
                    destinations: destinations,
                    selectedIndex: index,
                    onSelected: _go,
                  ),
                ),
                const VerticalDivider(width: 1),
              ],
              Expanded(child: FocusTraversalGroup(child: navigationShell)),
            ],
          ),
          floatingActionButton: isCompact && index == 0
              ? FloatingActionButton(
                  onPressed: () => _go(1),
                  tooltip: l10n.meterQuickEntryTooltip,
                  child: const Icon(Icons.add),
                )
              : null,
          bottomNavigationBar: isCompact
              ? FocusTraversalGroup(
                  child: NavigationBar(
                    selectedIndex: index,
                    onDestinationSelected: _go,
                    destinations: [
                      for (final destination in destinations)
                        NavigationDestination(
                          icon: Icon(destination.icon),
                          selectedIcon: Icon(destination.selectedIcon),
                          label: destination.label,
                        ),
                    ],
                  ),
                )
              : null,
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
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        for (final destination in destinations)
          NavigationDrawerDestination(
            icon: Icon(destination.icon),
            selectedIcon: Icon(destination.selectedIcon),
            label: Flexible(
              child: Text(destination.label, overflow: TextOverflow.ellipsis),
            ),
          ),
      ],
    );
  }
}
