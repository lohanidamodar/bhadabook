import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/tokens.dart';
import '../../core/ui/views.dart';
import '../../core/util/responsive.dart';
import '../../l10n/app_localizations.dart';
import 'models/room.dart';
import 'providers/ledger_providers.dart';
import 'services/billing_calculator.dart';
import 'widgets/add_room_dialog.dart';
import 'widgets/room_card.dart';
import 'widgets/room_detail_pane.dart';
import 'widgets/summary_banner.dart';

/// The Rooms & Ledger destination.
///
/// Adapts across breakpoints via `core/util/responsive.dart`:
/// - Compact (`< 600px`): single-column room list + modal detail sheet
/// - Medium (`600–1023px`): two-column room grid + modal detail sheet
/// - Expanded (`>= 1024px`): master-detail split pane
class LedgerScreen extends ConsumerWidget {
  const LedgerScreen({super.key});

  Future<void> _openDetailSheet(
    BuildContext context,
    WidgetRef ref,
    Room room,
  ) async {
    ref.read(ledgerNotifierProvider.notifier).selectRoom(room.id);
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (sheetContext) => FractionallySizedBox(
        heightFactor: 0.88,
        child: Consumer(
          builder: (context, sheetRef, _) {
            final state = sheetRef.watch(ledgerNotifierProvider);
            final current = state.rooms.firstWhere(
              (r) => r.id == room.id,
              orElse: () => room,
            );
            return RoomDetailPane(
              room: current,
              readings: state.readingsForRoom(current.id),
              onClose: () => Navigator.of(sheetContext).pop(),
            );
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(ledgerNotifierProvider);
    final summary = ref.watch(ledgerSummaryProvider);

    if (state.rooms.isEmpty) {
      return EmptyView(
        icon: Icons.apartment_outlined,
        title: l10n.ledgerEmptyTitle,
        message: l10n.ledgerEmptyBody,
        action: FilledButton.icon(
          onPressed: () => showAddRoomDialog(context, ref),
          icon: const Icon(Icons.add),
          label: Text(l10n.roomAddAction),
        ),
      );
    }

    if (context.isExpanded) {
      final selected = state.selectedRoom;
      return Row(
        key: const ValueKey('ledger-master-detail'),
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            flex: 5,
            child: FocusTraversalGroup(
              child: ListView(
                padding: const EdgeInsets.all(Spacing.lg),
                children: [
                  SummaryBanner(summary: summary),
                  const SizedBox(height: Spacing.lg),
                  for (var i = 0; i < state.rooms.length; i++) ...[
                    if (i > 0) const SizedBox(height: Spacing.md),
                    RoomCard(
                      room: state.rooms[i],
                      bill: BillingCalculator.calculateBill(
                        room: state.rooms[i],
                      ),
                      isSelected: selected?.id == state.rooms[i].id,
                      onTap: () => ref
                          .read(ledgerNotifierProvider.notifier)
                          .selectRoom(state.rooms[i].id),
                    ),
                  ],
                ],
              ),
            ),
          ),
          const VerticalDivider(width: 1),
          Expanded(
            flex: 6,
            child: FocusTraversalGroup(
              child: selected == null
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(Spacing.xl),
                        child: Text(l10n.ledgerSelectRoomPrompt),
                      ),
                    )
                  : RoomDetailPane(
                      room: selected,
                      readings: state.readingsForRoom(selected.id),
                    ),
            ),
          ),
        ],
      );
    }

    if (context.isMedium) {
      // Dynamic two-column grid using paired rows so cards grow naturally at
      // 200% text scale without RenderFlex overflow.
      final rows = <List<Room>>[];
      for (var i = 0; i < state.rooms.length; i += 2) {
        final end = (i + 2 < state.rooms.length) ? i + 2 : state.rooms.length;
        rows.add(state.rooms.sublist(i, end));
      }

      return ListView(
        key: const ValueKey('ledger-tablet-grid'),
        padding: context.pagePadding,
        children: [
          SummaryBanner(summary: summary),
          const SizedBox(height: Spacing.lg),
          for (var r = 0; r < rows.length; r++) ...[
            if (r > 0) const SizedBox(height: Spacing.md),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: RoomCard(
                    room: rows[r][0],
                    bill: BillingCalculator.calculateBill(room: rows[r][0]),
                    onTap: () => _openDetailSheet(context, ref, rows[r][0]),
                  ),
                ),
                const SizedBox(width: Spacing.md),
                Expanded(
                  child: rows[r].length > 1
                      ? RoomCard(
                          room: rows[r][1],
                          bill: BillingCalculator.calculateBill(
                            room: rows[r][1],
                          ),
                          onTap: () =>
                              _openDetailSheet(context, ref, rows[r][1]),
                        )
                      : const SizedBox.shrink(),
                ),
              ],
            ),
          ],
        ],
      );
    }

    // Compact (< 600px): single-column room list with bottom FAB clearance.
    return ListView(
      key: const ValueKey('ledger-mobile-list'),
      padding: EdgeInsets.fromLTRB(
        Spacing.gutter,
        Spacing.gutter,
        Spacing.gutter,
        Spacing.fabClearance,
      ),
      children: [
        SummaryBanner(summary: summary),
        const SizedBox(height: Spacing.lg),
        for (var i = 0; i < state.rooms.length; i++) ...[
          if (i > 0) const SizedBox(height: Spacing.md),
          RoomCard(
            room: state.rooms[i],
            bill: BillingCalculator.calculateBill(room: state.rooms[i]),
            onTap: () => _openDetailSheet(context, ref, state.rooms[i]),
          ),
        ],
      ],
    );
  }
}
