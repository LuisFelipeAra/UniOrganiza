import 'package:flutter/material.dart';
import '../theme.dart';
import 'app_logo.dart';

/// Estrutura comum das abas: logo + título + subtítulo + conteúdo.
class PageScaffold extends StatelessWidget {
  final String title, subtitle;
  final List<Widget> children;
  const PageScaffold({super.key, required this.title, required this.subtitle, required this.children});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          const Center(child: AppLogo()),
          const SizedBox(height: 12),
          Text(title, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w800, color: AppColors.dark)),
          Text(subtitle, style: const TextStyle(color: AppColors.muted)),
          const SizedBox(height: 16),
          ...children,
        ],
      ),
    );
  }
}
