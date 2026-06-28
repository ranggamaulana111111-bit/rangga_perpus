class Loan {
  final int? id;
  final int bookId;
  final int borrowerId;
  final String borrowDate;
  final String dueDate;
  final String? returnDate;
  final String status;
  final String? notes;

  Loan({
    this.id,
    required this.bookId,
    required this.borrowerId,
    required this.borrowDate,
    required this.dueDate,
    this.returnDate,
    this.status = 'Dipinjam',
    this.notes,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'bookId': bookId,
        'borrowerId': borrowerId,
        'borrowDate': borrowDate,
        'dueDate': dueDate,
        'returnDate': returnDate,
        'status': status,
        'notes': notes,
      };

  factory Loan.fromMap(Map<String, dynamic> map) => Loan(
        id: map['id'] as int?,
        bookId: map['bookId'] as int,
        borrowerId: map['borrowerId'] as int,
        borrowDate: map['borrowDate'] as String,
        dueDate: map['dueDate'] as String,
        returnDate: map['returnDate'] as String?,
        status: map['status'] as String? ?? 'Dipinjam',
        notes: map['notes'] as String?,
      );

  Loan copyWith({
    int? id,
    int? bookId,
    int? borrowerId,
    String? borrowDate,
    String? dueDate,
    String? returnDate,
    String? status,
    String? notes,
  }) =>
      Loan(
        id: id ?? this.id,
        bookId: bookId ?? this.bookId,
        borrowerId: borrowerId ?? this.borrowerId,
        borrowDate: borrowDate ?? this.borrowDate,
        dueDate: dueDate ?? this.dueDate,
        returnDate: returnDate ?? this.returnDate,
        status: status ?? this.status,
        notes: notes ?? this.notes,
      );
}
