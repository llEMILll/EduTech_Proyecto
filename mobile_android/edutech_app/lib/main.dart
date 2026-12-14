import 'package:material_ui/material_ui.dart';
import 'screens/inicio_screen.dart';
import 'screens/materias_screen.dart';
import 'screens/calificaciones_screen.dart';
import 'screens/perfil_screen.dart';

// Inicializamos Flutter y carga la aplicación principal.
void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const EduTechApp());
}

// Widget principal que mantiene la navegación entre las secciones de EduTech.
class EduTechApp extends StatefulWidget {
  const EduTechApp({super.key});

  @override
  State<EduTechApp> createState() => _EduTechAppState();
}

// Controla la pestaña seleccionada y escucha los cambios del ciclo de vida de la aplicación.
class _EduTechAppState extends State<EduTechApp> with WidgetsBindingObserver {
  int _indiceActual = 0;

  // Registra esta clase como observadora del ciclo de vida al iniciar la aplicación.
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  // Retira el observador cuando se destruye el widget.
  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  // Recibe los cambios de estado de la aplicación y los muestra en la consola de depuración.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    debugPrint('Estado del ciclo de vida EduTech: $state');
  }

  // Cambia la sección visible según el índice seleccionado en la barra de navegación.
  void _irAPantalla(int indice) {
    setState(() {
      _indiceActual = indice;
    });
  }

  // Construye la aplicación, define sus cuatro pantallas y configura la navegación inferior.
  @override
  Widget build(BuildContext context) {
    final pantallas = [
      InicioScreen(onCambiarTab: _irAPantalla),
      const MateriasScreen(),
      const CalificacionesScreen(),
      const PerfilScreen(),
    ];

    return MaterialApp(
      title: 'EduTech',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
        useMaterial3: true,
      ),
      home: Scaffold(
        body: pantallas[_indiceActual],
        bottomNavigationBar: NavigationBar(
          selectedIndex: _indiceActual,
          onDestinationSelected: _irAPantalla,
          destinations: const [
            NavigationDestination(icon: Icon(Icons.home), label: 'Inicio'),
            NavigationDestination(icon: Icon(Icons.book), label: 'Materias'),
            NavigationDestination(icon: Icon(Icons.grade), label: 'Notas'),
            NavigationDestination(icon: Icon(Icons.person), label: 'Perfil'),
          ],
        ),
      ),
    );
  }
}