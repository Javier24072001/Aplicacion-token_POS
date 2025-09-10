import 'dart:convert';
import 'package:http/http.dart' as http;
import 'dart:io';

class ApiService {
  static const String baseUrl = 'https://apianalisis-production.up.railway.app';

  // -------------------- LOGIN --------------------
  static Future<Map<String, dynamic>> login(
    String email,
    String password,
  ) async {
    final url = Uri.parse('$baseUrl/login');
    try {
      final response = await http
          .post(
            url,
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
            body: json.encode({'email': email, 'password': password}),
          )
          .timeout(
            const Duration(seconds: 10),
            onTimeout: () {
              throw Exception(
                'Tiempo de espera agotado. Verifica tu conexión.',
              );
            },
          );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return {'success': true, 'token': data['token'], 'user': data['user']};
      } else {
        final errorData = json.decode(response.body);
        return {
          'success': false,
          'message': errorData['message'] ?? 'Credenciales incorrectas',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': e.toString().replaceAll('Exception: ', ''),
      };
    }
  }

  // -------------------- VERIFY FACE --------------------
  static Future<Map<String, dynamic>> verifyFace(int userId, File photo) async {
    final url = Uri.parse('$baseUrl/verify-face');
    var request = http.MultipartRequest('POST', url);

    request.fields['userId'] = userId.toString();
    request.files.add(await http.MultipartFile.fromPath('photo', photo.path));

    try {
      final response = await request.send().timeout(
        const Duration(seconds: 15),
        onTimeout: () {
          throw Exception('Tiempo de espera agotado. Verifica tu conexión.');
        },
      );

      final resBody = await response.stream.bytesToString();

      if (response.statusCode == 200) {
        return json.decode(resBody);
      } else {
        // Intentamos decodificar mensaje de error del servidor
        try {
          final errorData = json.decode(resBody);
          return {
            'success': false,
            'message': errorData['message'] ?? 'Error en verificación',
          };
        } catch (_) {
          return {'success': false, 'message': 'Error en verificación'};
        }
      }
    } catch (e) {
      return {
        'success': false,
        'message': e.toString().replaceAll('Exception: ', ''),
      };
    }
  }
}
