// lib/services/api_service.dart
import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  static const baseUrl = "https://api.spaceflightnewsapi.net/v4";

  static Future<List<dynamic>> fetchList(String category) async {
    final res = await http.get(Uri.parse("$baseUrl/$category/"));
    if (res.statusCode == 200) {
      return jsonDecode(res.body)["results"];
    } else {
      throw Exception("Failed to load data");
    }
  }

  static Future<Map<String, dynamic>> fetchDetail(
    String category,
    int id,
  ) async {
    final res = await http.get(Uri.parse("$baseUrl/$category/$id/"));
    if (res.statusCode == 200) {
      return jsonDecode(res.body);
    } else {
      throw Exception("Failed to load detail");
    }
  }
}
