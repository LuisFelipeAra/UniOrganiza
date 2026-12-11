import 'package:flutter/foundation.dart';
import '../models/activity.dart';
import '../models/discipline.dart';
import '../models/user_profile.dart';
import '../services/database_service.dart';
import '../services/password_service.dart';
import '../utils.dart';

/// Estado global do app. Toda gravação vai para o SQLite e depois
/// as listas são recarregadas do banco, para a tela sempre mostrar o que está salvo.
class AppState extends ChangeNotifier {
  final _db = DatabaseService.instance;

  UserProfile? user;
  bool loggedIn = false;
  List<Discipline> disciplines = [];
  List<Activity> activities = [];

  Future<void> load() async {
    await _db.init();
    final id = await _db.getSessionUserId();
    if (id != null) {
      user = await _db.getUserById(id);
      loggedIn = user != null;
      if (loggedIn) await _reload();
    }
  }

  Future<void> _reload() async {
    disciplines = await _db.listDisciplines(user!.id!);
    activities = await _db.listActivities(user!.id!);
    notifyListeners();
  }

  String _newId() => DateTime.now().microsecondsSinceEpoch.toString();

  // ---------- Autenticação ----------
  Future<String?> register({
    required String name,
    required String email,
    required String password,
    required String course,
    required String period,
  }) async {
    if (name.trim().isEmpty || course.trim().isEmpty || period.trim().isEmpty) {
      return 'Preencha todos os campos.';
    }
    if (!emailRegex.hasMatch(email.trim())) return 'E-mail inválido.';
    if (password.length < 6) return 'A senha deve ter pelo menos 6 caracteres.';

    final mail = email.trim().toLowerCase();
    if (await _db.getUserByEmail(mail) != null) {
      return 'Já existe uma conta com esse e-mail.';
    }
    final id = await _db.insertUser(UserProfile(
      name: name.trim(),
      email: mail,
      password: PasswordService.hash(password),
      course: course.trim(),
      period: period.trim(),
    ));
    user = await _db.getUserById(id);
    await _db.setSessionUserId(id);
    loggedIn = true;
    await _reload();
    return null;
  }

  Future<String?> login(String email, String password) async {
    final u = await _db.getUserByEmail(email.trim().toLowerCase());
    if (u == null || !PasswordService.verify(password, u.password)) return 'E-mail ou senha incorretos.';
    user = u;
    loggedIn = true;
    await _db.setSessionUserId(u.id);
    await _reload();
    return null;
  }

  Future<void> logout() async {
    await _db.setSessionUserId(null);
    user = null;
    loggedIn = false;
    disciplines = [];
    activities = [];
    notifyListeners();
  }

  // ---------- Disciplinas ----------
  Future<void> saveDiscipline(Discipline d, {bool isNew = false}) async {
    if (isNew) {
      await _db.insertDiscipline(
        Discipline(
          id: _newId(), name: d.name, period: d.period,
          professor: d.professor, start: d.start, end: d.end,
        ),
        user!.id!,
      );
    } else {
      await _db.updateDiscipline(d);
    }
    await _reload();
  }

  Future<void> deleteDiscipline(String id) async {
    await _db.deleteDiscipline(id); // cascata apaga as atividades
    await _reload();
  }

  String disciplineName(String id) {
    final i = disciplines.indexWhere((d) => d.id == id);
    return i >= 0 ? disciplines[i].name : 'Disciplina removida';
  }

  // ---------- Atividades ----------
  Future<void> saveActivity(Activity a, {bool isNew = false}) async {
    if (isNew) {
      await _db.insertActivity(Activity(
        id: _newId(), title: a.title, disciplineId: a.disciplineId,
        dueDate: a.dueDate, priority: a.priority, description: a.description,
      ));
    } else {
      await _db.updateActivity(a);
    }
    await _reload();
  }

  Future<void> toggleDone(Activity a) async {
    await _db.updateActivity(a.copyWith(done: !a.done));
    await _reload();
  }

  Future<void> deleteActivity(String id) async {
    await _db.deleteActivity(id);
    await _reload();
  }

  List<Activity> get sortedActivities =>
      [...activities]..sort((a, b) => a.dueDate.compareTo(b.dueDate));
  List<Activity> get pending => sortedActivities.where((a) => !a.done).toList();
  int get doneCount => activities.where((a) => a.done).length;

  List<Activity> activitiesOn(DateTime day) =>
      sortedActivities.where((a) => sameDay(a.dueDate, day)).toList();
}
