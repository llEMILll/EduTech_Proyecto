import 'dart:async';
import 'package:material_ui/material_ui.dart';
import '../db/database_helper.dart';

// Pantalla para registrar, consultar y eliminar las calificaciones de cada materia.
class CalificacionesScreen extends StatefulWidget {
  const CalificacionesScreen({super.key});

  @override
  State<CalificacionesScreen> createState() => _CalificacionesScreenState();
}

// Administra la materia seleccionada, los campos de evaluación y la lista de notas.
class _CalificacionesScreenState extends State<CalificacionesScreen> {
  final TextEditingController _evaluacionController = TextEditingController();
  final TextEditingController _notaController = TextEditingController();

  var _materias = [];
  var _calificaciones = [];
  int? _materiaSeleccionadaId;
  bool _cargando = true;

  // Carga las materias y calificaciones al abrir la pantalla.
  @override
  void initState() {
    super.initState();
    unawaited(_cargarDatos());
  }

  // Libera los controladores utilizados en los campos de evaluación y nota.
  @override
  void dispose() {
    _evaluacionController.dispose();
    _notaController.dispose();
    super.dispose();
  }

  // Método para consultar materias y calificaciones, y conservar una selección válida de materia.
  _cargarDatos() async {
    setState(() {
      _cargando = true;
    });

    final materias = await DatabaseHelper.instance.obtenerMaterias() as List;
    final notas = await DatabaseHelper.instance.obtenerCalificaciones() as List;

    int? idSeleccionado = _materiaSeleccionadaId;
    final bool existeSeleccion = materias.any(
      (m) => (m['id'] as int) == idSeleccionado,
    );
    if (!existeSeleccion) {
      idSeleccionado =
          materias.isNotEmpty ? (materias.first['id'] as int) : null;
    }

    if (!mounted) {
      return;
    }
    setState(() {
      _materias = materias;
      _calificaciones = notas;
      _materiaSeleccionadaId = idSeleccionado;
      _cargando = false;
    });
  }

  // Método para validar y registrar una nota asociada a la materia seleccionada.
  _guardarCalificacion() async {
    final int? materiaId = _materiaSeleccionadaId;
    final String evaluacion = _evaluacionController.text.trim();
    final double? nota =
        double.tryParse(_notaController.text.trim().replaceAll(',', '.'));

    if (materiaId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Primero registra al menos una materia en la pestaña Materias.',
          ),
        ),
      );
      return;
    }

    if (evaluacion.isEmpty || nota == null || nota < 0 || nota > 20) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Ingresa una evaluación válida y una nota entre 0 y 20.'),
        ),
      );
      return;
    }

    await DatabaseHelper.instance.insertarCalificacion(
      materiaId,
      evaluacion,
      nota,
    );
    _evaluacionController.clear();
    _notaController.clear();

    await _cargarDatos();
  }

  // Método para eliminar una calificación y actualizar la información visible.
  _eliminarCalificacion(int id) async {
    await DatabaseHelper.instance.eliminarCalificacion(id);
    await _cargarDatos();
  }

  // Muestra el formulario para registrar notas y el listado de evaluaciones guardadas.
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Calificaciones')),
      body: _cargando
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        children: [
                          DropdownButtonFormField(
                            initialValue: _materiaSeleccionadaId,
                            decoration: const InputDecoration(
                              labelText: 'Materia',
                              border: OutlineInputBorder(),
                            ),
                            items: _materias.map(
                              (materia) {
                                final int id = materia['id'] as int;
                                final String nombre = materia['nombre'] as String;
                                return DropdownMenuItem(
                                  value: id,
                                  child: Text(nombre),
                                );
                              },
                            ).toList(),
                            onChanged: (nuevoId) {
                              setState(() {
                                _materiaSeleccionadaId = nuevoId;
                              });
                            },
                          ),
                          const SizedBox(height: 8),
                          TextField(
                            controller: _evaluacionController,
                            decoration: const InputDecoration(
                              labelText: 'Evaluación (ej. Examen Final)',
                              border: OutlineInputBorder(),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Expanded(
                                child: TextField(
                                  controller: _notaController,
                                  keyboardType:
                                      const TextInputType.numberWithOptions(
                                    decimal: true,
                                  ),
                                  decoration: const InputDecoration(
                                    labelText: 'Nota (0 - 20)',
                                    border: OutlineInputBorder(),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              FilledButton.icon(
                                onPressed: () {
                                  unawaited(_guardarCalificacion());
                                },
                                icon: const Icon(Icons.save),
                                label: const Text('Registrar'),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: _calificaciones.isEmpty
                      ? const Center(
                          child: Text('No hay calificaciones registradas.'),
                        )
                      : ListView.builder(
                          itemCount: _calificaciones.length,
                          itemBuilder: (BuildContext context, int index) {
                            final item = _calificaciones[index];
                            final int id = item['id'] as int;
                            final String materiaNombre =
                                item['materia_nombre'] as String;
                            final String evaluacion =
                                item['evaluacion'] as String;
                            final double nota = (item['nota'] as num).toDouble();

                            return ListTile(
                              leading: const Icon(Icons.grade_outlined),
                              title: Text('$evaluacion · $materiaNombre'),
                              subtitle:
                                  Text('Calificación: ${nota.toStringAsFixed(2)}'),
                              trailing: IconButton(
                                tooltip: 'Eliminar calificación',
                                icon: const Icon(Icons.delete_outline),
                                onPressed: () {
                                  unawaited(_eliminarCalificacion(id));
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