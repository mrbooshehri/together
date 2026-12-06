import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

import '../../app/shell_widgets.dart';
import '../../design_system/design_system.dart';
import '../../domain/value_types.dart';
import 'care_inventory.dart';

typedef InventorySave = Future<void> Function(
  InventoryItem item, {
  required bool isNew,
});

String unitLabel(String unit, int? quantity) {
  const singular = {'items': 'item', 'packs': 'pack', 'boxes': 'box'};
  return quantity == 1 ? singular[unit.toLowerCase()] ?? unit : unit;
}

String stockLabel(StockStatus status) => switch (status) {
  StockStatus.sufficient => 'In stock',
  StockStatus.low => 'Low stock',
  StockStatus.out => 'Out of stock',
  StockStatus.unknown => 'Not checked',
};
String expiryLabel(ExpiryStatus status) => switch (status) {
  ExpiryStatus.none => 'No expiry recorded',
  ExpiryStatus.valid => 'Not expired',
  ExpiryStatus.soon => 'Expiring soon',
  ExpiryStatus.expired => 'Expired',
};
Color stockColor(StockStatus status) => switch (status) {
  StockStatus.sufficient => const Color(0xff83ad8b),
  StockStatus.low => const Color(0xffb98a46),
  StockStatus.out => const Color(0xffb87868),
  StockStatus.unknown => const Color(0xff858a85),
};
IconData categoryIcon(InventoryCategory category) => switch (category) {
  InventoryCategory.period => Icons.spa_outlined,
  InventoryCategory.comfort => Icons.favorite_border,
  InventoryCategory.food => Icons.local_cafe_outlined,
  InventoryCategory.medication => Icons.medication_outlined,
  InventoryCategory.other => Icons.inventory_2_outlined,
};
Color categoryColor(InventoryCategory category) => switch (category) {
  InventoryCategory.period || InventoryCategory.other => TogetherColors.sage,
  InventoryCategory.comfort ||
  InventoryCategory.medication => TogetherColors.blue,
  InventoryCategory.food => TogetherColors.cream,
};

class CareKit extends StatefulWidget {
  const CareKit({
    super.key,
    required this.items,
    required this.now,
    required this.onSave,
    required this.onDelete,
  });
  final List<InventoryItem> items;
  final DateTime now;
  final InventorySave onSave;
  final Future<void> Function(String id) onDelete;
  @override
  State<CareKit> createState() => _CareKitState();
}

class _CareKitState extends State<CareKit> {
  int filter = 0;
  Future<void> form([InventoryItem? item]) async {
    await showTogetherModal<InventoryItem>(
      context,
      (_) => _InventoryForm(
        item: item,
        now: widget.now,
        onSave: (value) => widget.onSave(value, isNew: item == null),
      ),
      isDismissible: false,
      enableDrag: false,
    );
  }

  Future<void> _persist(InventoryItem item) async {
    try {
      await widget.onSave(item, isNew: false);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.maybeOf(context)?.showSnackBar(
        const SnackBar(content: Text('Could not update this inventory item.')),
      );
    }
  }

  Future<void> details(InventoryItem item) async {
    final action = await showTogetherModal<String>(
      context,
      (_) => _InventoryDetails(item: item, now: widget.now),
    );
    if (!mounted) return;
    if (action == 'edit') {
      await form(item);
    } else if (action == 'delete') {
      final confirmed = await showTogetherDialog<bool>(
        context,
        builder: (context) => AlertDialog(
          title: const Text('Delete item?'),
          content: Text('Remove ${item.name} from the care kit?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Delete'),
            ),
          ],
        ),
      );
      if (confirmed == true) {
        try {
          await widget.onDelete(item.id);
        } catch (_) {
          if (mounted) {
            ScaffoldMessenger.maybeOf(context)?.showSnackBar(
              const SnackBar(content: Text('Could not delete this item.')),
            );
          }
        }
      }
    } else if (action == 'check') {
      final quantity = await showTogetherDialog<int>(
        context,
        builder: (_) => _CheckQuantity(item: item),
      );
      if (quantity != null) {
        await _persist(item.copyWith(quantity: quantity, checked: widget.now));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final summary = InventorySummary(widget.items, widget.now);
    final shown = widget.items
        .where(
          (item) => switch (filter) {
            1 => item.stock == StockStatus.low || item.stock == StockStatus.out,
            2 => item.usable(widget.now),
            _ => true,
          },
        )
        .toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TogetherGradientCard(
          gradient: TogetherGradient.moments,
          child: DefaultTextStyle.merge(
            style: const TextStyle(color: TogetherColors.ink),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    const Expanded(child: Text('Your care kit')),
                    const Icon(
                      Icons.inventory_2_outlined,
                      color: TogetherColors.ink,
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  summary.headline,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    color: TogetherColors.ink,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  widget.items.isEmpty
                      ? 'Build a little collection of the things she needs and loves.'
                      : 'Keep the essentials ready.',
                ),
                const Divider(height: 28),
                Row(
                  children: [
                    for (final (value, label) in [
                      (summary.total, 'Tracked items'),
                      (summary.sufficient, 'Sufficient stock'),
                    ])
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '$value',
                              style: theme.textTheme.headlineSmall?.copyWith(
                                color: TogetherColors.ink,
                              ),
                            ),
                            Text(
                              label,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: TogetherColors.lightSecondaryText,
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 24),
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 12,
          children: [
            Text('The essentials.', style: theme.textTheme.headlineSmall),
            _CompactAction(
              label: 'Add item',
              icon: Icons.add,
              onTap: () => form(),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (widget.items.isEmpty)
          TogetherEmptyState(
            icon: Icons.inventory_2_outlined,
            title: 'Your care kit is empty.',
            description: 'Start with her everyday essentials, favorite snacks or comfort supplies.',
            action: FilledButton(
              onPressed: () => form(),
              child: const Text('Add first item'),
            ),
          )
        else ...[
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final (index, label) in [
                (0, 'All'),
                (1, 'Restock ${summary.restock}'),
                (2, 'In stock'),
              ])
                TogetherFilterPill(
                  key: ValueKey('care-kit-filter-$index'),
                  label: label,
                  selected: filter == index,
                  onPressed: () => setState(() => filter = index),
                ),
            ],
          ),
          const SizedBox(height: 12),
          if (shown.isEmpty)
            const TogetherEmptyState(
              title: 'Nothing here yet.',
              description: 'No items match this filter.',
            ),
          for (var index = 0; index < shown.length; index++) ...[
            if (index > 0) const SizedBox(height: 12),
            _InventoryCard(
              item: shown[index],
              now: widget.now,
              onDetails: () => details(shown[index]),
              onChange: (q) => _persist(shown[index].copyWith(quantity: q)),
            ),
          ],
        ],
      ],
    );
  }
}

class _InventoryCard extends StatelessWidget {
  const _InventoryCard({
    required this.item,
    required this.now,
    required this.onDetails,
    required this.onChange,
  });
  final InventoryItem item;
  final DateTime now;
  final VoidCallback onDetails;
  final ValueChanged<int> onChange;
  @override
  Widget build(BuildContext context) => TogetherCard(
    padding: const EdgeInsets.all(12),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        InkWell(
          onTap: onDetails,
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: categoryColor(item.category),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  categoryIcon(item.category),
                  color: TogetherColors.ink,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.name,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    Text(
                      item.brand?.isNotEmpty == true
                          ? item.brand!
                          : item.category.label,
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right),
            ],
          ),
        ),
        const Divider(height: 24),
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 8,
          runSpacing: 4,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Builder(
                  builder: (context) {
                    final expiry = item.expiryStatus(now);
                    final warning =
                        expiry == ExpiryStatus.soon ||
                        expiry == ExpiryStatus.expired;
                    final color = warning
                        ? (expiry == ExpiryStatus.expired
                              ? const Color(0xffb87868)
                              : const Color(0xffb98a46))
                        : stockColor(item.stock);
                    return Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.circle, size: 9, color: color),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            warning
                                ? expiryLabel(expiry)
                                : stockLabel(item.stock),
                          ),
                        ),
                      ],
                    );
                  },
                ),
                Text(
                  item.quantity == null
                      ? 'Quantity · unknown'
                      : 'Quantity · ${unitLabel(item.unit, item.quantity)}',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _QuantityButton(
                  label: 'Decrease ${item.name}',
                  icon: Icons.remove,
                  enabled: item.quantity != null && item.quantity! > 0,
                  onTap: () => onChange(item.quantity! - 1),
                ),
                Text(item.quantity?.toString() ?? '—'),
                _QuantityButton(
                  label: 'Increase ${item.name}',
                  icon: Icons.add,
                  enabled: true,
                  accent: true,
                  onTap: () => onChange((item.quantity ?? 0) + 1),
                ),
              ],
            ),
          ],
        ),
      ],
    ),
  );
}

class _CompactAction extends StatelessWidget {
  const _CompactAction({
    required this.label,
    required this.icon,
    required this.onTap,
  });
  final String label;
  final IconData icon;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: label,
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(999),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 48),
        child: Center(
          widthFactor: 1,
          child: Container(
            height: 32,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: TogetherColors.sage,
              borderRadius: BorderRadius.circular(999),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 16, color: TogetherColors.ink),
                const SizedBox(width: 6),
                Text(
                  label,
                  style: Theme.of(context).textTheme.labelMedium
                      ?.copyWith(color: TogetherColors.ink),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

class _QuantityButton extends StatelessWidget {
  const _QuantityButton({
    required this.label,
    required this.icon,
    required this.enabled,
    required this.onTap,
    this.accent = false,
  });
  final String label;
  final IconData icon;
  final bool enabled, accent;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Tooltip(
    message: label,
    child: InkResponse(
      onTap: enabled ? onTap : null,
      radius: 24,
      child: SizedBox(
        width: 48,
        height: 48,
        child: Center(
          child: Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: accent
                  ? TogetherColors.sage
                  : Theme.of(context).brightness == Brightness.dark
                  ? TogetherColors.darkBorder
                  : Theme.of(context).colorScheme.surfaceContainerHighest,
            ),
            child: Icon(
              icon,
              size: 18,
              color: enabled
                  ? (accent
                        ? TogetherColors.ink
                        : Theme.of(context).colorScheme.onSurface)
                  : Theme.of(context).colorScheme.onSurface
                        .withValues(alpha: .38),
            ),
          ),
        ),
      ),
    ),
  );
}

class _InventoryDetails extends StatelessWidget {
  const _InventoryDetails({required this.item, required this.now});
  final InventoryItem item;
  final DateTime now;
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final format = DateFormat.yMMMd(Localizations.localeOf(context).toString());
    return SafeArea(
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.circle,
                    size: 10,
                    color: categoryColor(item.category),
                  ),
                  const SizedBox(width: 8),
                  Expanded(child: Text(item.category.label)),
                  IconButton.filledTonal(
                    tooltip: 'Close',
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
              Text(item.name, style: theme.textTheme.headlineMedium),
              if (item.brand?.isNotEmpty == true) Text(item.brand!),
              const SizedBox(height: 16),
              Text(
                item.quantity == null
                    ? 'Quantity: Not checked'
                    : 'Quantity: ${item.quantity} ${unitLabel(item.unit, item.quantity)}',
              ),
              Text(
                'Minimum stock: ${item.minimum} ${unitLabel(item.unit, item.minimum)}',
              ),
              Text(
                'Stock status: ${item.expiryStatus(now) == ExpiryStatus.expired ? 'Expired' : stockLabel(item.stock)}',
              ),
              Text(
                'Expiry: ${item.expiry == null ? 'No expiry recorded' : '${format.format(item.expiry!)} · ${expiryLabel(item.expiryStatus(now))}'}',
              ),
              Text(
                'Last checked: ${item.checked == null ? 'Not checked' : format.format(item.checked!)}',
              ),
              if (item.notes?.isNotEmpty == true) ...[
                const SizedBox(height: 12),
                const Text('Notes'),
                Text(item.notes!),
              ],
              const SizedBox(height: 16),
              TextButton(
                onPressed: () => Navigator.pop(context, 'edit'),
                child: const Text('Edit item'),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context, 'check'),
                child: const Text('Mark as checked'),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context, 'delete'),
                child: const Text('Delete item'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CheckQuantity extends StatefulWidget {
  const _CheckQuantity({required this.item});
  final InventoryItem item;
  @override
  State<_CheckQuantity> createState() => _CheckQuantityState();
}

class _CheckQuantityState extends State<_CheckQuantity> {
  late final controller = TextEditingController(
    text: widget.item.quantity?.toString() ?? '',
  );
  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Confirm quantity'),
    content: TextField(
      controller: controller,
      keyboardType: TextInputType.number,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      decoration: const InputDecoration(labelText: 'Actual quantity'),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Cancel'),
      ),
      TextButton(
        onPressed: () {
          final value = int.tryParse(controller.text);
          if (value != null) Navigator.pop(context, value);
        },
        child: const Text('Confirm'),
      ),
    ],
  );
}

class _InventoryForm extends StatefulWidget {
  const _InventoryForm({
    required this.item,
    required this.now,
    required this.onSave,
  });
  final InventoryItem? item;
  final DateTime now;
  final Future<void> Function(InventoryItem item) onSave;
  @override
  State<_InventoryForm> createState() => _InventoryFormState();
}

class _InventoryFormState extends State<_InventoryForm> {
  final formKey = GlobalKey<FormState>();
  late final TextEditingController name, brand, quantity, minimum, unit, notes;
  late InventoryCategory category;
  late String unitChoice;
  DateTime? expiry;
  bool dirty = false;
  bool canLeave = false;
  bool saving = false;
  String? saveError;
  @override
  void initState() {
    super.initState();
    final item = widget.item;
    name = TextEditingController(text: item?.name ?? '');
    brand = TextEditingController(text: item?.brand ?? '');
    quantity = TextEditingController(text: item?.quantity?.toString() ?? '');
    minimum = TextEditingController(text: item?.minimum.toString() ?? '1');
    unit = TextEditingController(text: item?.unit ?? 'items');
    unitChoice = item == null
        ? 'items'
        : (['items', 'packs', 'boxes'].contains(item.unit)
              ? item.unit
              : 'Custom');
    notes = TextEditingController(text: item?.notes ?? '');
    category = item?.category ?? InventoryCategory.period;
    expiry = item?.expiry;
    for (final controller in [name, brand, quantity, minimum, unit, notes]) {
      controller.addListener(_changed);
    }
  }

  void _changed() {
    dirty = true;
  }

  @override
  void dispose() {
    for (final controller in [name, brand, quantity, minimum, unit, notes]) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> leave([InventoryItem? result]) async {
    if (result == null && dirty) {
      final discard = await showTogetherDialog<bool>(
        context,
        barrierDismissible: false,
        builder: (context) => AlertDialog(
          title: const Text('Discard changes?'),
          content: const Text('Your unsaved changes will be lost.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Keep editing'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Discard'),
            ),
          ],
        ),
      );
      if (discard != true) return;
    }
    if (!mounted) return;
    setState(() => canLeave = true);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) Navigator.of(context).pop(result);
    });
  }

  Future<void> save() async {
    if (saving) return;
    if (!formKey.currentState!.validate()) return;
    final existing = widget.item;
    final item = InventoryItem(
      id: existing?.id ?? SecureUuidV4Generator().next().value,
      name: name.text.trim(),
      category: category,
      canonicalCategoryCode: existing?.category == category
          ? existing?.canonicalCategoryCode
          : null,
      quantity: int.tryParse(quantity.text.trim()),
      minimum: int.parse(minimum.text.trim()),
      unit: unit.text.trim(),
      brand: brand.text.trim(),
      expiry: expiry,
      checked: existing?.checked,
      notes: notes.text.trim(),
      createdAt: existing?.createdAt ?? widget.now,
      modifiedAt: widget.now,
    );
    setState(() {
      saving = true;
      saveError = null;
    });
    try {
      await widget.onSave(item);
    } catch (_) {
      if (mounted) {
        setState(() {
          saving = false;
          saveError =
              'Could not save this inventory item. Your edits are still here.';
        });
      }
      return;
    }
    await leave(item);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final inset = MediaQuery.viewInsetsOf(context).bottom;
    final inputColor = theme.brightness == Brightness.dark
        ? TogetherColors.darkCanvas
        : TogetherColors.canvas;
    final format = DateFormat.yMMMd(Localizations.localeOf(context).toString());
    InputDecoration decoration(String hint) => InputDecoration(
      hintText: hint,
      filled: true,
      fillColor: inputColor,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide.none,
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    );
    Widget field(String label, Widget input) => Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(label, style: theme.textTheme.labelLarge),
          const SizedBox(height: 6),
          input,
        ],
      ),
    );
    final quantityField = field(
      'Current quantity',
      TextFormField(
        controller: quantity,
        keyboardType: TextInputType.number,
        decoration: decoration('Unknown'),
        validator: (v) =>
            v == null ||
                v.trim().isEmpty ||
                (int.tryParse(v.trim()) != null && int.parse(v.trim()) >= 0)
            ? null
            : 'Enter a non-negative whole number',
      ),
    );
    final minimumField = field(
      'Minimum stock',
      TextFormField(
        controller: minimum,
        keyboardType: TextInputType.number,
        decoration: decoration('Minimum stock'),
        validator: (v) =>
            v != null &&
                int.tryParse(v.trim()) != null &&
                int.parse(v.trim()) >= 0
            ? null
            : 'Enter a non-negative whole number',
      ),
    );
    return PopScope(
      canPop: canLeave,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) leave();
      },
      child: LayoutBuilder(
        builder: (context, constraints) => AnimatedPadding(
          duration: const Duration(milliseconds: 150),
          padding: EdgeInsets.only(bottom: inset),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: (constraints.maxHeight - inset).clamp(
                0,
                double.infinity,
              ),
            ),
            child: SafeArea(
              top: false,
              child: Form(
                key: formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Flexible(
                      child: SingleChildScrollView(
                        key: const ValueKey('inventory-form-scroll'),
                        padding: const EdgeInsets.fromLTRB(24, 0, 24, 0),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              widget.item == null
                                  ? 'Add an essential.'
                                  : 'Edit essential.',
                              style: theme.textTheme.headlineSmall,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Keep track of the things she needs and loves.',
                              style: theme.textTheme.bodyMedium,
                            ),
                            const SizedBox(height: 20),
                            field(
                              'Item name',
                              TextFormField(
                                key: const ValueKey('inventory-name'),
                                controller: name,
                                decoration: decoration('Item name'),
                                validator: (v) => v == null || v.trim().isEmpty
                                    ? 'Enter an item name'
                                    : null,
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.only(bottom: 16),
                              child: TogetherDropdownField<InventoryCategory>(
                                key: const ValueKey('inventory-category'),
                                label: 'Category',
                                value: category,
                                options: [
                                  for (final value in InventoryCategory.values)
                                    TogetherDropdownOption(
                                      value: value,
                                      label: value.label,
                                    ),
                                ],
                                onChanged: (value) => setState(() {
                                  category = value!;
                                  dirty = true;
                                }),
                              ),
                            ),
                            if (category == InventoryCategory.medication)
                              const Padding(
                                padding: EdgeInsets.only(bottom: 16),
                                child: Text(
                                  'Record only medication already approved for her use. Together does not recommend medications, dosages or treatment schedules.',
                                ),
                              ),
                            field(
                              'Preferred brand (optional)',
                              TextFormField(
                                controller: brand,
                                decoration: decoration('Preferred brand'),
                              ),
                            ),
                            LayoutBuilder(
                              builder: (context, constraints) {
                                if (constraints.maxWidth < 320 ||
                                    MediaQuery.textScalerOf(context).scale(14) >
                                        18) {
                                  return Column(
                                    children: [quantityField, minimumField],
                                  );
                                }
                                return Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Expanded(child: quantityField),
                                    const SizedBox(width: 12),
                                    Expanded(child: minimumField),
                                  ],
                                );
                              },
                            ),
                            Padding(
                              padding: const EdgeInsets.only(bottom: 16),
                              child: TogetherDropdownField<String>(
                                label: 'Unit',
                                value: unitChoice,
                                options: const [
                                  TogetherDropdownOption(
                                    value: 'items',
                                    label: 'Items',
                                  ),
                                  TogetherDropdownOption(
                                    value: 'packs',
                                    label: 'Packs',
                                  ),
                                  TogetherDropdownOption(
                                    value: 'boxes',
                                    label: 'Boxes',
                                  ),
                                  TogetherDropdownOption(
                                    value: 'Custom',
                                    label: 'Custom',
                                  ),
                                ],
                                onChanged: (value) => setState(() {
                                  unitChoice = value!;
                                  unit.text = value == 'Custom' ? '' : value;
                                  dirty = true;
                                }),
                              ),
                            ),
                            if (unitChoice == 'Custom')
                              field(
                                'Custom unit',
                                TextFormField(
                                  key: const ValueKey('inventory-custom-unit'),
                                  controller: unit,
                                  decoration: decoration('Custom unit'),
                                  validator: (v) =>
                                      v == null || v.trim().isEmpty
                                      ? 'Enter a unit'
                                      : null,
                                ),
                              ),
                            if (saveError != null)
                              Padding(
                                padding: const EdgeInsets.only(bottom: 12),
                                child: Text(
                                  saveError!,
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: theme.colorScheme.error,
                                  ),
                                ),
                              ),
                            Padding(
                              padding: const EdgeInsets.only(bottom: 16),
                              child: TogetherDateField(
                                label: 'Expiry date (optional)',
                                value: expiry == null
                                    ? null
                                    : format.format(expiry!),
                                placeholder: 'Add expiry date',
                                onPressed: () async {
                                  final picked = await showTogetherDatePicker(
                                    context: context,
                                    initialDate: expiry ?? widget.now,
                                    currentDate: widget.now,
                                    firstDate: DateTime(1900),
                                    lastDate: DateTime(2200),
                                    purposeLabel: 'Select expiry date',
                                  );
                                  if (picked != null) {
                                    setState(() {
                                      expiry = picked;
                                      dirty = true;
                                    });
                                  }
                                },
                              ),
                            ),
                            if (expiry != null)
                              TextButton(
                                onPressed: () => setState(() {
                                  expiry = null;
                                  dirty = true;
                                }),
                                child: const Text('Remove expiry'),
                              ),
                            field(
                              'Notes (optional)',
                              TextFormField(
                                controller: notes,
                                minLines: 3,
                                maxLines: 5,
                                decoration: decoration('Notes'),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    Padding(
                      key: const ValueKey('inventory-form-footer'),
                      padding: const EdgeInsets.fromLTRB(24, 16, 24, 16),
                      child: Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () => leave(),
                              child: const Text('Cancel'),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: FilledButton(
                              onPressed: saving ? null : save,
                              child: Text(saving ? 'Saving…' : 'Save item'),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
