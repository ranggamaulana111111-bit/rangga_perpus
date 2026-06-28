import 'dart:async';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/book.dart';
import '../models/user.dart';
import '../models/borrower.dart';
import '../models/loan.dart';
import '../data/books.dart' as static_books;

class DatabaseHelper {
  static Database? _database;
  static final DatabaseHelper instance = DatabaseHelper._();

  DatabaseHelper._();

  /// Retries a write operation up to `maxRetries` times on SQLITE_BUSY errors.
  Future<T> _retryWrite<T>(Future<T> Function() fn, {int maxRetries = 3}) async {
    for (int attempt = 0; attempt < maxRetries; attempt++) {
      try {
        return await fn();
      } on DatabaseException catch (e) {
        final msg = e.toString().toLowerCase();
        final isLocked = msg.contains('database is locked') ||
            msg.contains('sqlite_busy');
        if (!isLocked || attempt == maxRetries - 1) rethrow;
        await Future.delayed(Duration(milliseconds: 200 * (attempt + 1)));
      }
    }
    throw Exception('Write operation failed after $maxRetries retries');
  }

  /// Drops all tables and re-runs seed. Used for testing purposes only.
  Future<void> resetDatabase() async {
    final db = await database;
    await db.execute('DROP TABLE IF EXISTS loans');
    await db.execute('DROP TABLE IF EXISTS borrowers');
    await db.execute('DROP TABLE IF EXISTS books');
    await db.execute('DROP TABLE IF EXISTS users');
    await _onCreate(db, 9);
  }

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'perpustakaan.db');
    final db = await openDatabase(
      path,
      version: 9,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );

    final userCount = Sqflite.firstIntValue(
      await db.rawQuery('SELECT COUNT(*) FROM users'),
    );
    if (userCount == 0) {
      await _seedData(db);
    }

    return db;
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    await db.execute('DROP TABLE IF EXISTS books');
    await db.execute('DROP TABLE IF EXISTS users');
    await db.execute('DROP TABLE IF EXISTS loans');
    await db.execute('DROP TABLE IF EXISTS borrowers');
    await _onCreate(db, newVersion);
  }

  Future<void> _seedData(Database db) async {
    await db.insert('users', {
      'username': 'admin',
      'password': 'admin',
      'nim': '25343434734',
      'program_studi': 'Sistem Informasi',
    });
    final now = DateTime.now().toIso8601String();
    for (final book in static_books.books) {
      final map = book.toMap();
      map['createdAt'] ??= now;
      await db.insert('books', map);
    }
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE users (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        username TEXT NOT NULL,
        password TEXT NOT NULL,
        nim TEXT NOT NULL,
        program_studi TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE books (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        author TEXT NOT NULL,
        description TEXT NOT NULL,
        category TEXT NOT NULL,
        year INTEGER NOT NULL,
        pageCount INTEGER NOT NULL,
        rating REAL NOT NULL,
        coverColor1 INTEGER NOT NULL,
        coverColor2 INTEGER NOT NULL,
        coverImageUrl TEXT,
        content TEXT,
        filePath TEXT,
        status TEXT NOT NULL DEFAULT 'Belum Dibaca',
        isFavorite INTEGER NOT NULL DEFAULT 0,
        createdAt TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE borrowers (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        phone TEXT NOT NULL,
        email TEXT,
        address TEXT,
        createdAt TEXT NOT NULL,
        disetujui INTEGER NOT NULL DEFAULT 0
      )
    ''');

    await db.execute('''
      CREATE TABLE loans (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        bookId INTEGER NOT NULL,
        borrowerId INTEGER NOT NULL,
        borrowDate TEXT NOT NULL,
        dueDate TEXT NOT NULL,
        returnDate TEXT,
        status TEXT NOT NULL DEFAULT 'Dipinjam',
        notes TEXT,
        FOREIGN KEY (bookId) REFERENCES books(id) ON DELETE CASCADE,
        FOREIGN KEY (borrowerId) REFERENCES borrowers(id) ON DELETE CASCADE
      )
    ''');

    await _seedData(db);
  }

  Future<bool> login(String username, String password) async {
    final db = await database;
    final count = Sqflite.firstIntValue(
      await db.rawQuery('SELECT COUNT(*) FROM users'),
    );
    if (count == 0) {
      await _seedData(db);
    }
    final result = await db.query(
      'users',
      where: 'username = ? AND password = ?',
      whereArgs: [username, password],
    );
    return result.isNotEmpty;
  }

  Future<User?> getUser() async {
    final db = await database;
    final result = await db.query('users', limit: 1);
    if (result.isEmpty) return null;
    return User.fromMap(result.first);
  }

  Future<void> updateUser(User user) async {
    final db = await database;
    await _retryWrite(() => db.update(
      'users',
      user.toMap(),
      where: 'id = ?',
      whereArgs: [user.id],
    ));
  }

  Future<void> updatePassword(String newPassword) async {
    final db = await database;
    await _retryWrite(() => db.update(
      'users',
      {'password': newPassword},
      where: 'id = ?',
      whereArgs: [1],
    ));
  }

  Future<List<Book>> getBooks() async {
    final db = await database;
    final result = await db.query('books', orderBy: 'createdAt DESC');
    return result.map((m) => Book.fromMap(m)).toList();
  }

  Future<List<Book>> searchBooks(String query) async {
    final db = await database;
    final q = '%$query%';
    final result = await db.query(
      'books',
      where: 'title LIKE ? OR author LIKE ?',
      whereArgs: [q, q],
      orderBy: 'createdAt DESC',
    );
    return result.map((m) => Book.fromMap(m)).toList();
  }

  Future<List<Book>> getBooksByCategory(String category) async {
    final db = await database;
    final result = await db.query(
      'books',
      where: 'category = ?',
      whereArgs: [category],
      orderBy: 'createdAt DESC',
    );
    return result.map((m) => Book.fromMap(m)).toList();
  }

  Future<List<Book>> getFilteredBooks({
    String? category,
    String? searchQuery,
    String? status,
    bool? favoriteOnly,
    String sortBy = 'createdAt',
    String sortOrder = 'DESC',
  }) async {
    final db = await database;
    final conditions = <String>[];
    final args = <dynamic>[];

    if (category != null && category != 'Semua') {
      conditions.add('category = ?');
      args.add(category);
    }
    if (searchQuery != null && searchQuery.isNotEmpty) {
      final q = '%$searchQuery%';
      conditions.add('(title LIKE ? OR author LIKE ?)');
      args.addAll([q, q]);
    }
    if (status != null && status != 'Semua') {
      conditions.add('status = ?');
      args.add(status);
    }
    if (favoriteOnly == true) {
      conditions.add('isFavorite = 1');
    }

    final allowedSort = {'title', 'rating', 'year', 'pageCount', 'createdAt'};
    final safeSort = allowedSort.contains(sortBy) ? sortBy : 'createdAt';
    final safeOrder = sortOrder == 'ASC' ? 'ASC' : 'DESC';

    final where = conditions.isEmpty ? null : conditions.join(' AND ');
    final result = await db.query(
      'books',
      where: where,
      whereArgs: args.isNotEmpty ? args : null,
      orderBy: '$safeSort $safeOrder',
    );
    return result.map((m) => Book.fromMap(m)).toList();
  }

  Future<Map<String, int>> getBooksByCategoryCount() async {
    final db = await database;
    final result = await db.rawQuery(
      'SELECT category, COUNT(*) as count FROM books GROUP BY category ORDER BY count DESC',
    );
    final map = <String, int>{};
    for (final row in result) {
      map[row['category'] as String] = row['count'] as int;
    }
    return map;
  }

  Future<Map<String, int>> getBooksByStatusCount() async {
    final db = await database;
    final result = await db.rawQuery(
      'SELECT status, COUNT(*) as count FROM books GROUP BY status',
    );
    final map = <String, int>{};
    for (final row in result) {
      map[row['status'] as String] = row['count'] as int;
    }
    return map;
  }

  Future<Map<int, int>> getLoansByMonth(int year) async {
    final db = await database;
    final result = await db.rawQuery(
      "SELECT CAST(strftime('%m', borrowDate) AS INTEGER) as month, "
      "COUNT(*) as count FROM loans "
      "WHERE CAST(strftime('%Y', borrowDate) AS INTEGER) = ? "
      "GROUP BY month ORDER BY month",
      [year],
    );
    final map = <int, int>{};
    for (final row in result) {
      map[row['month'] as int] = row['count'] as int;
    }
    return map;
  }

  Future<void> insertBook(Book book) async {
    final db = await database;
    await _retryWrite(() => db.insert('books', {
      ...book.toMap(),
      'createdAt': DateTime.now().toIso8601String(),
    }));
  }

  Future<void> updateBook(Book book) async {
    final db = await database;
    await _retryWrite(() => db.update(
      'books',
      book.toMap(),
      where: 'id = ?',
      whereArgs: [book.id],
    ));
  }

  Future<void> deleteBook(int id) async {
    final db = await database;
    await _retryWrite(() => db.delete('books', where: 'id = ?', whereArgs: [id]));
  }
  Future<int> getBookCount() async {
    final db = await database;
    final result =
        await db.rawQuery('SELECT COUNT(*) as count FROM books');
    return Sqflite.firstIntValue(result) ?? 0;
  }

  Future<void> toggleFavorite(int bookId) async {
    final db = await database;
    await _retryWrite(() async {
      final result = await db.rawQuery(
        'SELECT isFavorite FROM books WHERE id = ?',
        [bookId],
      );
      if (result.isEmpty) return;
      final current = (result.first['isFavorite'] as int?) ?? 0;
      final newVal = current == 0 ? 1 : 0;
      await db.update(
        'books',
        {'isFavorite': newVal},
        where: 'id = ?',
        whereArgs: [bookId],
      );
    });
  }

  Future<bool> isFavorite(int bookId) async {
    final db = await database;
    final result = await db.rawQuery(
      'SELECT isFavorite FROM books WHERE id = ?',
      [bookId],
    );
    if (result.isEmpty) return false;
    return (result.first['isFavorite'] as int?) == 1;
  }

  Future<List<Book>> getFavoriteBooks() async {
    final db = await database;
    final result = await db.query(
      'books',
      where: 'isFavorite = ?',
      whereArgs: [1],
      orderBy: 'createdAt DESC',
    );
    return result.map((m) => Book.fromMap(m)).toList();
  }

  Future<int> getFavoriteCount() async {
    final db = await database;
    final result = await db.rawQuery(
      'SELECT COUNT(*) as count FROM books WHERE isFavorite = 1',
    );
    return Sqflite.firstIntValue(result) ?? 0;
  }

  Future<Book?> getBookById(int id) async {
    final db = await database;
    final result = await db.query('books', where: 'id = ?', whereArgs: [id]);
    if (result.isEmpty) return null;
    return Book.fromMap(result.first);
  }

  Future<List<String>> getCategories() async {
    final db = await database;
    final result = await db.rawQuery(
      'SELECT DISTINCT category FROM books ORDER BY category',
    );
    return result.map((r) => r['category'] as String).toList();
  }

  Future<int> getCategoryCount() async {
    final db = await database;
    final result =
        await db.rawQuery('SELECT COUNT(DISTINCT category) as count FROM books');
    return Sqflite.firstIntValue(result) ?? 0;
  }

  // ── Borrower CRUD ──

  Future<void> insertBorrower(Borrower borrower) async {
    final db = await database;
    await _retryWrite(() => db.insert('borrowers', {
      ...borrower.toMap(),
      'createdAt': DateTime.now().toIso8601String(),
    }));
  }

  Future<void> updateBorrower(Borrower borrower) async {
    final db = await database;
    await _retryWrite(() => db.update(
      'borrowers',
      borrower.toMap(),
      where: 'id = ?',
      whereArgs: [borrower.id],
    ));
  }

  Future<void> deleteBorrower(int id) async {
    final db = await database;
    await _retryWrite(() async {
      await db.delete('borrowers', where: 'id = ?', whereArgs: [id]);
      await db.delete('loans', where: 'borrowerId = ?', whereArgs: [id]);
    });
  }

  Future<List<Borrower>> getBorrowers() async {
    final db = await database;
    final result = await db.query('borrowers', orderBy: 'createdAt DESC');
    return result.map((m) => Borrower.fromMap(m)).toList();
  }

  Future<List<Borrower>> searchBorrowers(String query) async {
    final db = await database;
    final q = '%$query%';
    final result = await db.query(
      'borrowers',
      where: 'name LIKE ? OR phone LIKE ?',
      whereArgs: [q, q],
      orderBy: 'createdAt DESC',
    );
    return result.map((m) => Borrower.fromMap(m)).toList();
  }

  Future<int> getBorrowerCount() async {
    final db = await database;
    final result =
        await db.rawQuery('SELECT COUNT(*) as count FROM borrowers');
    return Sqflite.firstIntValue(result) ?? 0;
  }

  Future<Borrower?> getBorrowerByPhone(String phone) async {
    final db = await database;
    final result = await db.query(
      'borrowers',
      where: 'phone = ?',
      whereArgs: [phone],
      limit: 1,
    );
    if (result.isEmpty) return null;
    return Borrower.fromMap(result.first);
  }

  Future<void> approveBorrower(int id) async {
    final db = await database;
    await _retryWrite(() => db.update('borrowers', {'disetujui': 1},
        where: 'id = ?', whereArgs: [id]));
  }

  Future<void> rejectBorrower(int id) async {
    final db = await database;
    await _retryWrite(() => db.update('borrowers', {'disetujui': 0},
        where: 'id = ?', whereArgs: [id]));
  }

  // ── Loan CRUD ──

  Future<void> insertLoan(Loan loan) async {
    final db = await database;
    await _retryWrite(() => db.insert('loans', loan.toMap()));
  }

  Future<void> updateLoan(Loan loan) async {
    final db = await database;
    await _retryWrite(() => db.update(
      'loans',
      loan.toMap(),
      where: 'id = ?',
      whereArgs: [loan.id],
    ));
  }

  Future<List<Loan>> getLoansByBook(int bookId) async {
    final db = await database;
    final result = await db.query(
      'loans',
      where: 'bookId = ?',
      whereArgs: [bookId],
      orderBy: 'borrowDate DESC',
    );
    return result.map((m) => Loan.fromMap(m)).toList();
  }

  Future<List<Loan>> getLoansByBorrower(int borrowerId) async {
    final db = await database;
    final result = await db.query(
      'loans',
      where: 'borrowerId = ?',
      whereArgs: [borrowerId],
      orderBy: 'borrowDate DESC',
    );
    return result.map((m) => Loan.fromMap(m)).toList();
  }

  Future<List<Map<String, dynamic>>> getLoansWithDetails() async {
    final db = await database;
    return await db.rawQuery('''
      SELECT l.*, b.title as bookTitle, b.author as bookAuthor,
             br.name as borrowerName, br.phone as borrowerPhone
      FROM loans l
      LEFT JOIN books b ON l.bookId = b.id
      LEFT JOIN borrowers br ON l.borrowerId = br.id
      ORDER BY l.borrowDate DESC
    ''');
  }

  Future<List<Map<String, dynamic>>> getLoansWithDetailsByBorrower(
      int borrowerId) async {
    final db = await database;
    return await db.rawQuery('''
      SELECT l.*, b.title as bookTitle, b.author as bookAuthor,
             b.coverImageUrl as bookCover, b.category as bookCategory,
             b.pageCount as bookPages
      FROM loans l
      LEFT JOIN books b ON l.bookId = b.id
      WHERE l.borrowerId = ?
      ORDER BY l.borrowDate DESC
    ''', [borrowerId]);
  }

  Future<List<Map<String, dynamic>>> getLoansWithDetailsByBook(
      int bookId) async {
    final db = await database;
    return await db.rawQuery('''
      SELECT l.*, b.title as bookTitle, b.author as bookAuthor,
             b.coverImageUrl as bookCover, b.category as bookCategory,
             b.pageCount as bookPages,
             br.name as borrowerName, br.phone as borrowerPhone
      FROM loans l
      LEFT JOIN books b ON l.bookId = b.id
      LEFT JOIN borrowers br ON l.borrowerId = br.id
      WHERE l.bookId = ?
      ORDER BY l.borrowDate DESC
    ''', [bookId]);
  }

  Future<Loan?> getActiveLoanByBook(int bookId) async {
    final db = await database;
    final result = await db.query(
      'loans',
      where: 'bookId = ? AND status = ?',
      whereArgs: [bookId, 'Dipinjam'],
      limit: 1,
    );
    if (result.isEmpty) return null;
    return Loan.fromMap(result.first);
  }

  Future<int> getActiveLoanCount() async {
    final db = await database;
    final result = await db.rawQuery(
      "SELECT COUNT(*) as count FROM loans WHERE status = 'Dipinjam'",
    );
    return Sqflite.firstIntValue(result) ?? 0;
  }

  Future<int> getTotalLoanCount() async {
    final db = await database;
    final result =
        await db.rawQuery('SELECT COUNT(*) as count FROM loans');
    return Sqflite.firstIntValue(result) ?? 0;
  }

  // ── Trending & Recommendations ──

  Future<List<Book>> getTrendingBooks({int limit = 6}) async {
    final db = await database;
    final result = await db.rawQuery('''
      SELECT b.*, COUNT(l.id) as borrowCount
      FROM books b
      LEFT JOIN loans l ON b.id = l.bookId
      GROUP BY b.id
      ORDER BY borrowCount DESC, b.rating DESC
      LIMIT ?
    ''', [limit]);
    return result.map((m) => Book.fromMap(m)).toList();
  }

  Future<List<Book>> getRecommendationsByCategory(
    String category, {
    int excludeId = 0,
    int limit = 4,
  }) async {
    final db = await database;
    final result = await db.query(
      'books',
      where: 'category = ? AND id != ?',
      whereArgs: [category, excludeId],
      orderBy: 'rating DESC',
      limit: limit,
    );
    return result.map((m) => Book.fromMap(m)).toList();
  }

  Future<Map<String, int>> getBorrowerStats(int borrowerId) async {
    final db = await database;
    final total = Sqflite.firstIntValue(await db.rawQuery(
      'SELECT COUNT(*) FROM loans WHERE borrowerId = ?',
      [borrowerId],
    )) ?? 0;
    final active = Sqflite.firstIntValue(await db.rawQuery(
      "SELECT COUNT(*) FROM loans WHERE borrowerId = ? AND status = 'Dipinjam'",
      [borrowerId],
    )) ?? 0;
    final returned = Sqflite.firstIntValue(await db.rawQuery(
      "SELECT COUNT(*) FROM loans WHERE borrowerId = ? AND status = 'Dikembalikan'",
      [borrowerId],
    )) ?? 0;
    return {'total': total, 'active': active, 'returned': returned};
  }

  Future<int> getAvailableBookCount() async {
    final db = await database;
    final result = Sqflite.firstIntValue(await db.rawQuery('''
      SELECT COUNT(*) FROM books WHERE id NOT IN (
        SELECT bookId FROM loans WHERE status = 'Dipinjam'
      )
    ''')) ?? 0;
    return result;
  }

  Future<void> returnLoan(int loanId) async {
    final db = await database;
    final now = DateTime.now().toIso8601String();
    await _retryWrite(() => db.update(
      'loans',
      {'returnDate': now, 'status': 'Dikembalikan'},
      where: 'id = ?',
      whereArgs: [loanId],
    ));
  }

  // ── Pending Loan (Borrower Request → Admin Confirm) ──

  Future<void> requestLoan(int bookId, int borrowerId) async {
    final db = await database;
    final now = DateTime.now().toIso8601String();
    await _retryWrite(() => db.insert('loans', {
      'bookId': bookId,
      'borrowerId': borrowerId,
      'borrowDate': now,
      'dueDate': DateTime.now().add(const Duration(days: 14)).toIso8601String(),
      'status': 'Menunggu Konfirmasi',
    }));
  }

  Future<void> confirmLoan(int loanId) async {
    final db = await database;
    final now = DateTime.now().toIso8601String();
    final dueDate = DateTime.now().add(const Duration(days: 14)).toIso8601String();
    await _retryWrite(() => db.update(
      'loans',
      {'status': 'Dipinjam', 'borrowDate': now, 'dueDate': dueDate},
      where: 'id = ?',
      whereArgs: [loanId],
    ));
  }

  Future<void> rejectLoan(int loanId) async {
    final db = await database;
    await _retryWrite(() => db.update(
      'loans',
      {'status': 'Ditolak', 'returnDate': DateTime.now().toIso8601String()},
      where: 'id = ?',
      whereArgs: [loanId],
    ));
  }

  Future<List<Map<String, dynamic>>> getPendingLoans() async {
    final db = await database;
    return await db.rawQuery('''
      SELECT l.*, b.title as bookTitle, b.author as bookAuthor,
             b.coverImageUrl as bookCover, b.category as bookCategory,
             b.pageCount as bookPages,
             br.name as borrowerName, br.phone as borrowerPhone
      FROM loans l
      LEFT JOIN books b ON l.bookId = b.id
      LEFT JOIN borrowers br ON l.borrowerId = br.id
      WHERE l.status = 'Menunggu Konfirmasi'
      ORDER BY l.borrowDate DESC
    ''');
  }

  Future<int> getPendingLoanCount() async {
    final db = await database;
    final result = await db.rawQuery(
      "SELECT COUNT(*) as count FROM loans WHERE status = 'Menunggu Konfirmasi'",
    );
    return Sqflite.firstIntValue(result) ?? 0;
  }
}
