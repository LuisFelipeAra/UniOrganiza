class Activity {
  final String id, title, disciplineId, priority, description;
  final DateTime dueDate;
  final bool done;

  Activity({
    required this.id,
    required this.title,
    required this.disciplineId,
    required this.dueDate,
    required this.priority, // Alta, Média ou Baixa
    this.description = '',
    this.done = false,
  });

  Activity copyWith({bool? done}) => Activity(
        id: id,
        title: title,
        disciplineId: disciplineId,
        dueDate: dueDate,
        priority: priority,
        description: description,
        done: done ?? this.done,
      );

  Map<String, dynamic> toMap() => {
        'id': id,
        'title': title,
        'disciplineId': disciplineId,
        'dueDate': dueDate.toIso8601String(),
        'priority': priority,
        'description': description,
        'done': done,
      };

  factory Activity.fromMap(Map<String, dynamic> m) => Activity(
        id: m['id'],
        title: m['title'],
        disciplineId: m['disciplineId'],
        dueDate: DateTime.parse(m['dueDate']),
        priority: m['priority'],
        description: m['description'] ?? '',
        done: m['done'] ?? false,
      );
}
