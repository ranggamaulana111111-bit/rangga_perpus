class User {
  final int? id;
  final String username;
  final String password;
  final String nim;
  final String programStudi;

  const User({
    this.id,
    required this.username,
    required this.password,
    required this.nim,
    this.programStudi = 'Sistem Informasi',
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'username': username,
        'password': password,
        'nim': nim,
        'program_studi': programStudi,
      };

  factory User.fromMap(Map<String, dynamic> map) => User(
        id: map['id'] as int?,
        username: map['username'] as String,
        password: map['password'] as String,
        nim: map['nim'] as String,
        programStudi: map['program_studi'] as String? ?? 'Sistem Informasi',
      );

  User copyWith({
    int? id,
    String? username,
    String? password,
    String? nim,
    String? programStudi,
  }) =>
      User(
        id: id ?? this.id,
        username: username ?? this.username,
        password: password ?? this.password,
        nim: nim ?? this.nim,
        programStudi: programStudi ?? this.programStudi,
      );
}
