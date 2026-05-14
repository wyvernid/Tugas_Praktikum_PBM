import 'package:flutter/material.dart';
import '../model/product_model.dart';
import '../model/user_model.dart';
import '../services/auth_service.dart';
import '../services/product_service.dart';
import '../widget/widget.dart';
import 'login_screen.dart';
import 'submit_screen.dart';

class ProductScreen extends StatefulWidget {
  final UserData dataUser;
  const ProductScreen({super.key, required this.dataUser});

  @override
  State<ProductScreen> createState() => _ProductScreenState();
}

class _ProductScreenState extends State<ProductScreen> {
  List<ProductData> daftarProduk = [];
  bool sedangMuat = true;

  @override
  void initState() {
    super.initState();
    _muatProduk();
  }

  // Ambil daftar produk dari API
  Future<void> _muatProduk() async {
    setState(() => sedangMuat = true);
    try {
      final hasil = await productService.ambilProduk();
      setState(() => daftarProduk = hasil);
    } catch (e) {
      _snack('Gagal memuat: $e');
    } finally {
      setState(() => sedangMuat = false);
    }
  }

  void _snack(String pesan, {bool err = false}) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(pesan,
          style: TextStyle(
              color: err ? Colors.redAccent : Colors.black87, fontSize: 13)),
      backgroundColor: Colors.white,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: BorderSide(color: Colors.grey.shade200),
      ),
      elevation: 2,
    ));
  }

  void _bukaFormTambah() {
    final namaCtrl = TextEditingController();
    final hargaCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    final fKey = GlobalKey<FormState>();
    bool proses = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, ubah) => Padding(
          padding: EdgeInsets.only(
            left: 24,
            right: 24,
            top: 28,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 28,
          ),
          child: Form(
            key: fKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 36,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade200,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                const Text('Tambah Produk',
                    style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: Colors.black,
                        letterSpacing: -0.5)),
                const SizedBox(height: 20),

                // Field nama produk
                InputField(
                  ctrl: namaCtrl,
                  lbl: 'NAMA PRODUK',
                  hint: 'Contoh: Pemotong Rumput S3000',
                  val: (v) => v!.isEmpty ? 'Wajib diisi' : null,
                ),
                const SizedBox(height: 14),

                // Field harga produk
                InputField(
                  ctrl: hargaCtrl,
                  lbl: 'HARGA (RP)',
                  hint: 'Contoh: 100000',
                  tipe: TextInputType.number,
                  val: (v) {
                    if (v!.isEmpty) return 'Wajib diisi';
                    if (int.tryParse(v) == null) return 'Harus angka';
                    return null;
                  },
                ),
                const SizedBox(height: 14),

                // Field deskripsi produk
                InputField(
                  ctrl: descCtrl,
                  lbl: 'DESKRIPSI',
                  hint: 'Deskripsi produk...',
                  baris: 3,
                  val: (v) => v!.isEmpty ? 'Wajib diisi' : null,
                ),
                const SizedBox(height: 24),

                // Tombol simpan draft produk ke API
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: proses
                        ? null
                        : () async {
                            if (!fKey.currentState!.validate()) return;
                            ubah(() => proses = true);

                            // Kirim data produk ke API
                            final ok = await productService.tambahProduk(
                              nama: namaCtrl.text.trim(),
                              harga: int.parse(hargaCtrl.text.trim()),
                              deskripsi: descCtrl.text.trim(),
                            );
                            ubah(() => proses = false);
                            if (ctx.mounted) Navigator.pop(ctx);
                            ok
                                ? _snack('Produk ditambahkan')
                                : _snack('Gagal tambah produk', err: true);
                            if (ok) _muatProduk(); 
                          },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.black,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10)),
                    ),
                    child: proses
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                                color: Colors.white, strokeWidth: 2))
                        : const Text('Simpan',
                            style: TextStyle(
                                fontSize: 15, fontWeight: FontWeight.w600)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Konfirmasi dan hapus produk (soft delete)
  Future<void> _konfirmasiHapus(ProductData item) async {
    final yakin = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        title: const Text('Hapus Produk',
            style: TextStyle(
                color: Colors.black,
                fontWeight: FontWeight.w700,
                fontSize: 16)),
        content: Text('Hapus "${item.ProductName}"?',
            style: TextStyle(color: Colors.grey.shade600, fontSize: 14)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text('Batal', style: TextStyle(color: Colors.grey.shade500)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Hapus',
                style: TextStyle(
                    color: Colors.redAccent, fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );

    if (yakin == true) {
      final ok = await productService.hapusProduk(item.ProductId);
      ok ? _snack('Produk dihapus') : _snack('Gagal hapus', err: true);
      if (ok) _muatProduk(); 
    }
  }

  Future<void> _keluar() async {
    await authService.hapusToken();
    if (mounted) {
      Navigator.pushReplacement(
          context, MaterialPageRoute(builder: (_) => const LoginScreen()));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        toolbarHeight: 0,
      ),
      body: Column(
        children: [
          // Header
          Container(
            width: double.infinity,
            color: Colors.white,
            padding: const EdgeInsets.fromLTRB(20, 20, 8, 16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Katalog Produk',
                        style: TextStyle(
                          fontSize: 36,
                          fontWeight: FontWeight.w800,
                          color: Colors.black,
                          letterSpacing: -0.5,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        widget.dataUser.NIM,
                        style: TextStyle(
                          fontSize: 11,
                          color: Colors.grey.shade400,
                          letterSpacing: 0.5,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        widget.dataUser.FullName,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 1),
                      Text(
                        widget.dataUser.Kelas.ClassName,
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey.shade500,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: _keluar,
                  icon: Icon(Icons.logout_rounded,
                      color: Colors.grey.shade400, size: 20),
                ),
              ],
            ),
          ),
          Divider(height: 1, thickness: 1, color: Colors.grey.shade100),

          Expanded(
            child: sedangMuat
                ? const Center(
                    child: CircularProgressIndicator(
                        color: Colors.black, strokeWidth: 1.5))
                : daftarProduk.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.inbox_outlined,
                                size: 40, color: Colors.grey.shade300),
                            const SizedBox(height: 12),
                            Text('Belum ada produk',
                                style: TextStyle(
                                    color: Colors.grey.shade400,
                                    fontSize: 14)),
                            const SizedBox(height: 4),
                            Text('Tap + untuk menambahkan',
                                style: TextStyle(
                                    color: Colors.grey.shade300,
                                    fontSize: 12)),
                          ],
                        ),
                      )
                    : RefreshIndicator(
                        onRefresh: _muatProduk,
                        color: Colors.black,
                        child: ListView.separated(
                          padding: const EdgeInsets.only(bottom: 16),
                          itemCount: daftarProduk.length,
                          separatorBuilder: (_, __) => Divider(
                            height: 1,
                            thickness: 1,
                            color: Colors.grey.shade100,
                            indent: 20,
                            endIndent: 20,
                          ),
                          itemBuilder: (_, i) => ProductTile(
                            item: daftarProduk[i],
                            onHapus: () => _konfirmasiHapus(daftarProduk[i]),
                          ),
                        ),
                      ),
          ),

          // Tombol submit 
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
            child: SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => SubmitScreen(dataUser: widget.dataUser)),
                ).then((_) => _muatProduk()),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.black,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10)),
                ),
                child: const Text(
                  'Submit Tugas',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                ),
              ),
            ),
          ),
        ],
      ),

      // Tombol tambah produk 
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      floatingActionButton: Padding(
        padding: const EdgeInsets.only(bottom: 80),
        child: FloatingActionButton(
          onPressed: _bukaFormTambah,
          backgroundColor: Colors.black,
          foregroundColor: Colors.white,
          elevation: 0,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          child: const Icon(Icons.add_rounded, size: 26),
        ),
      ),
    );
  }
}