import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_state.dart';
import '../theme.dart';
import '../widgets/confirm_dialog.dart';
import '../widgets/page_scaffold.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    final u = s.user;
    return PageScaffold(
      title: 'Meu Perfil',
      subtitle: 'Gerencie suas informações',
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                const CircleAvatar(radius: 26, backgroundColor: Color(0xFFE3F2FD), child: Icon(Icons.person_outline, color: AppColors.primary)),
                const SizedBox(width: 12),
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(u?.name ?? '', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AppColors.dark)),
                  Text(u?.email ?? '', style: const TextStyle(fontSize: 12, color: AppColors.muted)),
                ]),
              ]),
              const SizedBox(height: 14),
              _info(Icons.person_outline, 'Nome', u?.name ?? ''),
              _info(Icons.mail_outline, 'E-mail', u?.email ?? ''),
              _info(Icons.school_outlined, 'Curso', u?.course ?? ''),
              _info(Icons.timeline, 'Período', u?.period ?? ''),
            ]),
          ),
        ),
        const SizedBox(height: 14),
        FilledButton.icon(
          style: FilledButton.styleFrom(
            backgroundColor: const Color(0xFFFCE4E4),
            foregroundColor: AppColors.danger,
            minimumSize: const Size.fromHeight(46),
          ),
          onPressed: () async {
            if (await confirmDialog(context, 'Sair da conta', 'Deseja realmente sair?')) {
              if (context.mounted) context.read<AppState>().logout();
            }
          },
          icon: const Icon(Icons.logout, size: 18),
          label: const Text('Sair da conta'),
        ),
      ],
    );
  }

  Widget _info(IconData icon, String label, String value) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(children: [
          Icon(icon, size: 18, color: AppColors.primary),
          const SizedBox(width: 10),
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(label, style: const TextStyle(fontSize: 11, color: AppColors.muted)),
            Text(value, style: const TextStyle(fontWeight: FontWeight.w600)),
          ]),
        ]),
      );
}
