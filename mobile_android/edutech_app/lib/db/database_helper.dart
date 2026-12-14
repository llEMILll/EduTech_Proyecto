
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

// Establece la conexión con SQLite y las operaciones de estudiantes, materias y calificaciones.
class DatabaseHelper {
  // Mantiene una única instancia del ayudante de base de datos para toda la aplicación.
  static final instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  // Devuelve la conexión existente o la crea la primera vez que se necesita.
  get database async {
    if (_database != null) {
      return _database!;
    }
    _database = await _initDB('edutech_local.db');
    return _database!;
  }

  // Obtiene la ruta local y abre el archivo SQLite indicado.
  _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
    );
  }

  // Crea las tablas principales y carga registros iniciales para probar la aplicación.
  _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE estudiante (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nombre TEXT NOT NULL,
        codigo TEXT NOT NULL,
        carrera TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE materia (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nombre TEXT NOT NULL,
        docente TEXT NOT NULL,
        creditos INTEGER NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE calificacion_local (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        materia_id INTEGER NOT NULL,
        evaluacion TEXT NOT NULL,
        nota REAL NOT NULL,
        FOREIGN KEY (materia_id) REFERENCES materia (id) ON DELETE CASCADE
      )
    ''');

    await db.insert('estudiante', {
      'nombre': 'Emil Willian Iza Chicaiza',
      'codigo': 'EST-2026-01',
      'carrera': 'Ingeniería en Ciencias de la Computación',
    });

    final mat1 = await db.insert('materia', {
      'nombre': 'Desarrollo Móvil',
      'docente': 'Ing. José Torres',
      'creditos': 4,
    });
    final mat2 = await db.insert('materia', {
      'nombre': 'Bases de Datos',
      'docente': 'Docente UTE',
      'creditos': 4,
    });

    await db.insert('calificacion_local', {
      'materia_id': mat1,
      'evaluacion': 'Parcial 1',
      'nota': 18.5,
    });
    await db.insert('calificacion_local', {
      'materia_id': mat2,
      'evaluacion': 'Práctica SQLite',
      'nota': 19.0,
    });
  }

  // Método para consultar los datos del estudiante registrado.
  obtenerEstudiante() async {
    final Database db = await instance.database;
    final rows = await db.query('estudiante', limit: 1);
    return rows.isNotEmpty ? rows.first : null;
  }

  // Método para actualizar el nombre y la carrera del estudiante seleccionado.
  actualizarEstudiante(int id, String nombre, String carrera) async {
    final Database db = await instance.database;
    return db.update(
      'estudiante',
      {'nombre': nombre, 'carrera': carrera},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Método para registrar una materia con su docente y cantidad de créditos.
  insertarMateria(String nombre, String docente, int creditos) async {
    final Database db = await instance.database;
    return db.insert('materia', {
      'nombre': nombre,
      'docente': docente,
      'creditos': creditos,
    });
  }

  // Método para listar las materias, mostrando primero las registradas más recientemente.
  obtenerMaterias() async {
    final Database db = await instance.database;
    return db.query('materia', orderBy: 'id DESC');
  }

  // Método para eliminar una materia por su identificador.
  eliminarMateria(int id) async {
    final Database db = await instance.database;
    return db.delete('materia', where: 'id = ?', whereArgs: [id]);
  }

  // Método para guardar una calificación relacionada con una materia.
  insertarCalificacion(
    int materiaId,
    String evaluacion,
    double nota,
  ) async {
    final Database db = await instance.database;
    return db.insert('calificacion_local', {
      'materia_id': materiaId,
      'evaluacion': evaluacion,
      'nota': nota,
    });
  }

  // Método para listar calificaciones junto con el nombre de su materia.
  // Si se recibe un identificador, limita la consulta a esa materia; de lo contrario, muestra todas.
  obtenerCalificaciones({int? materiaId}) async {
    final Database db = await instance.database;
    if (materiaId != null) {
      return db.rawQuery('''
        SELECT c.id, c.materia_id, c.evaluacion, c.nota, m.nombre AS materia_nombre
        FROM calificacion_local c
        INNER JOIN materia m ON c.materia_id = m.id
        WHERE c.materia_id = ?
        ORDER BY c.id DESC
      ''', [materiaId]);
    }
    return db.rawQuery('''
      SELECT c.id, c.materia_id, c.evaluacion, c.nota, m.nombre AS materia_nombre
      FROM calificacion_local c
      INNER JOIN materia m ON c.materia_id = m.id
      ORDER BY c.id DESC
    ''');
  }

  // Método para modificar el nombre de la evaluación y su nota.
  actualizarCalificacion(int id, String evaluacion, double nota) async {
    final Database db = await instance.database;
    return db.update(
      'calificacion_local',
      {'evaluacion': evaluacion, 'nota': nota},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Método para eliminar una calificación por su identificador.
  eliminarCalificacion(int id) async {
    final Database db = await instance.database;
    return db.delete('calificacion_local', where: 'id = ?', whereArgs: [id]);
  }
}