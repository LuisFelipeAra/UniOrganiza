class Discipline {
  final String id, name, period, professor, start, end;
  Discipline({
    required this.id,
    required this.name,
    required this.period,
    required this.professor,
    required this.start,
    required this.end,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'period': period,
        'professor': professor,
        'start': start,
        'end': end,
      };

  factory Discipline.fromMap(Map<String, dynamic> m) => Discipline(
        id: m['id'],
        name: m['name'],
        period: m['period'],
        professor: m['professor'],
        start: m['start'],
        end: m['end'],
      );
}
