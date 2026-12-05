import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../data/bank_soal.dart';
import '../models/kategori_model.dart';
import '../models/soal_model.dart';

/// Layanan data soal quiz (CRUD: Create, Read, Update, Delete).
/// Data disimpan di penyimpanan lokal (shared_preferences) dengan kunci `bank_soal`.
/// Saat pertama kali dipakai, data diisi dari bank soal bawaan (data/bank_soal.dart).
class SoalService {
  static const String _kBank = 'bank_soal';

  // ---------- READ ----------
  static Future<List<KategoriModel>> semuaKategori() async {
    final p = await SharedPreferences.getInstance();
    final s = p.getString(_kBank);
    if (s == null) {
      final awal = List<KategoriModel>.from(daftarKategori);
      await _simpan(awal);
      return awal;
    }
    try {
      final list = jsonDecode(s) as List;
      return list
          .map((e) =>
              KategoriModel.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();
    } catch (_) {
      return List<KategoriModel>.from(daftarKategori);
    }
  }

  static Future<KategoriModel?> kategoriById(String id) async {
    final semua = await semuaKategori();
    for (final k in semua) {
      if (k.id == id) return k;
    }
    return null;
  }

  static Future<void> _simpan(List<KategoriModel> data) async {
    final p = await SharedPreferences.getInstance();
    await p.setString(_kBank, jsonEncode(data.map((k) => k.toJson()).toList()));
  }

  static Future<void> _ubahKategori(
    String id,
    KategoriModel Function(KategoriModel) ubah,
  ) async {
    final semua = await semuaKategori();
    final hasil = semua.map((k) => k.id == id ? ubah(k) : k).toList();
    await _simpan(hasil);
  }

  // ---------- CREATE / UPDATE / DELETE soal ----------
  static Future<void> tambahSoal(String kategoriId, SoalModel soal) {
    return _ubahKategori(
      kategoriId,
      (k) => k.salin(soal: [...k.soal, soal]),
    );
  }

  static Future<void> ubahSoal(String kategoriId, int indeks, SoalModel soal) {
    return _ubahKategori(kategoriId, (k) {
      final daftar = List<SoalModel>.from(k.soal);
      if (indeks >= 0 && indeks < daftar.length) daftar[indeks] = soal;
      return k.salin(soal: daftar);
    });
  }

  static Future<void> hapusSoal(String kategoriId, int indeks) {
    return _ubahKategori(kategoriId, (k) {
      final daftar = List<SoalModel>.from(k.soal);
      if (indeks >= 0 && indeks < daftar.length) daftar.removeAt(indeks);
      return k.salin(soal: daftar);
    });
  }

  // ---------- CREATE / UPDATE / DELETE kategori ----------
  static Future<void> tambahKategori(String nama, String ikonKey) async {
    final semua = await semuaKategori();
    semua.add(KategoriModel(
      id: 'k${DateTime.now().millisecondsSinceEpoch}',
      nama: nama,
      ikonKey: ikonKey,
      soal: const [],
    ));
    await _simpan(semua);
  }

  static Future<void> ubahKategori(String id, String nama, String ikonKey) {
    return _ubahKategori(id, (k) => k.salin(nama: nama, ikonKey: ikonKey));
  }

  static Future<void> hapusKategori(String id) async {
    final semua = await semuaKategori();
    semua.removeWhere((k) => k.id == id);
    await _simpan(semua);
  }

  /// Mengembalikan semua soal ke data bawaan.
  static Future<void> resetKeBawaan() async {
    await _simpan(List<KategoriModel>.from(daftarKategori));
  }
}
