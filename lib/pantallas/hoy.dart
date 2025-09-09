import 'package:flutter/material.dart';
import 'package:todo_app/dominio/tarea.dart';
import 'package:todo_app/widgets/tarea_widget.dart';
import 'package:intl/intl.dart';

class Hoy extends StatefulWidget {
  final List<Tarea> todasLasTareas;
  final Function(Tarea) onEdit;
  final Function(Tarea) onDelete;
  final Function(Tarea) onComplete;

  const Hoy({
    super.key,
    required this.todasLasTareas,
    required this.onEdit,
    required this.onDelete,
    required this.onComplete,
  });

  @override
  State<Hoy> createState() => _HoyState();
}

class _HoyState extends State<Hoy> {
  late List<Tarea> _tareas;

  @override
  void initState() {
    super.initState();
    _tareas = widget.todasLasTareas;
  }

  void _handleDelete(Tarea tarea) {
    setState(() {
      _tareas.remove(tarea);
    });
    widget.onDelete(tarea);
  }

  void _handleComplete(Tarea tarea) {
    widget.onComplete(tarea);
    setState(() {
      _tareas.remove(tarea);
    });
  }

  void _handleEdit(Tarea tarea) {
    setState(() {
      final index = _tareas.indexWhere((t) => t.id == tarea.id);
      if (index != -1) {
        _tareas[index] = tarea;
      }
    });
    widget.onEdit(tarea);
  }

  @override
  Widget build(BuildContext context) {
    final hoy = DateFormat('yyyy-MM-dd').format(DateTime.now());
    final tareasDeHoy = _tareas.where((tarea) {
      final fechaVencimiento = DateFormat('yyyy-MM-dd')
          .format(tarea.fechaVencimiento ?? DateTime(1970, 1, 1));
      return fechaVencimiento == hoy;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Tareas para hoy',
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
      body: ListView.builder(
        itemCount: tareasDeHoy.length,
        itemBuilder: (context, index) {
          final tarea = tareasDeHoy[index];
          return TareaWidget(
            tarea: tarea,
            onEdit: _handleEdit,
            onDelete: _handleDelete,
            onComplete: _handleComplete,
          );
        },
      ),
    );
  }
}
