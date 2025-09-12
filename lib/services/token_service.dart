import 'dart:convert';
import 'package:http/http.dart' as http;

class TokenService {
  static const String baseUrl =
      'https://apianalisis-production.up.railway.app/api';

  // Obtener tokens pendientes
  static Future<List<Map<String, dynamic>>> fetchPendingTokens() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/tokens'));
      if (response.statusCode == 200) {
        List<dynamic> data = json.decode(response.body);
        return List<Map<String, dynamic>>.from(data);
      } else {
        throw Exception('Error al cargar los tokens: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error al conectar con el servidor: $e');
    }
  }

  // Aprobar token
  static Future<bool> approveToken(int id) async {
    try {
      final response = await http.put(Uri.parse('$baseUrl/tokens/$id/aprobar'));
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }

  // Rechazar token
  static Future<bool> rejectToken(int id) async {
    try {
      final response = await http.put(
        Uri.parse('$baseUrl/tokens/$id/rechazar'),
      );
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }

  // Actualizar cantidad de venta de producto
  static Future<bool> updateQuantity(int idVentaProducto, int cantidad) async {
    try {
      final response = await http.put(
        Uri.parse('$baseUrl/venta-productos/$idVentaProducto/cantidad'),
        headers: {"Content-Type": "application/json"},
        body: json.encode({"cantidad": cantidad}),
      );
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }
}
