import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/activity.dart';
import '../providers/app_state.dart';
import '../screens/activity_form_screen.dart';
import '../theme.dart';
import '../utils.dart';
import 'confirm_dialog.dart';

Color priorityColor(String p) =>
    p == 'Alta' ? AppColors.danger : (p == 'Média' ? AppColors.warning : AppColors.success);

/// Card completo da aba Atividades (com botões Concluir / Editar / Excluir).
class ActivityCard extends StatelessWidget {
  final Activity activity;
  const ActivityCard({super.key, required this.activity});

  @override
  Widget build(BuildContext context) {
    final s = context.read<AppState>();
    final a = activity;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            const CircleAvatar(backgroundColor: Color(0xFFE3F2FD), child: Icon(Icons.description, color: AppColors.primary)),
            const SizedBox(width: 10),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(a.title,
                    style: TextStyle(
                        fontWeight: FontWeight.w700,
                        color: AppColors.dark,
                        decoration: a.done ? TextDecoration.lineThrough : null)),
                Text(s.disciplineName(a.disciplineId), style: const TextStyle(color: AppColors.muted, fontSize: 12)),
              ]),
            ),
          ]),
          const SizedBox(height: 10),
          Row(children: [
            const Icon(Icons.event, size: 16, color: AppColors.primary),
            const SizedBox(width: 4),
            Text(fmtDate(a.dueDate), style: const TextStyle(fontSize: 13)),
            const SizedBox(width: 16),
            const Icon(Icons.schedule, size: 16, color: AppColors.primary),
            const SizedBox(width: 4),
            Text(fmtTime(a.dueDate), style: const TextStyle(fontSize: 13)),
          ]),
          const SizedBox(height: 8),
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Text('Prioridade: ${a.priority}',
                style: TextStyle(color: priorityColor(a.priority), fontWeight: FontWeight.w600, fontSize: 12)),
            Text(a.done ? '• Concluída' : '• Pendente',
                style: TextStyle(color: a.done ? AppColors.success : AppColors.warning, fontWeight: FontWeight.w600, fontSize: 12)),
          ]),
          const SizedBox(height: 10),
          Row(children: [
            Expanded(
              child: FilledButton.icon(
                style: FilledButton.styleFrom(backgroundColor: AppColors.success),
                onPressed: () => s.toggleDone(a),
                icon: Icon(a.done ? Icons.undo : Icons.check, size: 16),
                label: Text(a.done ? 'Reabrir' : 'Concluir', style: const TextStyle(fontSize: 12)),
              ),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: FilledButton.icon(
                style: FilledButton.styleFrom(backgroundColor: AppColors.primary),
                onPressed: () => Navigator.push(context,
                    MaterialPageRoute(builder: (_) => ActivityFormScreen(activity: a))),
                icon: const Icon(Icons.edit, size: 16),
                label: const Text('Editar', style: TextStyle(fontSize: 12)),
              ),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(foregroundColor: AppColors.danger),
                onPressed: () async {
                  if (await confirmDialog(context, 'Excluir atividade', 'Deseja excluir "${a.title}"?')) {
                    s.deleteActivity(a.id);
                  }
                },
                icon: const Icon(Icons.delete_outline, size: 16),
                label: const Text('Excluir', style: TextStyle(fontSize: 12)),
              ),
            ),
          ]),
        ]),
      ),
    );
  }
}
