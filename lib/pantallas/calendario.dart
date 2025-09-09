import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:todo_app/dominio/tarea.dart';
import 'package:todo_app/widgets/tarea_widget.dart';

class Calendario extends StatefulWidget {
  final List<Tarea> todasLasTareas;
  final Function(Tarea) onEdit;
  final Function(Tarea) onDelete;
  final Function(Tarea) onComplete;

  const Calendario({
    super.key,
    required this.todasLasTareas,
    required this.onEdit,
    required this.onDelete,
    required this.onComplete,
  });

  @override
  _CalendarioState createState() => _CalendarioState();
}

class _CalendarioState extends State<Calendario> {
  final CalendarFormat _calendarFormat = CalendarFormat.month;
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;
  List<Tarea> _selectedTasks = [];

  @override
  void initState() {
    super.initState();
    _selectedDay = _focusedDay;
    _selectedTasks = _getTasksForDay(_selectedDay!);
  }

  List<Tarea> _getTasksForDay(DateTime day) {
    return widget.todasLasTareas
        .where((tarea) =>
            tarea.fechaVencimiento != null &&
            tarea.fechaVencimiento!.year == day.year &&
            tarea.fechaVencimiento!.month == day.month &&
            tarea.fechaVencimiento!.day == day.day)
        .toList();
  }

  void _onDaySelected(DateTime selectedDay, DateTime focusedDay) {
    setState(() {
      _selectedDay = selectedDay;
      _focusedDay = focusedDay;
      _selectedTasks = _getTasksForDay(selectedDay);
    });
  }

  void _handleEdit(Tarea tarea) {
    widget.onEdit(tarea); 
    setState(() {
      final index = _selectedTasks.indexWhere((t) => t.id == tarea.id);
      if (index != -1) {
        _selectedTasks[index] = tarea;
      }
      _selectedTasks =
          _getTasksForDay(_selectedDay!); 
    });
  }

  void _handleDelete(Tarea tarea) {
    setState(() {
      _selectedTasks.remove(tarea);
    });
    widget.onDelete(tarea);
  }

  void _handleComplete(Tarea tarea) {
    widget.onComplete(tarea);
    setState(() {
      _selectedTasks.remove(tarea);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Calendario',
          style: TextStyle(
            color: Theme.of(context).colorScheme.onPrimary,
          ),
        ),
        iconTheme: IconThemeData(
          color: Theme.of(context)
              .colorScheme
              .onPrimary,
        ),
        backgroundColor: Theme.of(context).primaryColor,
      ),
      body: Column(
        children: [
          TableCalendar(
            firstDay: DateTime.utc(2010, 10, 16),
            lastDay: DateTime.utc(2030, 3, 14),
            focusedDay: _focusedDay,
            calendarFormat: _calendarFormat,
            selectedDayPredicate: (day) {
              return isSameDay(_selectedDay, day);
            },
            onDaySelected: _onDaySelected,
            headerStyle: const HeaderStyle(
              formatButtonVisible: false,
            ),
            onPageChanged: (focusedDay) {
              _focusedDay = focusedDay;
            },
            eventLoader: (day) {
              return _getTasksForDay(day);
            },
            calendarBuilders: CalendarBuilders(
              markerBuilder: (context, day, events) {
                if (events.isNotEmpty) {
                  return Positioned(
                    bottom: 1,
                    child: Container(
                      width: 7,
                      height: 7,
                      decoration: const BoxDecoration(
                        color: Colors.red,
                        shape: BoxShape.circle,
                      ),
                    ),
                  );
                }
                return null;
              },
              todayBuilder: (context, day, focusedDay) {
                return Center(
                  child: Container(
                    margin: const EdgeInsets.all(5.0),
                    decoration: BoxDecoration(
                      color: Theme.of(context).primaryColor.withOpacity(0.3),
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: Text(
                        day.day.toString(),
                        style: const TextStyle(color: Colors.black),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 20),
          Expanded(
            child: ListView.builder(
              itemCount: _selectedTasks.length,
              itemBuilder: (context, index) {
                final tarea = _selectedTasks[index];
                return TareaWidget(
                    tarea: tarea,
                    onEdit: _handleEdit,
                    onDelete: _handleDelete,
                    onComplete: _handleComplete);
              },
            ),
          ),
        ],
      ),
    );
  }
}
