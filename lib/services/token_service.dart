import 'dart:convert';
import 'package:http/http.dart' as http;

class TokenService {
  static const String baseUrl =
      'https://apianalisis-production.up.railway.app/api';

  static Future<List<Map<String, dynamic>>> fetchPendingTokens() async {
    final response = await http.get(Uri.parse('$baseUrl/tokens'));
    if (response.statusCode == 200) {
      List<dynamic> data = json.decode(response.body);
      return List<Map<String, dynamic>>.from(data);
    } else {
      throw Exception('Error al cargar los tokens');
    }
  }

  static Future<bool> approveToken(int id) async {
    final response = await http.put(Uri.parse('$baseUrl/tokens/$id/aprobar'));
    return response.statusCode == 200;
  }

  static Future<bool> rejectToken(int id) async {
    final response = await http.put(Uri.parse('$baseUrl/tokens/$id/rechazar'));
    return response.statusCode == 200;
  }

  static Future<bool> updateQuantity(int idVentaProducto, int cantidad) async {
    final response = await http.put(
      Uri.parse('$baseUrl/venta-productos/$idVentaProducto/cantidad'),
      headers: {"Content-Type": "application/json"},
      body: json.encode({"cantidad": cantidad}),
    );
    return response.statusCode == 200;
  }
}
