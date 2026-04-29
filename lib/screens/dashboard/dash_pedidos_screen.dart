import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../core/supabase_config.dart';

class DashPedidosScreen extends StatefulWidget {
  const DashPedidosScreen({super.key});
  @override
  State<DashPedidosScreen> createState() => _DashPedidosScreenState();
}

class _DashPedidosScreenState extends State<DashPedidosScreen> {
  List<Map<String, dynamic>> _pedidos = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _cargar();
  }

  Future<void> _cargar() async {
    setState(() => _loading = true);
    try {
      final res = await supabase
          .from('pedidos')
          .select('*, detalle_pedidos(*, libros(titulo))')
          .order('fecha_pedido', ascending: false);
      setState(() {
        _pedidos = List<Map<String, dynamic>>.from(res);
        _loading = false;
      });
    } catch (e) {
      if (mounted)
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error: $e')));
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Ver Pedidos')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _pedidos.isEmpty
          ? const Center(child: Text('No hay pedidos'))
          : ListView.separated(
              padding: const EdgeInsets.all(12),
              itemCount: _pedidos.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (context, i) {
                final p = _pedidos[i];
                final fecha = DateFormat(
                  'dd/MM/yyyy HH:mm',
                ).format(DateTime.parse(p['fecha_pedido']));
                final detalles = p['detalle_pedidos'] as List? ?? [];
                final estado = p['estado_pago'] ?? 'pendiente';
                Color estadoColor = estado == 'completado'
                    ? Colors.green
                    : estado == 'pendiente'
                    ? Colors.orange
                    : Colors.red;

                return Card(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: ExpansionTile(
                    title: Text(
                      'Pedido #${p['id']}',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text(fecha, style: const TextStyle(fontSize: 12)),
                    trailing: Chip(
                      label: Text(
                        estado.toUpperCase(),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                        ),
                      ),
                      backgroundColor: estadoColor,
                      padding: EdgeInsets.zero,
                    ),
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                        child: Column(
                          children: [
                            ...detalles.map(
                              (d) => Padding(
                                padding: const EdgeInsets.only(bottom: 4),
                                child: Row(
                                  children: [
                                    const Icon(
                                      Icons.book,
                                      size: 16,
                                      color: Colors.grey,
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        d['libros']?['titulo'] ?? 'Eliminado',
                                      ),
                                    ),
                                    Text(
                                      '\$${(d['precio_compra'] as num).toStringAsFixed(2)}',
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const Divider(),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text(
                                  'Total',
                                  style: TextStyle(fontWeight: FontWeight.bold),
                                ),
                                Text(
                                  '\$${(p['total_pagado'] as num).toStringAsFixed(2)}',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }
}
