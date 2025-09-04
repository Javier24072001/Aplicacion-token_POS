import 'package:flutter/material.dart';
import 'services/token_service.dart';

class TokenAuthorizationPage extends StatefulWidget {
  const TokenAuthorizationPage({super.key});

  @override
  State<TokenAuthorizationPage> createState() => _TokenAuthorizationPageState();
}

class _TokenAuthorizationPageState extends State<TokenAuthorizationPage> {
  late Future<List<Map<String, dynamic>>> _futureTokens;

  Map<int, bool> _isEditing = {};
  Map<int, TextEditingController> _controllers = {};

  @override
  void initState() {
    super.initState();
    _futureTokens = TokenService.fetchPendingTokens();
  }

  void _refreshTokens() {
    setState(() {
      _futureTokens = TokenService.fetchPendingTokens();
      _isEditing.clear();
      _controllers.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Autorizaciones'),
        backgroundColor: Colors.green,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _refreshTokens,
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () {
              Navigator.pushReplacementNamed(context, '/');
            },
          ),
        ],
      ),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: _futureTokens,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return const Center(child: Text('Error al cargar los tokens'));
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('No hay solicitudes pendientes'));
          }

          final tokens = snapshot.data!;

          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: tokens.length,
            itemBuilder: (context, index) {
              final token = tokens[index];
              final isEditing = _isEditing[token['tok_id']] ?? false;

              _controllers[token['tok_id']] ??= TextEditingController(
                text: token['cantidad'].toString(),
              );

              return Card(
                color: Colors.teal.withOpacity(0.85),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                elevation: 5,
                margin: const EdgeInsets.symmetric(vertical: 8),
                child: Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Código: ${token['tok_codigo']}',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Fecha: ${token['venta_fecha']}',
                        style: const TextStyle(
                          fontSize: 14,
                          color: Colors.white70,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Producto: ${token['producto']}',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 6),

                      isEditing
                          ? TextField(
                              controller: _controllers[token['tok_id']],
                              keyboardType: TextInputType.number,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                              ),
                              decoration: const InputDecoration(
                                labelText: "Cantidad",
                                labelStyle: TextStyle(color: Colors.white70),
                                enabledBorder: UnderlineInputBorder(
                                  borderSide: BorderSide(color: Colors.white70),
                                ),
                                focusedBorder: UnderlineInputBorder(
                                  borderSide: BorderSide(color: Colors.white),
                                ),
                              ),
                            )
                          : Text(
                              'Cantidad: ${token['cantidad']}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                              ),
                            ),
                      const SizedBox(height: 12),

                      Row(
                        children: [
                          // Botón Editar / Guardar
                          Expanded(
                            child: ElevatedButton.icon(
                              icon: Icon(
                                isEditing ? Icons.save : Icons.edit,
                                size: 18,
                              ),
                              label: Text(
                                isEditing ? 'Guardar' : 'Editar',
                                style: const TextStyle(fontSize: 14),
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.orange,
                                padding: const EdgeInsets.symmetric(
                                  vertical: 8,
                                ),
                              ),
                              onPressed: () async {
                                if (isEditing) {
                                  final nuevaCantidad =
                                      int.tryParse(
                                        _controllers[token['tok_id']]!.text,
                                      ) ??
                                      token['cantidad'];

                                  final updated =
                                      await TokenService.updateQuantity(
                                        token['id_venta_producto'],
                                        nuevaCantidad,
                                      );

                                  if (updated) {
                                    setState(() {
                                      token['cantidad'] = nuevaCantidad;
                                      _isEditing[token['tok_id']] = false;
                                    });

                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text('Cantidad actualizada'),
                                      ),
                                    );
                                  } else {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text(
                                          'Error al actualizar cantidad',
                                        ),
                                      ),
                                    );
                                  }
                                } else {
                                  setState(() {
                                    _isEditing[token['tok_id']] = true;
                                  });
                                }
                              },
                            ),
                          ),
                          const SizedBox(width: 6),

                          // Botón Aprobar
                          Expanded(
                            child: ElevatedButton.icon(
                              icon: const Icon(Icons.check, size: 18),
                              label: const Text(
                                'Aprobar',
                                style: TextStyle(fontSize: 14),
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.green,
                                padding: const EdgeInsets.symmetric(
                                  vertical: 8,
                                ),
                              ),
                              onPressed: () async {
                                final ok = await TokenService.approveToken(
                                  token['tok_id'],
                                );
                                if (ok) {
                                  _refreshTokens(); // ✅ recargar lista en vez de removeAt
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text('Venta aprobada'),
                                    ),
                                  );
                                }
                              },
                            ),
                          ),
                          const SizedBox(width: 6),

                          // Botón Rechazar
                          Expanded(
                            child: ElevatedButton.icon(
                              icon: const Icon(Icons.cancel, size: 18),
                              label: const Text(
                                'Rechazar',
                                style: TextStyle(fontSize: 14),
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.red,
                                padding: const EdgeInsets.symmetric(
                                  vertical: 8,
                                ),
                              ),
                              onPressed: () async {
                                final ok = await TokenService.rejectToken(
                                  token['tok_id'],
                                );
                                if (ok) {
                                  _refreshTokens(); // ✅ igual aquí
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text('Venta rechazada'),
                                    ),
                                  );
                                }
                              },
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
