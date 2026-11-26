import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  // Ambil kurs USD -> IDR
  static Future<double?> getUsdToIdrRate() async {
    try {
      final response = await http.get(Uri.parse('https://open.er-api.com/v6/latest/USD')).timeout(const Duration(seconds: 10));
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return (data['rates']?['IDR'] as num?)?.toDouble();
      }
      return null;
    } catch (_) { return null; }
  }

  // Ambil produk dari API publik
  static Future<List<Map<String, dynamic>>> fetchExternalProducts() async {
    try {
      final response = await http.get(Uri.parse('https://dummyjson.com/products?limit=5')).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final List products = data['products'];
        return products.map((p) => {
          'title': p['title'],
          'price': p['price'],
          'image': p['thumbnail'],
        }).toList();
      }
      return [];
    } catch (_) { return []; }
  }
}