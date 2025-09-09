import 'package:flutter/material.dart';
import 'package:todo_app/dominio/tarea.dart';
import 'package:todo_app/widgets/tarea_widget.dart';

class TareasSinLista extends StatelessWidget {
  final List<Tarea> todasLasTareas;
  final Function(Tarea) onEdit;
  final Function(Tarea) onDelete;
  final Function(Tarea) onComplete;

  const TareasSinLista({
    super.key,
    required this.todasLasTareas,
    required this.onEdit,
    required this.onDelete,
    required this.onComplete,
  });

  @override
  Widget build(BuildContext context) {
    
    List<Tarea> tareasSinLista =
        todasLasTareas.where((tarea) => tarea.lista == '' || tarea.lista == 'Sin lista').toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Tareas sin lista',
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
        itemCount: tareasSinLista.length,
        itemBuilder: (context, index) {
          final tarea = tareasSinLista[index];
          return TareaWidget(
            tarea: tarea,
            onEdit: onEdit,
            onDelete: onDelete,
            onComplete: onComplete,
          );
        },
      ),
    );
  }
}
