import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_state.dart';
import '../theme.dart';
import '../utils.dart';
import '../widgets/activity_card.dart';
import '../widgets/page_scaffold.dart';

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key});
  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  late DateTime _month; // sempre dia 1
  late DateTime _selected;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _month = DateTime(now.year, now.month, 1);
    _selected = DateTime(now.year, now.month, now.day);
  }

  void _changeMonth(int delta) =>
      setState(() => _month = DateTime(_month.year, _month.month + delta, 1));

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    final daysInMonth = DateTime(_month.year, _month.month + 1, 0).day;
    final offset = _month.weekday % 7; // domingo = 0
    final dayActivities = s.activitiesOn(_selected);

    return PageScaffold(
      title: 'Calendário',
      subtitle: 'Organize suas atividades por data',
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(children: [
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                IconButton(onPressed: () => _changeMonth(-1), icon: const Icon(Icons.chevron_left)),
                Text('${monthNames[_month.month - 1]} ${_month.year}',
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AppColors.dark)),
                IconButton(onPressed: () => _changeMonth(1), icon: const Icon(Icons.chevron_right)),
              ]),
              Row(children: [
                for (final l in ['D', 'S', 'T', 'Q', 'Q', 'S', 'S'])
                  Expanded(child: Center(child: Text(l, style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.primary)))),
              ]),
              const SizedBox(height: 6),
              GridView.count(
                crossAxisCount: 7,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                children: [
                  for (int i = 0; i < offset; i++) const SizedBox.shrink(),
                  for (int day = 1; day <= daysInMonth; day++) _dayCell(s, DateTime(_month.year, _month.month, day)),
                ],
              ),
            ]),
          ),
        ),
        const SizedBox(height: 18),
        Text('Atividades do dia ${_selected.day}',
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.dark)),
        const SizedBox(height: 10),
        if (dayActivities.isEmpty)
          const Card(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: Center(
                child: Column(children: [
                  Icon(Icons.calendar_month, color: AppColors.primary, size: 32),
                  SizedBox(height: 6),
                  Text('Nenhuma atividade neste dia.'),
                ]),
              ),
            ),
          )
        else
          for (final a in dayActivities)
            Padding(padding: const EdgeInsets.only(bottom: 10), child: ActivityCard(activity: a)),
      ],
    );
  }

  Widget _dayCell(AppState s, DateTime date) {
    final selected = sameDay(date, _selected);
    final hasActivity = s.activitiesOn(date).isNotEmpty;
    return InkWell(
      customBorder: const CircleBorder(),
      onTap: () => setState(() => _selected = date),
      child: Center(
        child: Container(
          width: 36,
          height: 36,
          alignment: Alignment.center,
          decoration: BoxDecoration(shape: BoxShape.circle, color: selected ? AppColors.primary : null),
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            Text('${date.day}', style: TextStyle(color: selected ? Colors.white : AppColors.dark, fontWeight: FontWeight.w500)),
            if (hasActivity)
              Container(
                width: 5,
                height: 5,
                margin: const EdgeInsets.only(top: 2),
                decoration: BoxDecoration(shape: BoxShape.circle, color: selected ? Colors.white : AppColors.primary),
              ),
          ]),
        ),
      ),
    );
  }
}
