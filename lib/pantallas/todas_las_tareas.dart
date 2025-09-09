import 'package:flutter/material.dart';
import 'package:todo_app/dominio/tarea.dart';
import 'package:todo_app/widgets/tarea_widget.dart';

class TodasLasTareas extends StatefulWidget {
  final List<Tarea> todasLasTareas;
  final Function(Tarea) onEdit;
  final Function(Tarea) onDelete;
  final Function(Tarea) onComplete;

  const TodasLasTareas({
    super.key,
    required this.todasLasTareas,
    required this.onEdit,
    required this.onDelete,
    required this.onComplete,
  });

  @override
  State<TodasLasTareas> createState() => _TodasLasTareasState();
}

class _TodasLasTareasState extends State<TodasLasTareas> {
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
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Todas las tareas',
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
        itemCount: widget.todasLasTareas.length,
        itemBuilder: (context, index) {
          final tarea = widget.todasLasTareas[index];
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
