import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/activity.dart';
import '../providers/app_state.dart';
import '../theme.dart';
import '../utils.dart';
import '../widgets/primary_button.dart';

class ActivityFormScreen extends StatefulWidget {
  final Activity? activity; // null = nova atividade
  const ActivityFormScreen({super.key, this.activity});
  @override
  State<ActivityFormScreen> createState() => _ActivityFormScreenState();
}

class _ActivityFormScreenState extends State<ActivityFormScreen> {
  final _form = GlobalKey<FormState>();
  late final TextEditingController _title, _desc;
  String? _disciplineId;
  late DateTime _date;
  late TimeOfDay _time;
  String _priority = 'Média';

  @override
  void initState() {
    super.initState();
    final a = widget.activity;
    _title = TextEditingController(text: a?.title ?? '');
    _desc = TextEditingController(text: a?.description ?? '');
    _disciplineId = a?.disciplineId;
    _date = a?.dueDate ?? DateTime.now();
    _time = a != null ? TimeOfDay.fromDateTime(a.dueDate) : const TimeOfDay(hour: 23, minute: 59);
    _priority = a?.priority ?? 'Média';
  }

  Future<void> _pickDate() async {
    final d = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (d != null) setState(() => _date = d);
  }

  Future<void> _pickTime() async {
    final t = await showTimePicker(context: context, initialTime: _time);
    if (t != null) setState(() => _time = t);
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final state = context.read<AppState>();
    final a = Activity(
      id: widget.activity?.id ?? '',
      title: _title.text.trim(),
      disciplineId: _disciplineId!,
      dueDate: DateTime(_date.year, _date.month, _date.day, _time.hour, _time.minute),
      priority: _priority,
      description: _desc.text.trim(),
      done: widget.activity?.done ?? false,
    );
    await state.saveActivity(a, isNew: widget.activity == null);
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final disciplines = context.watch<AppState>().disciplines;
    // se a disciplina da atividade foi apagada, força escolher outra
    if (_disciplineId != null && !disciplines.any((d) => d.id == _disciplineId)) _disciplineId = null;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.activity == null ? 'Nova atividade' : 'Editar atividade'),
        backgroundColor: AppColors.background,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _form,
          child: Column(children: [
            TextFormField(
              controller: _title,
              validator: (v) => (v == null || v.trim().isEmpty) ? 'Informe o título' : null,
              decoration: const InputDecoration(labelText: 'Título'),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: _disciplineId,
              validator: (v) => v == null ? 'Escolha uma disciplina' : null,
              decoration: const InputDecoration(labelText: 'Disciplina'),
              items: [for (final d in disciplines) DropdownMenuItem(value: d.id, child: Text(d.name, overflow: TextOverflow.ellipsis))],
              onChanged: (v) => setState(() => _disciplineId = v),
            ),
            const SizedBox(height: 12),
            Row(children: [
              Expanded(child: OutlinedButton.icon(onPressed: _pickDate, icon: const Icon(Icons.event), label: Text(fmtDate(_date)))),
              const SizedBox(width: 10),
              Expanded(child: OutlinedButton.icon(onPressed: _pickTime, icon: const Icon(Icons.schedule), label: Text(fmtTod(_time)))),
            ]),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: _priority,
              decoration: const InputDecoration(labelText: 'Prioridade'),
              items: const [
                DropdownMenuItem(value: 'Alta', child: Text('Alta')),
                DropdownMenuItem(value: 'Média', child: Text('Média')),
                DropdownMenuItem(value: 'Baixa', child: Text('Baixa')),
              ],
              onChanged: (v) => setState(() => _priority = v!),
            ),
            const SizedBox(height: 12),
            TextFormField(controller: _desc, maxLines: 3, decoration: const InputDecoration(labelText: 'Descrição (opcional)')),
            const SizedBox(height: 20),
            PrimaryButton(label: 'Salvar', icon: Icons.save, onPressed: _save),
          ]),
        ),
      ),
    );
  }
}
