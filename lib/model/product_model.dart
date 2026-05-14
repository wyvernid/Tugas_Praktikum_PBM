class ProductData {
  final int ProductId;
  final String ProductName;
  final double ProductPrice;
  final String ProductDesc;
  final String CreatedAt;

  ProductData({
    required this.ProductId,
    required this.ProductName,
    required this.ProductPrice,
    required this.ProductDesc,
    required this.CreatedAt,
  });

  // Konversi JSON dari API menjadi objek ProductData
  factory ProductData.fromJson(Map<String, dynamic> json) => ProductData(
        ProductId: json['id'],
        ProductName: json['name'],
        ProductPrice: double.parse(json['price'].toString()),
        ProductDesc: json['description'] ?? '',
        CreatedAt: json['created_at'] ?? '',
      );

// Format Harga
  String get rupiahFormat {
    final str = ProductPrice.toStringAsFixed(0).replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (m) => '${m[1]}.',
    );
    return 'Rp $str';
  }
}