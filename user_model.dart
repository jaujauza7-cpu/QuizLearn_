class UserModel {
  final String nama;
  final String id; // email atau username
  final String password;
  final String peran; // 'siswa' atau 'admin'

  UserModel({
    required this.nama,
    required this.id,
    required this.password,
    this.peran = 'siswa',
  });

  bool get isAdmin => peran == 'admin';

  Map<String, dynamic> toJson() =>
      {'nama': nama, 'id': id, 'password': password, 'peran': peran};

  factory UserModel.fromJson(Map<String, dynamic> json) => UserModel(
        nama: json['nama'] as String,
        id: json['id'] as String,
        password: json['password'] as String,
        peran: (json['peran'] as String?) ?? 'siswa',
      );
}
