import 'package:flutter/material.dart';
import 'soal_model.dart';

/// Daftar ikon yang bisa dipilih admin untuk sebuah kategori.
/// (Disimpan sebagai teks kunci supaya bisa ditulis ke penyimpanan.)
const Map<String, IconData> daftarIkon = {
  'location_on': Icons.location_on,
  'menu_book': Icons.menu_book,
  'description': Icons.description,
  'school': Icons.school,
  'computer': Icons.computer,
  'science': Icons.science,
  'sports_soccer': Icons.sports_soccer,
  'lightbulb': Icons.lightbulb,
  'star': Icons.star,
  'public': Icons.public,
};

class KategoriModel {
  final String id;
  final String nama;
  final String ikonKey;
  final List<SoalModel> soal;

  const KategoriModel({
    required this.id,
    required this.nama,
    this.ikonKey = 'description',
    required this.soal,
  });

  IconData get ikon => daftarIkon[ikonKey] ?? Icons.help_outline;

  KategoriModel salin({String? nama, String? ikonKey, List<SoalModel>? soal}) {
    return KategoriModel(
      id: id,
      nama: nama ?? this.nama,
      ikonKey: ikonKey ?? this.ikonKey,
      soal: soal ?? this.soal,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'nama': nama,
        'ikonKey': ikonKey,
        'soal': soal.map((s) => s.toJson()).toList(),
      };

  factory KategoriModel.fromJson(Map<String, dynamic> json) => KategoriModel(
        id: json['id'] as String,
        nama: json['nama'] as String,
        ikonKey: (json['ikonKey'] as String?) ?? 'description',
        soal: (json['soal'] as List)
            .map((e) => SoalModel.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList(),
      );
}
