import 'package:flutter/material.dart';
import 'package:todo_app/dominio/tarea.dart';
import 'package:todo_app/widgets/tarea_widget.dart';

class Atrasadas extends StatefulWidget {
  final List<Tarea> todasLasTareas;
  final Function(Tarea) onEdit;
  final Function(Tarea) onDelete;
  final Function(Tarea) onComplete;

  const Atrasadas({
    super.key,
    required this.todasLasTareas,
    required this.onEdit,
    required this.onDelete,
    required this.onComplete,
  });

  @override
  State<Atrasadas> createState() => _AtrasadasState();
}

class _AtrasadasState extends State<Atrasadas> {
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
    setState(() {
      _tareas.remove(tarea);
    });
    widget.onComplete(tarea);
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
    final hoy = DateTime.now();
    final tareasAtrasadas = _tareas.where((tarea) {
      final fechaVencimiento = tarea.fechaVencimiento;
      return fechaVencimiento != null && fechaVencimiento.isBefore(hoy);
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Tareas atrasadas',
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
        itemCount: tareasAtrasadas.length,
        itemBuilder: (context, index) {
          final tarea = tareasAtrasadas[index];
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
