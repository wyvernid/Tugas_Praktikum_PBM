import 'package:flutter/material.dart';
import '../model/product_model.dart';

// Widget untuk menampilkan satu item produk di ListView
class ProductTile extends StatelessWidget {
  final ProductData item;
  final VoidCallback onHapus;

  const ProductTile({super.key, required this.item, required this.onHapus});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Info nama, harga, dan deskripsi produk
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.ProductName,
                    style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Colors.black87)),
                const SizedBox(height: 3),
                Text(item.rupiahFormat,
                    style:
                        TextStyle(fontSize: 13, color: Colors.grey.shade600)),
                if (item.ProductDesc.isNotEmpty) ...[
                  const SizedBox(height: 3),
                  Text(item.ProductDesc,
                      style: TextStyle(
                          fontSize: 12, color: Colors.grey.shade400),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis),
                ],
              ],
            ),
          ),
          const SizedBox(width: 12),

          // Tombol hapus produk (soft delete)
          IconButton(
            onPressed: onHapus,
            icon: const Icon(Icons.delete_outline_rounded,
                color: Colors.redAccent, size: 20),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
          ),
        ],
      ),
    );
  }
}

// Widget field input untuk bottom sheet tambah produk
class InputField extends StatelessWidget {
  final TextEditingController ctrl;
  final String lbl;
  final String hint;
  final TextInputType? tipe;
  final int baris;
  final String? Function(String?)? val;

  const InputField({
    super.key,
    required this.ctrl,
    required this.lbl,
    required this.hint,
    this.tipe,
    this.baris = 1,
    this.val,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Label di atas field
        Text(lbl,
            style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w700,
                color: Colors.grey.shade500,
                letterSpacing: 1.0)),
        const SizedBox(height: 6),
        TextFormField(
          controller: ctrl,
          keyboardType: tipe,
          maxLines: baris,
          style: const TextStyle(fontSize: 14, color: Colors.black87),
          validator: val,
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 13),
            filled: true,
            fillColor: Colors.grey.shade50,
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: Colors.grey.shade200),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: Colors.grey.shade200),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: Colors.black, width: 1.5),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: Colors.redAccent),
            ),
          ),
        ),
      ],
    );
  }
}

// Widget field input untuk submit_screen
class FormFieldItem extends StatelessWidget {
  final TextEditingController ctrl;
  final String lbl;
  final String hint;
  final TextInputType? tipe;
  final int baris;
  final String? Function(String?)? val;

  const FormFieldItem({
    super.key,
    required this.ctrl,
    required this.lbl,
    required this.hint,
    this.tipe,
    this.baris = 1,
    this.val,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Label di atas field
        Text(lbl,
            style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w700,
                color: Colors.grey.shade500,
                letterSpacing: 1.0)),
        const SizedBox(height: 8),
        TextFormField(
          controller: ctrl,
          keyboardType: tipe,
          maxLines: baris,
          style: const TextStyle(fontSize: 14, color: Colors.black87),
          validator: val,
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 13),
            filled: true,
            fillColor: Colors.grey.shade50,
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(color: Colors.grey.shade200),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(color: Colors.grey.shade200),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: Colors.black, width: 1.5),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: Colors.redAccent),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: Colors.redAccent),
            ),
          ),
        ),
      ],
    );
  }
}