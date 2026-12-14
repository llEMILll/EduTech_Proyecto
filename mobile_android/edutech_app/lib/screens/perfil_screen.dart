import 'package:material_ui/material_ui.dart';
import '../db/database_helper.dart';

// Pantalla para consultar y editar la información básica del estudiante.
class PerfilScreen extends StatefulWidget {
  const PerfilScreen({super.key});

  @override
  State<PerfilScreen> createState() => _PerfilScreenState();
}

// Mantiene los datos del perfil y controla la carga y el guardado de los cambios.
class _PerfilScreenState extends State<PerfilScreen> {
  final TextEditingController _nombreController = TextEditingController();
  final TextEditingController _carreraController = TextEditingController();

  int? _estudianteId;
  String _codigo = '';
  bool _cargando = true;

  // Consulta el perfil guardado en SQLite cuando se abre la pantalla.
  @override
  void initState() {
    super.initState();
    _cargarPerfil();
  }

  // Libera los controladores de los campos de nombre y carrera.
  @override
  void dispose() {
    _nombreController.dispose();
    _carreraController.dispose();
    super.dispose();
  }

  // Método para recuperar los datos del estudiante y colocarlos en el formulario.
  Future<void> _cargarPerfil() async {
    setState(() {
      _cargando = true;
    });

    final Map<String, dynamic>? est = await DatabaseHelper.instance.obtenerEstudiante();

    if (!mounted) return;
    if (est != null) {
      _estudianteId = est['id'] as int;
      _codigo = est['codigo'] as String;
      _nombreController.text = est['nombre'] as String;
      _carreraController.text = est['carrera'] as String;
    }

    setState(() {
      _cargando = false;
    });
  }

  // Método para validar y guardar los cambios del nombre y la carrera.
  Future<void> _guardarPerfil() async {
    final int? id = _estudianteId;
    final String nombre = _nombreController.text.trim();
    final String carrera = _carreraController.text.trim();

    if (id == null || nombre.isEmpty || carrera.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Nombre y carrera no pueden estar vacíos.')),
      );
      return;
    }

    await DatabaseHelper.instance.actualizarEstudiante(id, nombre, carrera);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Perfil actualizado en SQLite.')),
    );
  }

  // Construye el perfil y adapta la distribución del formulario a la orientación del dispositivo.
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Perfil')),
      body: _cargando
          ? const Center(child: CircularProgressIndicator())
          : OrientationBuilder(
              builder: (BuildContext context, Orientation orientation) {
                final bool esHorizontal = orientation == Orientation.landscape;

                final Widget tarjetaDatos = Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const CircleAvatar(
                          radius: 28,
                          child: Icon(Icons.person, size: 30),
                        ),
                        const SizedBox(height: 10),
                        Text('Código institucional: $_codigo'),
                        Text('Orientación actual: ${esHorizontal ? 'Horizontal' : 'Vertical'}'),
                      ],
                    ),
                  ),
                );

                final Widget formularioEdicion = Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        TextField(
                          controller: _nombreController,
                          decoration: const InputDecoration(
                            labelText: 'Nombre completo',
                            border: OutlineInputBorder(),
                          ),
                        ),
                        const SizedBox(height: 12),
                        TextField(
                          controller: _carreraController,
                          decoration: const InputDecoration(
                            labelText: 'Carrera',
                            border: OutlineInputBorder(),
                          ),
                        ),
                        const SizedBox(height: 14),
                        SizedBox(
                          width: double.infinity,
                          child: FilledButton.icon(
                            onPressed: _guardarPerfil,
                            icon: const Icon(Icons.check),
                            label: const Text('Guardar cambios'),
                          ),
                        ),
                      ],
                    ),
                  ),
                );

                if (esHorizontal) {
                  return Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(flex: 1, child: tarjetaDatos),
                        const SizedBox(width: 16),
                        Expanded(flex: 2, child: SingleChildScrollView(child: formularioEdicion)),
                      ],
                    ),
                  );
                }

                return ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    tarjetaDatos,
                    const SizedBox(height: 12),
                    formularioEdicion,
                  ],
                );
              },
            ),
    );
  }
}