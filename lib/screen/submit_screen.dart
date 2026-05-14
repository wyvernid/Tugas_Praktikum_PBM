import 'package:flutter/material.dart';
import '../model/user_model.dart';
import '../services/product_service.dart';
import '../widget/widget.dart';

class SubmitScreen extends StatefulWidget {
  final UserData dataUser;
  const SubmitScreen({super.key, required this.dataUser});

  @override
  State<SubmitScreen> createState() => _SubmitScreenState();
}

class _SubmitScreenState extends State<SubmitScreen> {
  final _fKey = GlobalKey<FormState>();

  final _namaCtrl = TextEditingController();
  final _hargaCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _ghCtrl = TextEditingController();

  bool _kirim = false;
  bool _sukses = false;

  @override
  void dispose() {
    _namaCtrl.dispose();
    _hargaCtrl.dispose();
    _descCtrl.dispose();
    _ghCtrl.dispose();
    super.dispose();
  }

  // Submit tugas ke API
  Future<void> _prosesSubmit() async {
    if (!_fKey.currentState!.validate()) return;

    setState(() => _kirim = true);

    try {
      final hasil = await productService.kumpulkanTugas(
        nama: _namaCtrl.text.trim(),
        harga: int.parse(_hargaCtrl.text.trim()),
        deskripsi: _descCtrl.text.trim(),
        urlGithub: _ghCtrl.text.trim(),
      );

      if (!mounted) return;

      hasil['success'] == true
          ? setState(() => _sukses = true)
          : _snackErr(hasil['message']);
    } catch (e) {
      _snackErr('Gagal terhubung ke server');
    } finally {
      if (mounted) setState(() => _kirim = false);
    }
  }

  void _snackErr(String? msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg ?? 'Terjadi kesalahan',
          style: const TextStyle(color: Colors.redAccent, fontSize: 13)),
      backgroundColor: Colors.white,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: BorderSide(color: Colors.grey.shade200),
      ),
      elevation: 2,
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded,
              color: Colors.black, size: 18),
          onPressed: () => Navigator.pop(context),
        ),
        titleSpacing: 0,
        title: const Text('Submit Tugas',
            style: TextStyle(
                color: Colors.black,
                fontSize: 16,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.3)),
      ),
      body: Column(
        children: [
          Divider(height: 1, thickness: 1, color: Colors.grey.shade100),
          Expanded(child: _sukses ? _halamanSukses() : _halamanForm()),
        ],
      ),
    );
  }

  Widget _halamanSukses() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.check_circle_outline_rounded,
                size: 52, color: Colors.grey.shade800),
            const SizedBox(height: 20),
            const Text(
              'Tugas Berhasil\nDisubmit',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: Colors.black,
                height: 1.2,
                letterSpacing: -0.8,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              'Data kamu sudah tercatat di dashboard\nasisten praktikum.',
              textAlign: TextAlign.center,
              style: TextStyle(
                  fontSize: 13, color: Colors.grey.shade500, height: 1.6),
            ),
            const SizedBox(height: 36),

            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.black,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10)),
                ),
                child: const Text('Kembali',
                    style:
                        TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _halamanForm() {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
      child: Form(
        key: _fKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: Colors.grey.shade50,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: Row(
                children: [
                  Icon(Icons.info_outline_rounded,
                      size: 16, color: Colors.grey.shade500),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Submit hanya bisa dilakukan sekali. Pastikan data sudah benar.',
                      style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey.shade600,
                          height: 1.4),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 28),

            FormFieldItem(
              ctrl: _namaCtrl,
              lbl: 'NAMA PRODUK',
              hint: 'Contoh: MacBook Pro M5 2026',
              val: (v) => v!.isEmpty ? 'Wajib diisi' : null,
            ),
            const SizedBox(height: 18),

            FormFieldItem(
              ctrl: _hargaCtrl,
              lbl: 'HARGA (RP)',
              hint: 'Contoh: 32450000',
              tipe: TextInputType.number,
              val: (v) {
                if (v!.isEmpty) return 'Wajib diisi';
                if (int.tryParse(v) == null) return 'Harus berupa angka';
                return null;
              },
            ),
            const SizedBox(height: 18),

            FormFieldItem(
              ctrl: _descCtrl,
              lbl: 'DESKRIPSI',
              hint: 'Deskripsi produk...',
              baris: 3,
              val: (v) => v!.isEmpty ? 'Wajib diisi' : null,
            ),
            const SizedBox(height: 18),

            FormFieldItem(
              ctrl: _ghCtrl,
              lbl: 'LINK GITHUB',
              hint: 'https://github.com/username/repo',
              val: (v) {
                if (v!.isEmpty) return 'Wajib diisi';
                if (!v.startsWith('https://github.com/'))
                  return 'URL tidak valid';
                return null;
              },
            ),
            const SizedBox(height: 36),

            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed: _kirim ? null : _prosesSubmit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.black,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10)),
                ),
                child: _kirim
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                            color: Colors.white, strokeWidth: 2))
                    : const Text('Submit Tugas',
                        style: TextStyle(
                            fontSize: 15, fontWeight: FontWeight.w600)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}