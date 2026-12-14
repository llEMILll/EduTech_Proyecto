import 'dart:async';
import 'package:material_ui/material_ui.dart';
import '../db/database_helper.dart';

class MateriasScreen extends StatefulWidget {
  const MateriasScreen({super.key});

  @override
  State<MateriasScreen> createState() => _MateriasScreenState();
}

class _MateriasScreenState extends State<MateriasScreen> {
  final TextEditingController _nombreController = TextEditingController();
  final TextEditingController _docenteController = TextEditingController();
  final TextEditingController _creditosController =
      TextEditingController(text: '3');

  var _materias = [];
  bool _cargando = true;

  @override
  void initState() {
    super.initState();
    unawaited(_cargarMaterias());
  }

  @override
  void dispose() {
    _nombreController.dispose();
    _docenteController.dispose();
    _creditosController.dispose();
    super.dispose();
  }

  _cargarMaterias() async {
    setState(() {
      _cargando = true;
    });

    final datos = await DatabaseHelper.instance.obtenerMaterias();

    if (!mounted) {
      return;
    }
    setState(() {
      _materias = datos as List;
      _cargando = false;
    });
  }

  _agregarMateria() async {
    final String nombre = _nombreController.text.trim();
    final String docente = _docenteController.text.trim();
    final int? creditos = int.tryParse(_creditosController.text.trim());

    if (nombre.isEmpty ||
        docente.isEmpty ||
        creditos == null ||
        creditos <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Completa nombre, docente y un número de créditos mayor a 0.',
          ),
        ),
      );
      return;
    }

    await DatabaseHelper.instance.insertarMateria(nombre, docente, creditos);
    _nombreController.clear();
    _docenteController.clear();
    _creditosController.text = '3';

    await _cargarMaterias();
  }

  _eliminarMateria(int id) async {
    await DatabaseHelper.instance.eliminarMateria(id);
    await _cargarMaterias();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Materias')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  children: [
                    TextField(
                      controller: _nombreController,
                      decoration: const InputDecoration(
                        labelText: 'Nombre de la materia',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _docenteController,
                      decoration: const InputDecoration(
                        labelText: 'Docente',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _creditosController,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                              labelText: 'Créditos',
                              border: OutlineInputBorder(),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        FilledButton.icon(
                          onPressed: () {
                            unawaited(_agregarMateria());
                          },
                          icon: const Icon(Icons.add),
                          label: const Text('Guardar'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
          Expanded(
            child: _cargando
                ? const Center(child: CircularProgressIndicator())
                : _materias.isEmpty
                    ? const Center(
                        child: Text('No hay materias registradas todavía.'),
                      )
                    : ListView.builder(
                        itemCount: _materias.length,
                        itemBuilder: (BuildContext context, int index) {
                          final materia = _materias[index];
                          final int id = materia['id'] as int;
                          final String nombre = materia['nombre'] as String;
                          final String docente = materia['docente'] as String;
                          final int creditos = materia['creditos'] as int;

                          return ListTile(
                            leading: const Icon(Icons.book_outlined),
                            title: Text(nombre),
                            subtitle:
                                Text('Docente: $docente · $creditos créditos'),
                            trailing: IconButton(
                              tooltip: 'Eliminar materia',
                              icon: const Icon(Icons.delete_outline),
                              onPressed: () {
                                unawaited(_eliminarMateria(id));
                              },
                            ),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }
}