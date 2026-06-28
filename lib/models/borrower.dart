class Borrower {
  final int? id;
  final String name;
  final String phone;
  final String? email;
  final String? address;
  final String createdAt;
  final bool disetujui;

  Borrower({
    this.id,
    required this.name,
    required this.phone,
    this.email,
    this.address,
    this.createdAt = '',
    this.disetujui = false,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'phone': phone,
        'email': email,
        'address': address,
        'createdAt': createdAt,
        'disetujui': disetujui ? 1 : 0,
      };

  factory Borrower.fromMap(Map<String, dynamic> map) => Borrower(
        id: map['id'] as int?,
        name: map['name'] as String,
        phone: map['phone'] as String,
        email: map['email'] as String?,
        address: map['address'] as String?,
        createdAt: map['createdAt'] as String? ?? '',
        disetujui: (map['disetujui'] as int?) == 1,
      );

  Borrower copyWith({
    int? id,
    String? name,
    String? phone,
    String? email,
    String? address,
    String? createdAt,
    bool? disetujui,
  }) =>
      Borrower(
        id: id ?? this.id,
        name: name ?? this.name,
        phone: phone ?? this.phone,
        email: email ?? this.email,
        address: address ?? this.address,
        createdAt: createdAt ?? this.createdAt,
        disetujui: disetujui ?? this.disetujui,
      );
}
