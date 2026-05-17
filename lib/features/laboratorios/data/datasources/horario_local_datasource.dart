import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/horario_model.dart';
//en el contrato local PROMETE guardar, leer y saber si tiene cache
abstract class HorarioLocalDataSource {
  Future<void> guardarHorarios(int labId, List<HorarioModel> horarios);
  Future<List<HorarioModel>> getHorariosByLab(int labId);
  Future<bool> tieneCache(int labId);
}
//Implementamos todo lo que prometimos en el contrato
class HorarioLocalDataSourceImpl implements HorarioLocalDataSource {
  static Database? _db; //_dbes la variable que guardara la bd local y se comparate en la app con el dispositivo, y ? es que puede estar vacia

  Future<Database> get database async {
    if (_db != null) return _db!;
    _db = await _initDb();
    return _db!;
  }

  Future<Database> _initDb() async {//_initDb es la funcion que inicializa la bd local y en donde se puede guardar archivos y crea un archivo llamado horarios.db
    final path = join(await getDatabasesPath(), 'horarios.db');

    //Abre el archivo y si no existe lo crea
    return await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {

        //ejecuta el codigo sql para crear la tabla llamada horarios con sus respectivas columnas donde metera los datos necesarios
        await db.execute('''
          CREATE TABLE horarios (
            id INTEGER PRIMARY KEY,
            lab_id INTEGER NOT NULL,
            materia TEXT NOT NULL,
            dia_semana TEXT NOT NULL,
            hora_inicio TEXT NOT NULL,
            hora_fin TEXT NOT NULL,
            maestro TEXT NOT NULL,
            grupo_id TEXT NOT NULL
          )
        ''');
      },
    );
  }

  //abre la bd y crea un batch para guardar las operaciones y luego las ejecuta para que la app no se trabe
  @override
  Future<void> guardarHorarios(int labId, List<HorarioModel> horarios) async {
    final db = await database;
    final batch = db.batch();

    // Borra los anteriores de ese lab y guarda los nuevos para que no se duplique la información si el horario cambió en la escuela.
    batch.delete('horarios', where: 'lab_id = ?', whereArgs: [labId]);

    //recorre la lista de los horarios nuevos que llegaron de la API y los guarda en la bd en el batch
    for (final h in horarios) {
      batch.insert('horarios', {
        'id': h.id,
        'lab_id': labId,
        'materia': h.materia,
        'dia_semana': h.diaSemana,
        'hora_inicio': h.horaInicio,
        'hora_fin': h.horaFin,
        'maestro': h.maestro,
        'grupo_id': h.grupoId,
      });
    }
// ejecuta el batch para que se guarden los cambios en la bd
    await batch.commit(noResult: true);
  }
//hacer una consulta a la tabla horarios, buscando unicamente lab_id y ordenando por dia_semana y hora_inicio
  @override
  Future<List<HorarioModel>> getHorariosByLab(int labId) async {
    final db = await database;
    final maps = await db.query(
      'horarios',
      where: 'lab_id = ?',
      whereArgs: [labId],
      orderBy: 'dia_semana, hora_inicio',
    );

    //transforma las filas de la bd en objetos HorarioModel y las devuelve en una lista
    return maps
        .map((m) => HorarioModel(
      id: m['id'] as int,
      materia: m['materia'] as String,
      diaSemana: m['dia_semana'] as String,
      horaInicio: m['hora_inicio'] as String,
      horaFin: m['hora_fin'] as String,
      maestro: m['maestro'] as String,
      grupoId: m['grupo_id'] as String,
    ))
        .toList();
  }

  //Busca si hay registros del lab en la bd local
  //Si la lista no está vacía (isNotEmpty), regresa true (sí tenemos copia guardada), de lo contrario regresa false.
  @override
  Future<bool> tieneCache(int labId) async {
    final db = await database;
    final result = await db.query(
      'horarios',
      where: 'lab_id = ?',
      whereArgs: [labId],
      limit: 1,//limit para no gastar recursos
    );
    return result.isNotEmpty;
  }
}