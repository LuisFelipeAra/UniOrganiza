import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_state.dart';
import '../widgets/activity_card.dart';
import '../widgets/page_scaffold.dart';
import '../widgets/primary_button.dart';
import 'activity_form_screen.dart';

class ActivitiesScreen extends StatelessWidget {
  const ActivitiesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    final list = s.sortedActivities;
    return PageScaffold(
      title: 'Atividades',
      subtitle: 'Organize suas tarefas e trabalhos',
      children: [
        PrimaryButton(
          label: 'Nova atividade',
          icon: Icons.note_add_outlined,
          onPressed: () {
            if (s.disciplines.isEmpty) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Cadastre uma disciplina antes de criar atividades.')),
              );
              return;
            }
            Navigator.push(context, MaterialPageRoute(builder: (_) => const ActivityFormScreen()));
          },
        ),
        const SizedBox(height: 14),
        if (list.isEmpty)
          const Card(child: Padding(padding: EdgeInsets.all(20), child: Center(child: Text('Nenhuma atividade cadastrada.')))),
        for (final a in list)
          Padding(padding: const EdgeInsets.only(bottom: 12), child: ActivityCard(activity: a)),
      ],
    );
  }
}
