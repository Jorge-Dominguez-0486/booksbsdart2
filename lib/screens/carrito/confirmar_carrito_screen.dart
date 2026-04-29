import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/supabase_config.dart';
import '../../providers/carrito_provider.dart';

class ConfirmarCarritoScreen extends StatefulWidget {
  const ConfirmarCarritoScreen({super.key});
  @override
  State<ConfirmarCarritoScreen> createState() =>
      _ConfirmarCarritoScreenState();
}

class _ConfirmarCarritoScreenState
    extends State<ConfirmarCarritoScreen> {
  bool _procesando = false;

  Future<void> _procesarCompra() async {
    setState(() => _procesando = true);
    final carrito = context.read<CarritoProvider>();
    final usuario = supabase.auth.currentUser;

    if (usuario == null) return;

    try {
      // 1. Crear pedido
      final pedidoRes = await supabase
          .from('pedidos')
          .insert({
            'usuario_id': usuario.id,
            'total_pagado': carrito.total,
            'estado_pago': 'completado',
          })
          .select()
          .single();

      final pedidoId = pedidoRes['id'];

      // 2. Insertar detalles y biblioteca
      for (final item in carrito.items.values) {
        await supabase.from('detalle_pedidos').insert({
          'pedido_id': pedidoId,
          'libro_id': item.libro.id,
          'precio_compra': item.precio,
        });

        // Agregar a biblioteca si no existe
        await supabase.from('biblioteca_usuarios').upsert({
          'usuario_id': usuario.id,
          'libro_id': item.libro.id,
        }, onConflict: 'usuario_id,libro_id');
      }

      // 3. Limpiar carrito
      carrito.limpiar();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text('¡Compra exitosa! Los libros están en tu biblioteca 🎉')),
        );
        // Volver al home
        Navigator.of(context).popUntil((route) => route.isFirst);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error al procesar compra: $e')));
      }
    } finally {
      if (mounted) setState(() => _procesando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final carrito = context.watch<CarritoProvider>();
    final items = carrito.items.values.toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Confirmar Compra')),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: items.length,
              itemBuilder: (context, i) {
                final item = items[i];
                return ListTile(
                  leading: item.libro.portada != null
                      ? Image.network(item.libro.portada!,
                          width: 45, height: 60, fit: BoxFit.cover)
                      : const Icon(Icons.book),
                  title: Text(item.libro.titulo),
                  trailing: Text(
                      '\$${item.precio.toStringAsFixed(2)}',
                      style: const TextStyle(fontWeight: FontWeight.bold)),
                );
              },
            ),
          ),
          Container(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Subtotal'),
                    Text('\$${carrito.subtotal.toStringAsFixed(2)}'),
                  ],
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('IVA (16%)'),
                    Text('\$${carrito.iva.toStringAsFixed(2)}'),
                  ],
                ),
                const Divider(),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Total',
                        style: TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 16)),
                    Text('\$${carrito.total.toStringAsFixed(2)}',
                        style: const TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 16)),
                  ],
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _procesando ? null : _procesarCompra,
                    style: ElevatedButton.styleFrom(
                        padding:
                            const EdgeInsets.symmetric(vertical: 14),
                        backgroundColor:
                            Theme.of(context).colorScheme.primary),
                    child: _procesando
                        ? const CircularProgressIndicator(
                            color: Colors.white)
                        : const Text('Pagar ahora',
                            style: TextStyle(
                                fontSize: 16, color: Colors.white)),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}