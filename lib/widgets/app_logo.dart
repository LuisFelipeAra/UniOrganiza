import 'package:flutter/material.dart';
import '../theme.dart';

/// Logo desenhada com ícones. Para usar a imagem real, coloque o arquivo em
/// assets/logo.png e troque o conteúdo por Image.asset('assets/logo.png').
class AppLogo extends StatelessWidget {
  final bool big;
  final bool tagline;
  const AppLogo({super.key, this.big = false, this.tagline = false});

  @override
  Widget build(BuildContext context) {
    final s = big ? 64.0 : 38.0;
    return Column(mainAxisSize: MainAxisSize.min, children: [
      Icon(Icons.school, size: s * 0.7, color: AppColors.primary),
      Icon(Icons.event_available, size: s, color: const Color(0xFF1F5FBF)),
      Text.rich(
        TextSpan(children: [
          TextSpan(text: 'Uni', style: TextStyle(color: AppColors.dark, fontWeight: FontWeight.w800, fontSize: big ? 30 : 18)),
          TextSpan(text: 'Organiza', style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.w800, fontSize: big ? 30 : 18)),
        ]),
      ),
      if (tagline)
        const Padding(
          padding: EdgeInsets.only(top: 4),
          child: Text('Organize sua vida acadêmica', style: TextStyle(color: AppColors.muted)),
        ),
    ]);
  }
}
