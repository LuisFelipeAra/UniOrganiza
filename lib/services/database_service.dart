import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import '../models/activity.dart';
import '../models/discipline.dart';
import '../models/user_profile.dart';

/// Acesso ao banco SQLite 
/// Tabelas: users 1—N disciplines 1—N activities (com exclusão em cascata).
class DatabaseService {
  DatabaseService._();
  static final DatabaseService instance = DatabaseService._();

  late Database _db;

  Future<void> init() async {
    final path = join(await getDatabasesPath(), 'uniorganiza.db');
    _db = await openDatabase(
      path,
      version: 1,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON'); // liga as chaves estrangeiras
      },
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE users(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT NOT NULL,
            email TEXT NOT NULL UNIQUE,
            password TEXT NOT NULL,
            course TEXT NOT NULL,
            period TEXT NOT NULL
          )''');
        await db.execute('''
          CREATE TABLE disciplines(
            id TEXT PRIMARY KEY,
            user_id INTEGER NOT NULL,
            name TEXT NOT NULL,
            period TEXT NOT NULL,
            professor TEXT NOT NULL,
            start_time TEXT NOT NULL,
            end_time TEXT NOT NULL,
            FOREIGN KEY(user_id) REFERENCES users(id) ON DELETE CASCADE
          )''');
        await db.execute('''
          CREATE TABLE activities(
            id TEXT PRIMARY KEY,
            discipline_id TEXT NOT NULL,
            title TEXT NOT NULL,
            description TEXT NOT NULL DEFAULT '',
            due_date TEXT NOT NULL,
            priority TEXT NOT NULL,
            done INTEGER NOT NULL DEFAULT 0,
            FOREIGN KEY(discipline_id) REFERENCES disciplines(id) ON DELETE CASCADE
          )''');
        await db.execute('CREATE INDEX idx_disciplines_user ON disciplines(user_id)');
        await db.execute('CREATE INDEX idx_activities_discipline ON activities(discipline_id)');
        await db.execute('CREATE TABLE settings(key TEXT PRIMARY KEY, value TEXT)');
      },
    );
  }

  // ---------- Usuários e sessão ----------
  UserProfile _user(Map<String, Object?> r) => UserProfile(
        id: r['id'] as int,
        name: r['name'] as String,
        email: r['email'] as String,
        password: r['password'] as String,
        course: r['course'] as String,
        period: r['period'] as String,
      );

  Future<int> insertUser(UserProfile u) => _db.insert('users', {
        'name': u.name,
        'email': u.email,
        'password': u.password,
        'course': u.course,
        'period': u.period,
      });

  Future<UserProfile?> getUserByEmail(String email) async {
    final r = await _db.query('users', where: 'email = ?', whereArgs: [email]);
    return r.isEmpty ? null : _user(r.first);
  }

  Future<UserProfile?> getUserById(int id) async {
    final r = await _db.query('users', where: 'id = ?', whereArgs: [id]);
    return r.isEmpty ? null : _user(r.first);
  }

  Future<int?> getSessionUserId() async {
    final r = await _db.query('settings', where: 'key = ?', whereArgs: ['session_user']);
    return r.isEmpty ? null : int.tryParse(r.first['value'] as String);
  }

  Future<void> setSessionUserId(int? id) async {
    if (id == null) {
      await _db.delete('settings', where: 'key = ?', whereArgs: ['session_user']);
    } else {
      await _db.insert('settings', {'key': 'session_user', 'value': '$id'},
          conflictAlgorithm: ConflictAlgorithm.replace);
    }
  }

  // ---------- Disciplinas ----------
  Map<String, Object?> _disciplineMap(Discipline d, [int? userId]) => {
        'id': d.id,
        if (userId != null) 'user_id': userId,
        'name': d.name,
        'period': d.period,
        'professor': d.professor,
        'start_time': d.start,
        'end_time': d.end,
      };

  Future<List<Discipline>> listDisciplines(int userId) async {
    final rows = await _db.query('disciplines', where: 'user_id = ?', whereArgs: [userId], orderBy: 'start_time');
    return rows
        .map((r) => Discipline(
              id: r['id'] as String,
              name: r['name'] as String,
              period: r['period'] as String,
              professor: r['professor'] as String,
              start: r['start_time'] as String,
              end: r['end_time'] as String,
            ))
        .toList();
  }

  Future<void> insertDiscipline(Discipline d, int userId) =>
      _db.insert('disciplines', _disciplineMap(d, userId));

  Future<void> updateDiscipline(Discipline d) =>
      _db.update('disciplines', _disciplineMap(d), where: 'id = ?', whereArgs: [d.id]);

  /// As atividades da disciplina somem junto (ON DELETE CASCADE).
  Future<void> deleteDiscipline(String id) =>
      _db.delete('disciplines', where: 'id = ?', whereArgs: [id]);

  // ---------- Atividades ----------
  Map<String, Object?> _activityMap(Activity a) => {
        'id': a.id,
        'discipline_id': a.disciplineId,
        'title': a.title,
        'description': a.description,
        'due_date': a.dueDate.toIso8601String(),
        'priority': a.priority,
        'done': a.done ? 1 : 0,
      };

  Future<List<Activity>> listActivities(int userId) async {
    final rows = await _db.rawQuery(
      'SELECT a.* FROM activities a '
      'JOIN disciplines d ON d.id = a.discipline_id '
      'WHERE d.user_id = ?',
      [userId],
    );
    return rows
        .map((r) => Activity(
              id: r['id'] as String,
              title: r['title'] as String,
              disciplineId: r['discipline_id'] as String,
              dueDate: DateTime.parse(r['due_date'] as String),
              priority: r['priority'] as String,
              description: r['description'] as String,
              done: (r['done'] as int) == 1,
            ))
        .toList();
  }

  Future<void> insertActivity(Activity a) => _db.insert('activities', _activityMap(a));

  Future<void> updateActivity(Activity a) =>
      _db.update('activities', _activityMap(a), where: 'id = ?', whereArgs: [a.id]);

  Future<void> deleteActivity(String id) =>
      _db.delete('activities', where: 'id = ?', whereArgs: [id]);
}
