import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/discipline.dart';
import '../providers/app_state.dart';
import '../theme.dart';
import '../utils.dart';
import '../widgets/primary_button.dart';

class DisciplineFormScreen extends StatefulWidget {
  final Discipline? discipline; // null = nova disciplina
  const DisciplineFormScreen({super.key, this.discipline});
  @override
  State<DisciplineFormScreen> createState() => _DisciplineFormScreenState();
}

class _DisciplineFormScreenState extends State<DisciplineFormScreen> {
  final _form = GlobalKey<FormState>();
  late final TextEditingController _name, _period, _prof;
  late TimeOfDay _start, _end;

  @override
  void initState() {
    super.initState();
    final d = widget.discipline;
    _name = TextEditingController(text: d?.name ?? '');
    _period = TextEditingController(text: d?.period ?? '');
    _prof = TextEditingController(text: d?.professor ?? '');
    _start = d != null ? parseTod(d.start) : const TimeOfDay(hour: 7, minute: 0);
    _end = d != null ? parseTod(d.end) : const TimeOfDay(hour: 9, minute: 0);
  }

  Future<void> _pick(bool isStart) async {
    final t = await showTimePicker(context: context, initialTime: isStart ? _start : _end);
    if (t != null) setState(() => isStart ? _start = t : _end = t);
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final startMin = _start.hour * 60 + _start.minute;
    final endMin = _end.hour * 60 + _end.minute;
    if (endMin <= startMin) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('O horário final deve ser maior que o inicial.')),
      );
      return;
    }
    final d = Discipline(
      id: widget.discipline?.id ?? '',
      name: _name.text.trim(),
      period: _period.text.trim(),
      professor: _prof.text.trim(),
      start: fmtTod(_start),
      end: fmtTod(_end),
    );
    await context.read<AppState>().saveDiscipline(d, isNew: widget.discipline == null);
    if (mounted) Navigator.pop(context);
  }

  String? _required(String? v) => (v == null || v.trim().isEmpty) ? 'Campo obrigatório' : null;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.discipline == null ? 'Nova disciplina' : 'Editar disciplina'),
        backgroundColor: AppColors.background,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _form,
          child: Column(children: [
            TextFormField(controller: _name, validator: _required, decoration: const InputDecoration(labelText: 'Nome da disciplina')),
            const SizedBox(height: 12),
            TextFormField(controller: _period, validator: _required, decoration: const InputDecoration(labelText: 'Período (ex: 5º período)')),
            const SizedBox(height: 12),
            TextFormField(controller: _prof, validator: _required, decoration: const InputDecoration(labelText: 'Professor')),
            const SizedBox(height: 12),
            Row(children: [
              Expanded(child: OutlinedButton.icon(onPressed: () => _pick(true), icon: const Icon(Icons.schedule), label: Text('Início ${fmtTod(_start)}'))),
              const SizedBox(width: 10),
              Expanded(child: OutlinedButton.icon(onPressed: () => _pick(false), icon: const Icon(Icons.schedule), label: Text('Fim ${fmtTod(_end)}'))),
            ]),
            const SizedBox(height: 20),
            PrimaryButton(label: 'Salvar', icon: Icons.save, onPressed: _save),
          ]),
        ),
      ),
    );
  }
}
