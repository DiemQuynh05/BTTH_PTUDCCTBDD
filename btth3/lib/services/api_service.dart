import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/book_model.dart';

class ApiService {
  Future<List<Book>> fetchBooks({String query = 'flutter'}) async {
    try {
      final safeQuery = query.replaceAll(' ', '+');
      final url = 'https://openlibrary.org/search.json?q=$safeQuery';
      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        // Open Library trả về danh sách trong key 'docs'
        List<dynamic> data = json.decode(response.body)['docs'];
        return data.map((json) => Book.fromJson(json)).toList();
      } else {
        throw Exception('Lỗi server: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Không thể kết nối mạng: $e');
    }
  }
}
