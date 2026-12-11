import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_state.dart';
import '../theme.dart';
import '../utils.dart';
import '../widgets/page_scaffold.dart';
import 'activity_form_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    final first = (s.user?.name ?? '').split(' ').first;
    final next = s.pending.take(5).toList();

    return PageScaffold(
      title: 'Olá, $first!',
      subtitle: 'Bem-vindo ao UniOrganiza!',
      children: [
        const Text('Resumo acadêmico', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.dark)),
        const SizedBox(height: 10),
        Row(children: [
          Expanded(child: _SummaryCard(icon: Icons.schedule, color: AppColors.warning, label: 'Pendentes', value: s.pending.length)),
          const SizedBox(width: 12),
          Expanded(child: _SummaryCard(icon: Icons.check_circle_outline, color: AppColors.success, label: 'Concluídas', value: s.doneCount)),
        ]),
        const SizedBox(height: 20),
        const Text('Próximas atividades', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.dark)),
        const SizedBox(height: 10),
        if (next.isEmpty)
          const Card(child: Padding(padding: EdgeInsets.all(20), child: Center(child: Text('Nenhuma atividade pendente 🎉'))))
        else
          for (final a in next)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Card(
                child: ListTile(
                  leading: const CircleAvatar(backgroundColor: Color(0xFFE3F2FD), child: Icon(Icons.description, color: AppColors.primary)),
                  title: Text(a.title, style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.dark)),
                  subtitle: Text('${s.disciplineName(a.disciplineId)}\n${fmtDate(a.dueDate)} às ${fmtTime(a.dueDate)}'),
                  isThreeLine: true,
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ActivityFormScreen(activity: a))),
                ),
              ),
            ),
      ],
    );
  }
}

class _SummaryCard extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String label;
  final int value;
  const _SummaryCard({required this.icon, required this.color, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(children: [
          CircleAvatar(backgroundColor: color.withAlpha(40), child: Icon(icon, color: color)),
          const SizedBox(width: 10),
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(label, style: const TextStyle(fontSize: 12, color: AppColors.muted)),
            Text('$value', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: AppColors.dark)),
            const Text('atividades', style: TextStyle(fontSize: 11, color: AppColors.muted)),
          ]),
        ]),
      ),
    );
  }
}
