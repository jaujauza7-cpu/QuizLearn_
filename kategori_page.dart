import 'package:flutter/material.dart';

import '../components/header_bar.dart';
import '../components/kartu_kategori.dart';
import '../models/kategori_model.dart';
import '../services/soal_service.dart';
import '../theme.dart';
import 'quiz_page.dart';

class KategoriPage extends StatefulWidget {
  const KategoriPage({super.key});

  @override
  State<KategoriPage> createState() => _KategoriPageState();
}

class _KategoriPageState extends State<KategoriPage> {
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

  void _mulai(KategoriModel k) {
    if (k.soal.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Kategori ini belum memiliki soal')),
      );
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => QuizPage(kategori: k)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final data = _kategori;
    return Scaffold(
      body: Column(
        children: [
          const HeaderBar(judul: 'Kuis Sekolah', kembali: true),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(18),
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: Image.asset(
                    'assets/images/school_scene.png',
                    height: 160,
                    width: double.infinity,
                    fit: BoxFit.cover,
                  ),
                ),
                const SizedBox(height: 18),
                const Center(
                  child: Text(
                    'Kuis Seputar Sekolah',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                      color: Warna.navy,
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                const Center(
                  child: Text(
                    'Pilih kategori kuis yang ingin kamu kerjakan:',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 15, color: Warna.teks),
                  ),
                ),
                const SizedBox(height: 18),
                if (data == null)
                  const Padding(
                    padding: EdgeInsets.all(24),
                    child: Center(child: CircularProgressIndicator()),
                  )
                else
                  for (final k in data)
                    KartuKategori(
                      ikon: k.ikon,
                      nama: k.nama,
                      keterangan: '${k.soal.length} soal',
                      onTap: () => _mulai(k),
                    ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
