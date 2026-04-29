import 'package:flutter/material.dart';
import '../../core/supabase_config.dart';

class DashAutoresScreen extends StatefulWidget {
  const DashAutoresScreen({super.key});
  @override
  State<DashAutoresScreen> createState() => _DashAutoresScreenState();
}

class _DashAutoresScreenState extends State<DashAutoresScreen> {
  List<Map<String, dynamic>> _autores = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _cargar();
  }

  Future<void> _cargar() async {
    setState(() => _loading = true);
    final res = await supabase.from('autores').select().order('nombre_autor');
    setState(() {
      _autores = List<Map<String, dynamic>>.from(res);
      _loading = false;
    });
  }

  Future<void> _mostrarForm({Map<String, dynamic>? autor}) async {
    final nombreCtrl = TextEditingController(
      text: autor?['nombre_autor'] ?? '',
    );
    final bioCtrl = TextEditingController(text: autor?['biografia'] ?? '');

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
          left: 16,
          right: 16,
          top: 16,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              autor == null ? 'Nuevo Autor' : 'Editar Autor',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: nombreCtrl,
              decoration: const InputDecoration(
                labelText: 'Nombre *',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: bioCtrl,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Biografía',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () async {
                  if (nombreCtrl.text.trim().isEmpty) return;
                  final datos = {
                    'nombre_autor': nombreCtrl.text.trim(),
                    'biografia': bioCtrl.text.trim(),
                  };
                  if (autor == null) {
                    await supabase.from('autores').insert(datos);
                  } else {
                    await supabase
                        .from('autores')
                        .update(datos)
                        .eq('id', autor['id']);
                  }
                  if (context.mounted) Navigator.pop(context);
                  _cargar();
                },
                child: Text(autor == null ? 'Crear' : 'Guardar'),
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Future<void> _eliminar(int id) async {
    await supabase.from('autores').delete().eq('id', id);
    _cargar();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Gestionar Autores')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _mostrarForm(),
        child: const Icon(Icons.add),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView.separated(
              padding: const EdgeInsets.all(12),
              itemCount: _autores.length,
              separatorBuilder: (_, __) => const Divider(),
              itemBuilder: (context, i) {
                final a = _autores[i];
                return ListTile(
                  leading: CircleAvatar(child: Text(a['nombre_autor'][0])),
                  title: Text(a['nombre_autor']),
                  subtitle: a['biografia'] != null
                      ? Text(
                          a['biografia'],
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        )
                      : null,
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit, color: Colors.blue),
                        onPressed: () => _mostrarForm(autor: a),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: () => _eliminar(a['id']),
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }
}
