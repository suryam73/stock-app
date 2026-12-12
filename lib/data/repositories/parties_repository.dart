import 'package:drift/drift.dart';

import '../../core/format.dart';
import '../db/database.dart';
import '../models.dart';

class PartiesRepository {
  PartiesRepository(this.db);
  final AppDatabase db;

  Stream<List<PartyBalance>> watchParties(String kind) {
    final q = db.customSelect(
      '''
SELECT p.*,
  CASE WHEN p.kind = 'customer' THEN
    COALESCE((SELECT SUM(b.total_paise) FROM bills b
      WHERE b.party_id = p.id AND b.kind = 'sale' AND b.deleted_at IS NULL), 0)
    - COALESCE((SELECT SUM(pay.amount_paise) FROM payments pay
      WHERE pay.party_id = p.id AND pay.direction = 'in' AND pay.deleted_at IS NULL), 0)
    - COALESCE((SELECT SUM(b.total_paise) FROM bills b
      WHERE b.party_id = p.id AND b.kind = 'return' AND b.deleted_at IS NULL), 0)
    + COALESCE((SELECT SUM(pay.amount_paise) FROM payments pay
      WHERE pay.party_id = p.id AND pay.direction = 'out' AND pay.ref_type = 'bill' AND pay.deleted_at IS NULL), 0)
  ELSE
    COALESCE((SELECT SUM(pu.total_paise) FROM purchases pu
      WHERE pu.supplier_id = p.id AND pu.deleted_at IS NULL), 0)
    - COALESCE((SELECT SUM(pay.amount_paise) FROM payments pay
      WHERE pay.party_id = p.id AND pay.direction = 'out' AND pay.deleted_at IS NULL), 0)
  END AS balance_paise,
  (SELECT COUNT(*) FROM bills b WHERE b.party_id = p.id AND b.deleted_at IS NULL)
    + (SELECT COUNT(*) FROM purchases pu WHERE pu.supplier_id = p.id AND pu.deleted_at IS NULL) AS bill_count
FROM parties p
WHERE p.deleted_at IS NULL AND p.kind = ?1
ORDER BY p.name COLLATE NOCASE
''',
      variables: [Variable.withString(kind)],
      readsFrom: {db.parties, db.bills, db.payments, db.purchases},
    );
    return q.watch().map((rows) => [for (final r in rows) _partyFrom(r)]);
  }

  Stream<PartyBalance?> watchParty(String id) {
    final q = db.customSelect(
      '''
SELECT p.*,
  CASE WHEN p.kind = 'customer' THEN
    COALESCE((SELECT SUM(b.total_paise) FROM bills b
      WHERE b.party_id = p.id AND b.kind = 'sale' AND b.deleted_at IS NULL), 0)
    - COALESCE((SELECT SUM(pay.amount_paise) FROM payments pay
      WHERE pay.party_id = p.id AND pay.direction = 'in' AND pay.deleted_at IS NULL), 0)
    - COALESCE((SELECT SUM(b.total_paise) FROM bills b
      WHERE b.party_id = p.id AND b.kind = 'return' AND b.deleted_at IS NULL), 0)
    + COALESCE((SELECT SUM(pay.amount_paise) FROM payments pay
      WHERE pay.party_id = p.id AND pay.direction = 'out' AND pay.ref_type = 'bill' AND pay.deleted_at IS NULL), 0)
  ELSE
    COALESCE((SELECT SUM(pu.total_paise) FROM purchases pu
      WHERE pu.supplier_id = p.id AND pu.deleted_at IS NULL), 0)
    - COALESCE((SELECT SUM(pay.amount_paise) FROM payments pay
      WHERE pay.party_id = p.id AND pay.direction = 'out' AND pay.deleted_at IS NULL), 0)
  END AS balance_paise,
  (SELECT COUNT(*) FROM bills b WHERE b.party_id = p.id AND b.deleted_at IS NULL)
    + (SELECT COUNT(*) FROM purchases pu WHERE pu.supplier_id = p.id AND pu.deleted_at IS NULL) AS bill_count
FROM parties p
WHERE p.deleted_at IS NULL AND p.id = ?1
''',
      variables: [Variable.withString(id)],
      readsFrom: {db.parties, db.bills, db.payments, db.purchases},
    );
    return q.watchSingleOrNull().map(
      (r) => r == null ? null : _partyFrom(r),
    );
  }

  Future<PartyRow> saveParty(PartyDraft d) async {
    final now = nowMs();
    return db.transaction(() async {
      final id = d.id ?? newId();
      if (d.id == null) {
        await db
            .into(db.parties)
            .insert(
              PartiesCompanion.insert(
                id: id,
                kind: d.kind,
                name: d.name.trim(),
                phone: Value(d.phone.trim()),
                address: Value(d.address.trim()),
                notes: Value(d.notes.trim()),
                createdAt: now,
                updatedAt: now,
              ),
            );
      } else {
        await (db.update(
          db.parties,
        )..where((t) => t.id.equals(d.id!))).write(
          PartiesCompanion(
            name: Value(d.name.trim()),
            phone: Value(d.phone.trim()),
            address: Value(d.address.trim()),
            notes: Value(d.notes.trim()),
            updatedAt: Value(now),
            syncStatus: const Value('pending'),
          ),
        );
      }
      return (db.select(db.parties)..where((t) => t.id.equals(id))).getSingle();
    });
  }

  PartyBalance _partyFrom(dynamic row) => PartyBalance(
    party: db.parties.map(row.data),
    balancePaise: row.read<int>('balance_paise') ?? 0,
    billCount: row.read<int>('bill_count') ?? 0,
  );
}
