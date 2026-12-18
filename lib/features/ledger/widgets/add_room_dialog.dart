import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/tokens.dart';
import '../../../core/ui/feedback.dart';
import '../../../l10n/app_localizations.dart';
import '../providers/ledger_providers.dart';
import '../services/billing_calculator.dart';

/// Opens the Add New Room dialog (also triggered via `Cmd/Ctrl + K`).
Future<void> showAddRoomDialog(BuildContext context, WidgetRef ref) {
  return showDialog<void>(
    context: context,
    builder: (_) => const AddRoomDialog(),
  );
}

/// Modal form to add a new room/tenant to the BhadaBook ledger.
class AddRoomDialog extends ConsumerStatefulWidget {
  const AddRoomDialog({super.key});

  @override
  ConsumerState<AddRoomDialog> createState() => _AddRoomDialogState();
}

class _AddRoomDialogState extends ConsumerState<AddRoomDialog> {
  final _formKey = GlobalKey<FormState>();
  final _floorController = TextEditingController(text: 'Second Floor');
  final _roomNumberController = TextEditingController();
  final _tenantController = TextEditingController();
  final _rentController = TextEditingController(text: '13000');
  final _rateController = TextEditingController(
    text: BillingCalculator.formatNumber(BillingCalculator.defaultRatePerUnit),
  );
  final _waterController = TextEditingController(text: '400');
  final _wasteController = TextEditingController(text: '150');
  final _meterController = TextEditingController(text: '1000');
  final _prevDueController = TextEditingController(text: '0');

  @override
  void dispose() {
    _floorController.dispose();
    _roomNumberController.dispose();
    _tenantController.dispose();
    _rentController.dispose();
    _rateController.dispose();
    _waterController.dispose();
    _wasteController.dispose();
    _meterController.dispose();
    _prevDueController.dispose();
    super.dispose();
  }

  String? _requiredValidator(String? value, AppLocalizations l10n) {
    if (value == null || value.trim().isEmpty) return l10n.validationRequired;
    return null;
  }

  String? _nonNegativeValidator(String? value, AppLocalizations l10n) {
    final parsed = double.tryParse((value ?? '').trim());
    if (parsed == null || parsed < 0) return l10n.validationNonNegativeNumber;
    return null;
  }

  String? _positiveValidator(String? value, AppLocalizations l10n) {
    final parsed = double.tryParse((value ?? '').trim());
    if (parsed == null || parsed <= 0) return l10n.validationPositiveNumber;
    return null;
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final l10n = AppLocalizations.of(context);
    final roomNumber = _roomNumberController.text.trim();
    ref
        .read(ledgerNotifierProvider.notifier)
        .addRoom(
          floor: _floorController.text,
          roomNumber: roomNumber,
          tenantName: _tenantController.text,
          baseRent: double.parse(_rentController.text.trim()),
          ratePerUnit: double.parse(_rateController.text.trim()),
          waterFee: double.parse(_waterController.text.trim()),
          wasteFee: double.parse(_wasteController.text.trim()),
          initialMeterReading: double.parse(_meterController.text.trim()),
          previousBalanceDue: double.parse(_prevDueController.text.trim()),
        );
    Navigator.of(context).pop();
    context.toast(l10n.roomAddedToast(roomNumber));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(l10n.roomAddDialogTitle),
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 460),
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: _floorController,
                  decoration: InputDecoration(
                    labelText: l10n.roomFloorLabel,
                    hintText: l10n.roomFloorHint,
                    border: const OutlineInputBorder(),
                  ),
                  validator: (v) => _requiredValidator(v, l10n),
                ),
                const SizedBox(height: Spacing.md),
                TextFormField(
                  controller: _roomNumberController,
                  autofocus: true,
                  decoration: InputDecoration(
                    labelText: l10n.roomNumberLabel,
                    hintText: l10n.roomNumberHint,
                    border: const OutlineInputBorder(),
                  ),
                  validator: (v) => _requiredValidator(v, l10n),
                ),
                const SizedBox(height: Spacing.md),
                TextFormField(
                  controller: _tenantController,
                  decoration: InputDecoration(
                    labelText: l10n.roomTenantLabel,
                    hintText: l10n.roomTenantHint,
                    border: const OutlineInputBorder(),
                  ),
                  validator: (v) => _requiredValidator(v, l10n),
                ),
                const SizedBox(height: Spacing.md),
                TextFormField(
                  controller: _rentController,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: InputDecoration(
                    labelText: l10n.roomBaseRentLabel,
                    border: const OutlineInputBorder(),
                  ),
                  validator: (v) => _positiveValidator(v, l10n),
                ),
                const SizedBox(height: Spacing.md),
                TextFormField(
                  controller: _rateController,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: InputDecoration(
                    labelText: l10n.roomRatePerUnitLabel,
                    border: const OutlineInputBorder(),
                  ),
                  validator: (v) => _nonNegativeValidator(v, l10n),
                ),
                const SizedBox(height: Spacing.md),
                TextFormField(
                  controller: _waterController,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: InputDecoration(
                    labelText: l10n.roomWaterFeeLabel,
                    border: const OutlineInputBorder(),
                  ),
                  validator: (v) => _nonNegativeValidator(v, l10n),
                ),
                const SizedBox(height: Spacing.md),
                TextFormField(
                  controller: _wasteController,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: InputDecoration(
                    labelText: l10n.roomWasteFeeLabel,
                    border: const OutlineInputBorder(),
                  ),
                  validator: (v) => _nonNegativeValidator(v, l10n),
                ),
                const SizedBox(height: Spacing.md),
                TextFormField(
                  controller: _meterController,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: InputDecoration(
                    labelText: l10n.roomInitialMeterLabel,
                    border: const OutlineInputBorder(),
                  ),
                  validator: (v) => _nonNegativeValidator(v, l10n),
                ),
                const SizedBox(height: Spacing.md),
                TextFormField(
                  controller: _prevDueController,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: InputDecoration(
                    labelText: l10n.roomPreviousDueLabel,
                    border: const OutlineInputBorder(),
                  ),
                  validator: (v) => _nonNegativeValidator(v, l10n),
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.actionCancel),
        ),
        FilledButton(onPressed: _submit, child: Text(l10n.actionAdd)),
      ],
    );
  }
}
