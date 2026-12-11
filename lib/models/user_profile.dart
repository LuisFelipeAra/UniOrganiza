class UserProfile {
  final int? id; // gerado pelo SQLite
  final String name, email, password, course, period;
  UserProfile({
    this.id,
    required this.name,
    required this.email,
    required this.password,
    required this.course,
    required this.period,
  });
}
