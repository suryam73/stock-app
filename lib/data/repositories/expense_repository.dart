import 'package:drift/drift.dart';

import '../../core/format.dart';
import '../db/database.dart';
import '../models.dart';

class ExpenseRepository {
  ExpenseRepository(this.db);
  final AppDatabase db;

  Stream<List<ExpenseRow>> watchExpenses({int limit = 60}) {
    return (db.select(db.expenses)
          ..where((t) => t.deletedAt.isNull())
          ..orderBy([(t) => OrderingTerm.desc(t.spentAt)])
          ..limit(limit))
        .watch();
  }

  Future<ExpenseRow> add(ExpenseDraft draft) async {
    if (draft.amountPaise <= 0) {
      throw ArgumentError('Enter the amount you spent.');
    }
    final now = nowMs();
    final id = newId();
    await db
        .into(db.expenses)
        .insert(
          ExpensesCompanion.insert(
            id: id,
            category: Value(
              draft.category.trim().isEmpty ? 'Other' : draft.category.trim(),
            ),
            amountPaise: draft.amountPaise,
            spentAt: draft.spentAt,
            notes: Value(draft.notes.trim()),
            createdAt: now,
            updatedAt: now,
          ),
        );
    return (db.select(db.expenses)..where((t) => t.id.equals(id))).getSingle();
  }

  Future<void> remove(String id) async {
    await (db.update(db.expenses)..where((t) => t.id.equals(id))).write(
      ExpensesCompanion(
        deletedAt: Value(nowMs()),
        updatedAt: Value(nowMs()),
        syncStatus: const Value('pending'),
      ),
    );
  }
}
