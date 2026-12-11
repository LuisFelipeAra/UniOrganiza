import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/discipline.dart';
import '../providers/app_state.dart';
import '../theme.dart';
import '../widgets/confirm_dialog.dart';
import '../widgets/page_scaffold.dart';
import '../widgets/primary_button.dart';
import 'discipline_form_screen.dart';

class DisciplinesScreen extends StatelessWidget {
  const DisciplinesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    return PageScaffold(
      title: 'Disciplinas',
      subtitle: 'Organize suas disciplinas acadêmicas',
      children: [
        PrimaryButton(
          label: 'Adicionar disciplina',
          icon: Icons.school_outlined,
          onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const DisciplineFormScreen())),
        ),
        const SizedBox(height: 14),
        if (s.disciplines.isEmpty)
          const Card(child: Padding(padding: EdgeInsets.all(20), child: Center(child: Text('Nenhuma disciplina cadastrada.')))),
        for (final d in s.disciplines)
          Padding(padding: const EdgeInsets.only(bottom: 12), child: _DisciplineCard(d: d)),
      ],
    );
  }
}

class _DisciplineCard extends StatelessWidget {
  final Discipline d;
  const _DisciplineCard({required this.d});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            const CircleAvatar(backgroundColor: Color(0xFFE3F2FD), child: Icon(Icons.school_outlined, color: AppColors.primary)),
            const SizedBox(width: 10),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(d.name, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AppColors.dark)),
                Text(d.period, style: const TextStyle(fontSize: 12, color: AppColors.muted)),
              ]),
            ),
          ]),
          const SizedBox(height: 10),
          Row(children: [
            const Icon(Icons.person_outline, size: 18, color: AppColors.primary),
            const SizedBox(width: 6),
            Text(d.professor),
          ]),
          const SizedBox(height: 6),
          Row(children: [
            const Icon(Icons.schedule, size: 18, color: AppColors.primary),
            const SizedBox(width: 6),
            Text('${d.start} - ${d.end}'),
          ]),
          const SizedBox(height: 10),
          Row(children: [
            Expanded(
              child: FilledButton.icon(
                style: FilledButton.styleFrom(backgroundColor: AppColors.primary),
                onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => DisciplineFormScreen(discipline: d))),
                icon: const Icon(Icons.edit, size: 16),
                label: const Text('Editar'),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(foregroundColor: AppColors.danger),
                onPressed: () async {
                  if (await confirmDialog(context, 'Excluir disciplina',
                      'Excluir "${d.name}" também apaga as atividades ligadas a ela. Continuar?')) {
                    if (context.mounted) context.read<AppState>().deleteDiscipline(d.id);
                  }
                },
                icon: const Icon(Icons.delete_outline, size: 16),
                label: const Text('Excluir'),
              ),
            ),
          ]),
        ]),
      ),
    );
  }
}
