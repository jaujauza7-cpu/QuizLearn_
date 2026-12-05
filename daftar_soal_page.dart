import 'package:flutter/material.dart';

import '../components/header_bar.dart';
import '../components/tombol_utama.dart';
import '../models/kategori_model.dart';
import '../services/soal_service.dart';
import '../theme.dart';
import 'form_soal_page.dart';

/// Daftar soal pada satu kategori: tambah, edit, dan hapus soal (khusus admin).
class DaftarSoalPage extends StatefulWidget {
  final String kategoriId;

  const DaftarSoalPage({super.key, required this.kategoriId});

  @override
  State<DaftarSoalPage> createState() => _DaftarSoalPageState();
}

class _DaftarSoalPageState extends State<DaftarSoalPage> {
  KategoriModel? _kategori;

  @override
  void initState() {
    super.initState();
    _muat();
  }

  Future<void> _muat() async {
    final k = await SoalService.kategoriById(widget.kategoriId);
    if (!mounted) return;
    setState(() => _kategori = k);
  }

  Future<void> _bukaForm({int? indeks}) async {
    final k = _kategori;
    if (k == null) return;
    final berhasil = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => FormSoalPage(
          kategoriId: k.id,
          indeks: indeks,
          soal: indeks == null ? null : k.soal[indeks],
        ),
      ),
    );
    if (berhasil == true) {
      await _muat();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(indeks == null ? 'Soal ditambahkan' : 'Soal diperbarui'),
        ),
      );
    }
  }

  Future<void> _hapus(int indeks) async {
    final yakin = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus soal?'),
        content: const Text('Soal ini akan dihapus permanen dari kuis.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (!mounted || yakin != true) return;
    await SoalService.hapusSoal(widget.kategoriId, indeks);
    await _muat();
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Soal dihapus')));
  }

  @override
  Widget build(BuildContext context) {
    final k = _kategori;
    return Scaffold(
      body: Column(
        children: [
          HeaderBar(judul: k?.nama ?? 'Daftar Soal', kembali: true),
          Expanded(
            child: k == null
                ? const Center(child: CircularProgressIndicator())
                : ListView(
                    padding: const EdgeInsets.all(18),
                    children: [
                      TombolUtama(
                        label: 'Tambah Soal',
                        ikonDepan: Icons.add,
                        onTap: () => _bukaForm(),
                      ),
                      const SizedBox(height: 14),
                      if (k.soal.isEmpty)
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 28),
                          child: Center(
                            child: Text(
                              'Belum ada soal di kategori ini.\nKetuk "Tambah Soal" untuk membuat.',
                              textAlign: TextAlign.center,
                              style: TextStyle(color: Colors.black54),
                            ),
                          ),
                        ),
                      for (int i = 0; i < k.soal.length; i++) _kartuSoal(k, i),
                    ],
                  ),
          ),
        ],
      ),
    );
  }

  Widget _kartuSoal(KategoriModel k, int i) {
    final s = k.soal[i];
    final huruf = String.fromCharCode(65 + s.jawabanBenar);
    final benar = s.jawabanBenar < s.opsi.length ? s.opsi[s.jawabanBenar] : '-';
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.fromLTRB(14, 12, 6, 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Warna.garis),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 14,
            backgroundColor: Warna.navy,
            child: Text(
              '${i + 1}',
              style: const TextStyle(color: Colors.white, fontSize: 13),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  s.pertanyaan,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    color: Warna.teks,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Jawaban benar: $huruf. $benar',
                  style: const TextStyle(color: Warna.benar, fontSize: 13),
                ),
              ],
            ),
          ),
          Column(
            children: [
              IconButton(
                tooltip: 'Edit',
                onPressed: () => _bukaForm(indeks: i),
                icon: const Icon(Icons.edit, color: Warna.biru),
              ),
              IconButton(
                tooltip: 'Hapus',
                onPressed: () => _hapus(i),
                icon: const Icon(Icons.delete, color: Warna.salah),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
