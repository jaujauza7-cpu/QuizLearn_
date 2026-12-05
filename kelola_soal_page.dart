import 'package:flutter/material.dart';

import '../components/header_bar.dart';
import '../components/tombol_utama.dart';
import '../models/kategori_model.dart';
import '../services/soal_service.dart';
import '../theme.dart';
import 'daftar_soal_page.dart';

/// Menu admin: kelola kategori dan soal quiz (tambah, edit, hapus).
class KelolaSoalPage extends StatefulWidget {
  const KelolaSoalPage({super.key});

  @override
  State<KelolaSoalPage> createState() => _KelolaSoalPageState();
}

class _KelolaSoalPageState extends State<KelolaSoalPage> {
  List<KategoriModel>? _kategori;

  @override
  void initState() {
    super.initState();
    _muat();
  }

  Future<void> _muat() async {
    final data = await SoalService.semuaKategori();
    if (!mounted) return;
    setState(() => _kategori = data);
  }

  void _pesan(String teks) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(teks)));
  }

  /// Dialog tambah / edit kategori. [lama] null = tambah baru.
  Future<void> _formKategori({KategoriModel? lama}) async {
    final nama = TextEditingController(text: lama?.nama ?? '');
    String ikon = lama?.ikonKey ?? 'description';

    final simpan = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setD) => AlertDialog(
          title: Text(lama == null ? 'Tambah Kategori' : 'Edit Kategori'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: nama,
                  autofocus: true,
                  decoration: const InputDecoration(hintText: 'Nama kategori'),
                ),
                const SizedBox(height: 14),
                const Text('Ikon:'),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final e in daftarIkon.entries)
                      InkWell(
                        onTap: () => setD(() => ikon = e.key),
                        borderRadius: BorderRadius.circular(10),
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: ikon == e.key ? Warna.navy : Warna.biruMuda,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(
                            e.value,
                            color: ikon == e.key ? Colors.white : Warna.navy,
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: const Text('Batal'),
            ),
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(true),
              child: const Text('Simpan'),
            ),
          ],
        ),
      ),
    );

    final teks = nama.text.trim();
    if (!mounted || simpan != true) return;
    if (teks.isEmpty) {
      _pesan('Nama kategori wajib diisi');
      return;
    }
    if (lama == null) {
      await SoalService.tambahKategori(teks, ikon);
      if (!mounted) return;
      _pesan('Kategori ditambahkan');
    } else {
      await SoalService.ubahKategori(lama.id, teks, ikon);
      if (!mounted) return;
      _pesan('Kategori diperbarui');
    }
    await _muat();
  }

  Future<void> _hapusKategori(KategoriModel k) async {
    final yakin = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus kategori?'),
        content: Text(
          'Kategori "${k.nama}" beserta ${k.soal.length} soal di dalamnya akan dihapus.',
        ),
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
    await SoalService.hapusKategori(k.id);
    if (!mounted) return;
    _pesan('Kategori dihapus');
    await _muat();
  }

  Future<void> _reset() async {
    final yakin = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Kembalikan soal bawaan?'),
        content: const Text(
          'Semua perubahan soal akan dihapus dan diganti dengan soal bawaan aplikasi.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Kembalikan'),
          ),
        ],
      ),
    );
    if (!mounted || yakin != true) return;
    await SoalService.resetKeBawaan();
    if (!mounted) return;
    _pesan('Soal dikembalikan ke bawaan');
    await _muat();
  }

  Future<void> _bukaSoal(KategoriModel k) async {
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => DaftarSoalPage(kategoriId: k.id)),
    );
    await _muat(); // jumlah soal bisa berubah
  }

  @override
  Widget build(BuildContext context) {
    final data = _kategori;
    return Column(
      children: [
        HeaderBar(
          judul: 'Kelola Soal (Admin)',
          aksi: [
            IconButton(
              tooltip: 'Kembalikan soal bawaan',
              onPressed: _reset,
              icon: const Icon(Icons.restore, color: Colors.white),
            ),
          ],
        ),
        Expanded(
          child: data == null
              ? const Center(child: CircularProgressIndicator())
              : ListView(
                  padding: const EdgeInsets.all(18),
                  children: [
                    const Text(
                      'Pilih kategori untuk mengelola soalnya, atau tambah kategori baru.',
                      style: TextStyle(color: Warna.teks),
                    ),
                    const SizedBox(height: 14),
                    TombolUtama(
                      label: 'Tambah Kategori',
                      ikonDepan: Icons.add,
                      onTap: () => _formKategori(),
                    ),
                    const SizedBox(height: 14),
                    for (final k in data) _kartu(k),
                  ],
                ),
        ),
      ],
    );
  }

  Widget _kartu(KategoriModel k) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Warna.garis),
      ),
      child: ListTile(
        onTap: () => _bukaSoal(k),
        leading: CircleAvatar(
          backgroundColor: Warna.biruMuda,
          child: Icon(k.ikon, color: Warna.navy),
        ),
        title: Text(
          k.nama,
          style: const TextStyle(fontWeight: FontWeight.w700, color: Warna.teks),
        ),
        subtitle: Text('${k.soal.length} soal'),
        trailing: PopupMenuButton<String>(
          onSelected: (v) {
            if (v == 'edit') _formKategori(lama: k);
            if (v == 'hapus') _hapusKategori(k);
          },
          itemBuilder: (_) => const [
            PopupMenuItem(value: 'edit', child: Text('Edit kategori')),
            PopupMenuItem(value: 'hapus', child: Text('Hapus kategori')),
          ],
        ),
      ),
    );
  }
}
