import 'package:flutter/material.dart';
import 'package:todo_app/dominio/tarea.dart';
import 'package:todo_app/widgets/tarea_widget.dart';

class SinVencimiento extends StatefulWidget {
  final List<Tarea> todasLasTareas;
  final Function(Tarea) onEdit;
  final Function(Tarea) onDelete;
  final Function(Tarea) onComplete;

  const SinVencimiento({
    super.key,
    required this.todasLasTareas,
    required this.onEdit,
    required this.onDelete,
    required this.onComplete,
  });

  @override
  State<SinVencimiento> createState() => _SinVencimiento();
}

class _SinVencimiento extends State<SinVencimiento> {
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
    final tareasSinVencimiento =
        _tareas.where((tarea) => tarea.fechaVencimiento == null).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Tareas sin vencimiento',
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
        itemCount: tareasSinVencimiento.length,
        itemBuilder: (context, index) {
          final tarea = tareasSinVencimiento[index];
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
