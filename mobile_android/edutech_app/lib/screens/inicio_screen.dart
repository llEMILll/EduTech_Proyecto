import 'dart:async';
import 'package:material_ui/material_ui.dart';
import '../db/database_helper.dart';

// Pantalla de inicio: presenta los datos generales del estudiante y un resumen académico.
class InicioScreen extends StatefulWidget {
  final void Function(int indice) onCambiarTab;

  const InicioScreen({super.key, required this.onCambiarTab});

  @override
  State<InicioScreen> createState() => _InicioScreenState();
}

// Mantiene los datos que se muestran en el resumen y permite actualizar la información.
class _InicioScreenState extends State<InicioScreen> {
  Map<String, Object?>? _estudiante;
  int _totalMaterias = 0;
  int _totalCalificaciones = 0;
  double _promedioGeneral = 0.0;
  bool _cargando = true;

  // Al abrir la pantalla, consulta la información necesaria para construir el resumen.
  @override
  void initState() {
    super.initState();
    unawaited(_cargarResumen());
  }

  // Método para cargar el perfil, las materias y las calificaciones, y calcular el promedio general.
  _cargarResumen() async {
    setState(() {
      _cargando = true;
    });

    final est = await DatabaseHelper.instance.obtenerEstudiante();
    final materias = await DatabaseHelper.instance.obtenerMaterias();
    final notas = await DatabaseHelper.instance.obtenerCalificaciones();

    double sumaNotas = 0.0;
    for (final fila in notas) {
      final valorNota = fila['nota'];
      if (valorNota is num) {
        sumaNotas += valorNota.toDouble();
      }
    }

    final double promedio = notas.isNotEmpty ? sumaNotas / notas.length : 0.0;

    if (!mounted) {
      return;
    }
    setState(() {
      _estudiante = est as Map<String, Object?>?;
      _totalMaterias = materias.length as int;
      _totalCalificaciones = notas.length as int;
      _promedioGeneral = promedio;
      _cargando = false;
    });
  }

  // Organiza los datos del estudiante, los indicadores académicos y los accesos a otras secciones.
  @override
  Widget build(BuildContext context) {
    final String nombreEstudiante =
        (_estudiante?['nombre'] as String?) ?? 'Estudiante';
    final String codigoEstudiante =
        (_estudiante?['codigo'] as String?) ?? 'Sin código';
    final String carreraEstudiante =
        (_estudiante?['carrera'] as String?) ?? 'Sin carrera';

    return Scaffold(
      appBar: AppBar(
        title: const Text('EduTech - Inicio'),
        actions: [
          IconButton(
            tooltip: 'Actualizar resumen',
            onPressed: () {
              unawaited(_cargarResumen());
            },
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: _cargando
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          nombreEstudiante,
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(height: 4),
                        Text('Código: $codigoEstudiante'),
                        Text('Carrera: $carreraEstudiante'),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: Card(
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            children: [
                              const Icon(Icons.book),
                              const SizedBox(height: 6),
                              Text(
                                '$_totalMaterias',
                                style: Theme.of(context).textTheme.headlineSmall,
                              ),
                              const Text('Materias'),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Card(
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            children: [
                              const Icon(Icons.grade),
                              const SizedBox(height: 6),
                              Text(
                                '$_totalCalificaciones',
                                style: Theme.of(context).textTheme.headlineSmall,
                              ),
                              const Text('Evaluaciones'),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Card(
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            children: [
                              const Icon(Icons.analytics),
                              const SizedBox(height: 6),
                              Text(
                                _promedioGeneral.toStringAsFixed(2),
                                style: Theme.of(context).textTheme.headlineSmall,
                              ),
                              const Text('Promedio'),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                const Text(
                  'Accesos rápidos',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                ElevatedButton.icon(
                  onPressed: () => widget.onCambiarTab(1),
                  icon: const Icon(Icons.book),
                  label: const Text('Gestionar materias'),
                ),
                const SizedBox(height: 8),
                ElevatedButton.icon(
                  onPressed: () => widget.onCambiarTab(2),
                  icon: const Icon(Icons.grade),
                  label: const Text('Registrar y ver calificaciones'),
                ),
              ],
            ),
    );
  }
}