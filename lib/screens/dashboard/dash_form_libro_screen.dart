import 'package:flutter/material.dart';
import '../../core/supabase_config.dart';
import '../../models/libro.dart';

class DashFormLibroScreen extends StatefulWidget {
  final Libro? libro;
  const DashFormLibroScreen({super.key, this.libro});
  @override
  State<DashFormLibroScreen> createState() => _DashFormLibroScreenState();
}

class _DashFormLibroScreenState extends State<DashFormLibroScreen> {
  final _tituloCtrl = TextEditingController();
  final _descripcionCtrl = TextEditingController();
  final _precioCtrl = TextEditingController();
  final _portadaCtrl = TextEditingController();
  String _formato = 'ebook';
  String _estado = 'disponible';
  bool _guardando = false;

  bool get _esEdicion => widget.libro != null;

  @override
  void initState() {
    super.initState();
    if (_esEdicion) {
      final l = widget.libro!;
      _tituloCtrl.text = l.titulo;
      _descripcionCtrl.text = l.descripcion ?? '';
      _precioCtrl.text = l.precio.toString();
      _portadaCtrl.text = l.portada ?? '';
      _formato = l.formato;
      _estado = l.estadoPublicacion;
    }
  }

  Future<void> _guardar() async {
    if (_tituloCtrl.text.trim().isEmpty || _precioCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Título y precio son obligatorios')),
      );
      return;
    }

    setState(() => _guardando = true);

    final datos = {
      'titulo': _tituloCtrl.text.trim(),
      'descripcion': _descripcionCtrl.text.trim(),
      'precio': double.tryParse(_precioCtrl.text.trim()) ?? 0.0,
      'portada': _portadaCtrl.text.trim().isEmpty
          ? null
          : _portadaCtrl.text.trim(),
      'formato': _formato,
      'estado_publicacion': _estado,
    };

    try {
      if (_esEdicion) {
        await supabase.from('libros').update(datos).eq('id', widget.libro!.id);
        if (mounted)
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(const SnackBar(content: Text('Libro actualizado ✅')));
      } else {
        await supabase.from('libros').insert(datos);
        if (mounted)
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(const SnackBar(content: Text('Libro creado ✅')));
      }
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted)
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error: $e')));
    } finally {
      if (mounted) setState(() => _guardando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_esEdicion ? 'Editar Libro' : 'Nuevo Libro')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: _tituloCtrl,
              decoration: const InputDecoration(
                labelText: 'Título *',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _descripcionCtrl,
              maxLines: 4,
              decoration: const InputDecoration(
                labelText: 'Descripción',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _precioCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Precio *',
                prefixText: '\$',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _portadaCtrl,
              decoration: const InputDecoration(
                labelText: 'URL de portada',
                hintText: 'https://...',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: _formato,
              decoration: const InputDecoration(
                labelText: 'Formato',
                border: OutlineInputBorder(),
              ),
              items: const [
                DropdownMenuItem(value: 'ebook', child: Text('Ebook')),
                DropdownMenuItem(value: 'audiobook', child: Text('Audiobook')),
              ],
              onChanged: (v) => setState(() => _formato = v!),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: _estado,
              decoration: const InputDecoration(
                labelText: 'Estado',
                border: OutlineInputBorder(),
              ),
              items: const [
                DropdownMenuItem(
                  value: 'disponible',
                  child: Text('Disponible'),
                ),
                DropdownMenuItem(
                  value: 'proximamente',
                  child: Text('Próximamente'),
                ),
              ],
              onChanged: (v) => setState(() => _estado = v!),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _guardando ? null : _guardar,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                child: _guardando
                    ? const CircularProgressIndicator()
                    : Text(
                        _esEdicion ? 'Guardar cambios' : 'Crear libro',
                        style: const TextStyle(fontSize: 16),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
