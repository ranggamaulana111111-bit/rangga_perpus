import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:flutter_application_3/database/database_helper.dart';
import 'package:flutter_application_3/models/borrower.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;

  group('Database concurrency & retry', () {
    late DatabaseHelper helper;

    setUp(() async {
      helper = DatabaseHelper.instance;
      await helper.resetDatabase();
    });

    test('concurrent writes + reads (simulating CSV export + loan mutations)',
        () async {
      // create a test borrower
      await helper.insertBorrower(Borrower(
        name: 'Budi Santoso',
        phone: '081234567890',
        email: 'budi@test.com',
        address: 'Jl. Merdeka No. 1',
        createdAt: DateTime.now().toIso8601String(),
      ));

      final books = await helper.getBooks();
      expect(books.length, 15);

      final borrowers = await helper.getBorrowers();
      final borrower = borrowers.first;

      // Phase 1: request 5 loans concurrently (simulate rapid borrower requests)
      await Future.wait([
        for (int i = 0; i < 5; i++)
          helper.requestLoan(books[i].id!, borrower.id!),
      ]);

      // confirm all 5 are pending
      var pending = await helper.getPendingLoans();
      expect(pending.length, 5);

      // Phase 2: approve/reject + read concurrently (simulates admin on HomeScreen
      // approving loans while simultaneously CSV export reads from ReportScreen)
      final loanIds = pending.map((l) => l['id'] as int).toList();

      final mixedOps = <Future>[
        helper.confirmLoan(loanIds[0]),
        helper.confirmLoan(loanIds[1]),
        helper.rejectLoan(loanIds[2]),
        helper.confirmLoan(loanIds[3]),
        helper.rejectLoan(loanIds[4]),
        // CSV export-style read running at the same time
        helper.getLoansWithDetails(),
        // dashboard stats reads
        helper.getActiveLoanCount(),
        helper.getPendingLoanCount(),
        helper.getTotalLoanCount(),
      ];

      await Future.wait(mixedOps);

      // Phase 3: verify final state — no corruption, all 5 loans accounted for
      final allLoans = await helper.getLoansWithDetails();
      expect(allLoans.length, 5);

      // 3 confirmed (Dipinjam), 2 rejected (Ditolak)
      final active = await helper.getActiveLoanCount();
      expect(active, 3);

      final stillPending = await helper.getPendingLoanCount();
      expect(stillPending, 0);

      // verify individual statuses
      final refreshed = await helper.getLoansWithDetails();
      final statuses =
          refreshed.map((l) => l['status'] as String).toSet();
      expect(statuses, containsAll(['Dipinjam', 'Ditolak']));
      expect(statuses, isNot(contains('Menunggu Konfirmasi')));
    });
  });
}
