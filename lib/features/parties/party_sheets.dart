import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/format.dart';
import '../../core/l10n.dart';
import '../../core/theme/colors.dart';
import '../../core/util/ui.dart';
import '../../core/widgets/cs_widgets.dart';
import '../../data/db/database.dart';
import '../../data/models.dart';
import '../../data/providers.dart';

class PartyPick {
  const PartyPick({this.id, this.name, this.walkIn = false});
  final String? id;
  final String? name;
  final bool walkIn;
}

Future<PartyPick?> pickParty(
  BuildContext context,
  WidgetRef ref, {
  required String kind,
  String? selectedId,
}) {
  return showCsSheet<PartyPick>(
    context,
    (sheetContext) => _PartyPickerSheet(
      kind: kind,
      selectedId: selectedId,
    ),
    scrollControlled: true,
  );
}

Future<PartyRow?> showPartyForm(
  BuildContext context, {
  required String kind,
  PartyRow? existing,
}) {
  return showCsSheet<PartyRow>(
    context,
    (_) => _PartyFormSheet(kind: kind, existing: existing),
    scrollControlled: true,
  );
}

class _PartyPickerSheet extends ConsumerStatefulWidget {
  const _PartyPickerSheet({required this.kind, this.selectedId});
  final String kind;
  final String? selectedId;

  @override
  ConsumerState<_PartyPickerSheet> createState() => _PartyPickerSheetState();
}

class _PartyPickerSheetState extends ConsumerState<_PartyPickerSheet> {
  final _search = TextEditingController();
  String _q = '';

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _addNew() async {
    final party = await showPartyForm(context, kind: widget.kind);
    if (party != null && mounted) {
      Navigator.of(context).pop(PartyPick(id: party.id, name: party.name));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final c = context.cs;
    final t = Theme.of(context).textTheme;
    final list = ref.watch(partiesProvider(widget.kind)).value ?? const <PartyBalance>[];
    final q = _q.trim().toLowerCase();
    final filtered = q.isEmpty
        ? list
        : [
            for (final p in list)
              if (p.party.name.toLowerCase().contains(q) ||
                  p.party.phone.contains(q))
                p,
          ];
    final isCustomer = widget.kind == 'customer';
    return Padding(
      padding: sheetInsets(context),
      child: SizedBox(
        height: MediaQuery.sizeOf(context).height * 0.72,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              isCustomer ? l.customer : l.supplier,
              style: t.headlineSmall,
            ),
            const SizedBox(height: 10),
            CsSearchField(
              hint: isCustomer ? l.customerSearchHint : l.supplierSearchHint,
              controller: _search,
              autofocus: false,
              onChanged: (v) => setState(() => _q = v),
            ),
            const SizedBox(height: 10),
            if (isCustomer && q.isEmpty)
              CsCard(
                onTap: () => Navigator.of(context).pop(
                  const PartyPick(walkIn: true),
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                color: widget.selectedId == null ? c.accentSoft : null,
                child: Row(
                  children: [
                    Icon(
                      Icons.directions_walk_rounded,
                      size: 22,
                      color: c.primary,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(l.walkIn, style: t.titleSmall),
                    ),
                    if (widget.selectedId == null)
                      Icon(Icons.check_rounded, color: c.primary, size: 20),
                  ],
                ),
              ),
            if (isCustomer) const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: Text(
                    l.all,
                    style: t.labelLarge?.copyWith(color: c.mute),
                  ),
                ),
                TextButton.icon(
                  onPressed: _addNew,
                  icon: const Icon(Icons.add_rounded, size: 18),
                  label: Text(l.add),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Expanded(
              child: filtered.isEmpty
                  ? Center(
                      child: Text(
                        isCustomer ? l.noCustomers : l.noSuppliers,
                        style: t.bodyMedium?.copyWith(color: c.mute),
                      ),
                    )
                  : ListView.separated(
                      itemCount: filtered.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 8),
                      itemBuilder: (context, i) {
                        final p = filtered[i];
                        final selected = p.party.id == widget.selectedId;
                        return CsCard(
                          onTap: () => Navigator.of(
                            context,
                          ).pop(PartyPick(id: p.party.id, name: p.party.name)),
                          color: selected ? c.primarySoft : null,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 10,
                          ),
                          child: Row(
                            children: [
                              CsAvatar(
                                p.party.name,
                                customer: isCustomer,
                                size: 38,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      p.party.name,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: t.titleSmall,
                                    ),
                                    if (p.party.phone.trim().isNotEmpty)
                                      Text(
                                        p.party.phone,
                                        style: t.labelSmall?.copyWith(
                                          color: c.mute,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                              if (p.balancePaise != 0)
                                Text(
                                  p.hasAdvance
                                      ? l.advance
                                      : formatMoney(p.balancePaise.abs()),
                                  style: t.labelSmall?.copyWith(
                                    color: p.hasAdvance ? c.green : c.red,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              if (selected) ...[
                                const SizedBox(width: 6),
                                Icon(
                                  Icons.check_rounded,
                                  size: 19,
                                  color: c.primary,
                                ),
                              ],
                            ],
                          ),
                        );
                      },
                    ),
            ),
            const SizedBox(height: 10),
          ],
        ),
      ),
    );
  }
}

class _PartyFormSheet extends ConsumerStatefulWidget {
  const _PartyFormSheet({required this.kind, this.existing});
  final String kind;
  final PartyRow? existing;

  @override
  ConsumerState<_PartyFormSheet> createState() => _PartyFormSheetState();
}

class _PartyFormSheetState extends ConsumerState<_PartyFormSheet> {
  final _form = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _phone;
  late final TextEditingController _address;
  late final TextEditingController _notes;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _name = TextEditingController(text: widget.existing?.name ?? '');
    _phone = TextEditingController(text: widget.existing?.phone ?? '');
    _address = TextEditingController(text: widget.existing?.address ?? '');
    _notes = TextEditingController(text: widget.existing?.notes ?? '');
  }

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _address.dispose();
    _notes.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _busy = true);
    try {
      final row = await ref
          .read(partiesRepositoryProvider)
          .saveParty(
            PartyDraft(
              id: widget.existing?.id,
              kind: widget.kind,
              name: _name.text,
              phone: _phone.text,
              address: _address.text,
              notes: _notes.text,
            ),
          );
      if (mounted) Navigator.of(context).pop(row);
    } catch (e) {
      if (mounted) {
        showToast(context, '${context.l.somethingWentWrong} $e', error: true);
        setState(() => _busy = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final t = Theme.of(context).textTheme;
    final isCustomer = widget.kind == 'customer';
    return Padding(
      padding: sheetInsets(context),
      child: SingleChildScrollView(
        child: Form(
          key: _form,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.existing == null
                    ? (isCustomer ? l.addCustomerTitle : l.addSupplier)
                    : (isCustomer ? l.editCustomer : l.editSupplier),
                style: t.headlineSmall,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _name,
                autofocus: true,
                textCapitalization: TextCapitalization.words,
                decoration: InputDecoration(
                  labelText: isCustomer ? l.customerName : l.supplierLabel,
                ),
                validator: (v) => v == null || v.trim().isEmpty
                    ? l.requiredField
                    : null,
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _phone,
                keyboardType: TextInputType.phone,
                decoration: InputDecoration(labelText: l.phone),
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _address,
                textCapitalization: TextCapitalization.sentences,
                minLines: 2,
                maxLines: 3,
                decoration: InputDecoration(labelText: l.address),
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _notes,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(labelText: l.notes),
              ),
              const SizedBox(height: 18),
              CsCta(
                label: l.save,
                icon: Icons.check_rounded,
                busy: _busy,
                onPressed: _busy ? null : _save,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
