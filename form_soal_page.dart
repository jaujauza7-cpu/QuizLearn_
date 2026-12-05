import 'package:flutter/material.dart';

import '../components/header_bar.dart';
import '../components/tombol_utama.dart';
import '../models/soal_model.dart';
import '../services/soal_service.dart';
import '../theme.dart';

/// Form tambah / edit satu soal. Mengembalikan `true` jika berhasil disimpan.
class FormSoalPage extends StatefulWidget {
  final String kategoriId;
  final int? indeks; // null = tambah soal baru, angka = edit soal ke-indeks
  final SoalModel? soal;

  const FormSoalPage({
    super.key,
    required this.kategoriId,
    this.indeks,
    this.soal,
  });

  @override
  State<FormSoalPage> createState() => _FormSoalPageState();
}

class _FormSoalPageState extends State<FormSoalPage> {
  final _pertanyaan = TextEditingController();
  final _opsi = List.generate(4, (_) => TextEditingController());
  final _pembahasan = TextEditingController();
  int _benar = 0;
  bool _menyimpan = false;

  bool get _edit => widget.indeks != null;

  @override
  void initState() {
    super.initState();
    final s = widget.soal;
    if (s != null) {
      _pertanyaan.text = s.pertanyaan;
      for (int i = 0; i < 4 && i < s.opsi.length; i++) {
        _opsi[i].text = s.opsi[i];
      }
      _pembahasan.text = s.pembahasan;
      _benar = s.jawabanBenar;
    }
  }

  @override
  void dispose() {
    _pertanyaan.dispose();
    for (final c in _opsi) {
      c.dispose();
    }
    _pembahasan.dispose();
    super.dispose();
  }

  void _pesan(String teks) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(teks)));
  }

  Future<void> _simpan() async {
    final tanya = _pertanyaan.text.trim();
    final opsi = _opsi.map((c) => c.text.trim()).toList();
    if (tanya.isEmpty) {
      _pesan('Pertanyaan wajib diisi');
      return;
    }
    if (opsi.any((o) => o.isEmpty)) {
      _pesan('Keempat pilihan jawaban wajib diisi');
      return;
    }
    var bahas = _pembahasan.text.trim();
    if (bahas.isEmpty) {
      bahas = 'Jawaban yang benar adalah ${opsi[_benar]}.';
    }
    final soal = SoalModel(
      pertanyaan: tanya,
      opsi: opsi,
      jawabanBenar: _benar,
      pembahasan: bahas,
    );

    setState(() => _menyimpan = true);
    if (_edit) {
      await SoalService.ubahSoal(widget.kategoriId, widget.indeks!, soal);
    } else {
      await SoalService.tambahSoal(widget.kategoriId, soal);
    }
    if (!mounted) return;
    Navigator.of(context).pop(true);
  }

  InputDecoration _dekor(String label) {
    return InputDecoration(
      labelText: label,
      filled: true,
      fillColor: Colors.white,
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Warna.garis),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Warna.navy, width: 2),
      ),
    );
  }

  Widget _barisOpsi(int i) {
    final huruf = String.fromCharCode(65 + i); // A, B, C, D
    final terpilih = _benar == i;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          InkWell(
            onTap: () => setState(() => _benar = i),
            borderRadius: BorderRadius.circular(24),
            child: Padding(
              padding: const EdgeInsets.all(6),
              child: Icon(
                terpilih ? Icons.check_circle : Icons.radio_button_unchecked,
                color: terpilih ? Warna.benar : Colors.grey,
                size: 28,
              ),
            ),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: TextField(
              controller: _opsi[i],
              decoration: _dekor('Pilihan $huruf'),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          HeaderBar(judul: _edit ? 'Edit Soal' : 'Tambah Soal', kembali: true),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(18),
              children: [
                TextField(
                  controller: _pertanyaan,
                  minLines: 2,
                  maxLines: 5,
                  decoration: _dekor('Pertanyaan'),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Pilihan jawaban (ketuk lingkaran untuk menandai jawaban benar):',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: Warna.teks,
                  ),
                ),
                const SizedBox(height: 10),
                for (int i = 0; i < 4; i++) _barisOpsi(i),
                const SizedBox(height: 6),
                TextField(
                  controller: _pembahasan,
                  minLines: 2,
                  maxLines: 5,
                  decoration: _dekor('Pembahasan (boleh dikosongkan)'),
                ),
                const SizedBox(height: 20),
                TombolUtama(
                  label: _edit ? 'Simpan Perubahan' : 'Simpan Soal',
                  ikonDepan: Icons.save,
                  memuat: _menyimpan,
                  onTap: _menyimpan ? null : _simpan,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
