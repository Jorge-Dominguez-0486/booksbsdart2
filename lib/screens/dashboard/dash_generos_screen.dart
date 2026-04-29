import 'package:flutter/material.dart';
import '../../core/supabase_config.dart';

class DashGenerosScreen extends StatefulWidget {
  const DashGenerosScreen({super.key});
  @override
  State<DashGenerosScreen> createState() => _DashGenerosScreenState();
}

class _DashGenerosScreenState extends State<DashGenerosScreen> {
  List<Map<String, dynamic>> _generos = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _cargar();
  }

  Future<void> _cargar() async {
    setState(() => _loading = true);
    final res = await supabase.from('generos').select().order('nombre_genero');
    setState(() {
      _generos = List<Map<String, dynamic>>.from(res);
      _loading = false;
    });
  }

  Future<void> _mostrarForm({Map<String, dynamic>? genero}) async {
    final nombreCtrl = TextEditingController(
      text: genero?['nombre_genero'] ?? '',
    );
    final descCtrl = TextEditingController(
      text: genero?['descripcion_genero'] ?? '',
    );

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
              genero == null ? 'Nuevo Género' : 'Editar Género',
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
              controller: descCtrl,
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: 'Descripción',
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
                    'nombre_genero': nombreCtrl.text.trim(),
                    'descripcion_genero': descCtrl.text.trim(),
                  };
                  if (genero == null) {
                    await supabase.from('generos').insert(datos);
                  } else {
                    await supabase
                        .from('generos')
                        .update(datos)
                        .eq('id', genero['id']);
                  }
                  if (context.mounted) Navigator.pop(context);
                  _cargar();
                },
                child: Text(genero == null ? 'Crear' : 'Guardar'),
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Future<void> _eliminar(int id) async {
    await supabase.from('generos').delete().eq('id', id);
    _cargar();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Gestionar Géneros')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _mostrarForm(),
        child: const Icon(Icons.add),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView.separated(
              padding: const EdgeInsets.all(12),
              itemCount: _generos.length,
              separatorBuilder: (_, __) => const Divider(),
              itemBuilder: (context, i) {
                final g = _generos[i];
                return ListTile(
                  leading: const CircleAvatar(child: Icon(Icons.category)),
                  title: Text(g['nombre_genero']),
                  subtitle: g['descripcion_genero'] != null
                      ? Text(
                          g['descripcion_genero'],
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        )
                      : null,
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit, color: Colors.blue),
                        onPressed: () => _mostrarForm(genero: g),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: () => _eliminar(g['id']),
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }
}
