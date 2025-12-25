import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/hijab_model.dart';

class ApiService {
  static const String baseUrl = 'https://gist.githubusercontent.com/Ekapurnama06/cb46c28614c0be030be2151a961cd88c/raw/59b69fe5a8f2f0d54c7dd0236ce32ac50a6b975d/katalog_hijab.json';

  Future<List<HijabModel>> fetchHijabs() async {
    try {
      final response = await http.get(Uri.parse(baseUrl))
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);

        // Pastikan key di JSON Anda memang bernama 'products'
        final List<dynamic> products = data['products'] ?? [];

        return products.map((item) => HijabModel.fromJson(item)).toList();
      } else {
        throw Exception('Gagal memuat data hijab: ${response.statusCode}');
      }
    } catch (e) {
      // Menggunakan debugPrint lebih disarankan daripada print di produksi
      print('Error fetching hijabs: $e');
      return [];
    }
  }

  Future<List<String>> fetchCategories() async {
    return [
      'Semua',
      'Hijab Segi Empat',
      'Hijab Pashmina',
      'Hijab Instant',
      'Hijab Sport'
    ];
  }
}