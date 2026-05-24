import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'daos/categories_dao.dart';
import 'daos/invoices_dao.dart';
import 'daos/products_dao.dart';
import 'tables/categories_table.dart';
import 'tables/invoice_items_table.dart';
import 'tables/invoices_table.dart';
import 'tables/products_table.dart';

part 'app_database.g.dart';

/// The single Drift database for the entire application.
///
/// Assemble all [Table]s and [DatabaseAccessor]s here.
/// Schema migrations are defined in [migration].
///
/// **Testing:** use [AppDatabase.forTesting] with a [NativeDatabase.memory()]
/// executor to get an isolated, in-memory database per test.
@DriftDatabase(
  tables: [Categories, Products, Invoices, InvoiceItems],
  daos: [CategoriesDao, ProductsDao, InvoicesDao],
)
class AppDatabase extends _$AppDatabase {
  /// Production constructor – opens (or creates) the on-disk SQLite file.
  AppDatabase() : super(_openConnection());

  /// Testing constructor – accepts any [QueryExecutor] (e.g. in-memory SQLite).
  AppDatabase.forTesting(super.executor);

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (Migrator m) async {
      await m.createAll();
    },
    onUpgrade: (Migrator m, int from, int to) async {
      // Future schema migrations go here, guarded by version ranges:
      // if (from < 2) { await m.addColumn(products, products.someNewColumn); }
    },
    beforeOpen: (details) async {
      // Enable FK enforcement for every connection (SQLite default is OFF).
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );
}

/// Opens the SQLite file in a background isolate for production use.
///
/// The database file is stored in the platform's application-support directory
/// to keep user data separate from documents.
LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dir = await getApplicationSupportDirectory();
    final file = File(p.join(dir.path, 'inventory_app.sqlite'));
    return NativeDatabase.createInBackground(
      file,
      logStatements: kDebugMode,
      setup: (rawDb) => rawDb.execute('PRAGMA foreign_keys = ON'),
    );
  });
}
