import 'package:material_ui/material_ui.dart';
import 'screens/inicio_screen.dart';
import 'screens/materias_screen.dart';
import 'screens/calificaciones_screen.dart';
import 'screens/perfil_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const EduTechApp());
}

class EduTechApp extends StatefulWidget {
  const EduTechApp({super.key});

  @override
  State<EduTechApp> createState() => _EduTechAppState();
}

class _EduTechAppState extends State<EduTechApp> with WidgetsBindingObserver {
  int _indiceActual = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    debugPrint('Estado del ciclo de vida EduTech: $state');
  }

  void _irAPantalla(int indice) {
    setState(() {
      _indiceActual = indice;
    });
  }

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