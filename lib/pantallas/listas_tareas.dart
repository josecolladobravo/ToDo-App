import 'package:flutter/material.dart';
import 'package:todo_app/dominio/tarea.dart';
import 'package:todo_app/widgets/tarea_widget.dart';

class ListaTareas extends StatefulWidget {
  final String listaNombre;
  final List<Tarea> todasLasTareas;
  final Function(Tarea) onEdit;
  final Function(Tarea) onDelete;
  final Function(Tarea) onComplete;

  const ListaTareas({
    super.key,
    required this.listaNombre,
    required this.todasLasTareas,
    required this.onEdit,
    required this.onDelete,
    required this.onComplete,
  });

  @override
  State<ListaTareas> createState() => _ListaTareasState();
}

class _ListaTareasState extends State<ListaTareas> {
  late List<Tarea> tareasFiltradas;

  @override
  void initState() {
    super.initState();
    _filtrarTareas();
  }

  void _filtrarTareas() {
    setState(() {
      tareasFiltradas = widget.todasLasTareas
          .where((tarea) => tarea.lista == widget.listaNombre)
          .toList();
    });
  }

  
  void _onDeleteTarea(Tarea tarea) {
    widget.onDelete(tarea); 
    _filtrarTareas();
  }

   
  void _onCompleteTarea(Tarea tarea) {
    widget.onComplete(tarea);
    _filtrarTareas();
  }

  void _onEditTarea(Tarea tarea) {
    widget.onEdit(tarea);

    setState(() {
      final index = tareasFiltradas.indexWhere((t) => t.id == tarea.id);
      if (index != -1) {
        tareasFiltradas[index] = tarea;
      }
    });
    _filtrarTareas();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Lista de ${widget.listaNombre}',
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
        itemCount: tareasFiltradas.length,
        itemBuilder: (context, index) {
          final tarea = tareasFiltradas[index];
          return TareaWidget(
            tarea: tarea,
            onEdit: _onEditTarea,
            onDelete: _onDeleteTarea,
            onComplete: _onCompleteTarea,
          );
        },
      ),
    );
  }
}
