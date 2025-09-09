import 'package:flutter/material.dart';
import '../dominio/tarea.dart';
import '../widgets/tarea_widget.dart';

class TareasOrdenadasPorPuntuacion extends StatefulWidget {
  final List<Tarea> todasLasTareas;
  final Function(Tarea) onEdit;
  final Function(Tarea) onDelete;
  final Function(Tarea) onComplete;

  const TareasOrdenadasPorPuntuacion({
    super.key,
    required this.todasLasTareas,
    required this.onEdit,
    required this.onDelete,
    required this.onComplete,
  });

  @override
  State<TareasOrdenadasPorPuntuacion> createState() =>
      _TareasOrdenadasPorPuntuacionState();
}

class _TareasOrdenadasPorPuntuacionState
    extends State<TareasOrdenadasPorPuntuacion> {
  List<Tarea> sortedTareas = [];

  @override
  void initState() {
    super.initState();
    _calculatePuntuacionAndSort();
  }

  @override
  void didUpdateWidget(covariant TareasOrdenadasPorPuntuacion oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.todasLasTareas != widget.todasLasTareas) {
      _calculatePuntuacionAndSort();
    }
  }

  void _calculatePuntuacionAndSort() {
    for (int i = 0; i < widget.todasLasTareas.length; i++) {
      Tarea tarea = widget.todasLasTareas[i];
      int puntuacion = 0;
      int puntuacionMaxima = 140;
      DateTime dueDate = tarea.fechaVencimiento ?? DateTime.now();
      puntuacion += tarea.isImportant ? 40 : 0;
      puntuacion += tarea.isUrgent ? 40 : 0;
      if (tarea.fechaVencimiento != null) {
        final now = DateTime.now();
        final difference =
            (tarea.fechaVencimiento!.difference(now).inDays).round();
        if (dueDate.isBefore(now)) {
          puntuacion += 50;
        } else if (difference == 0) {
          puntuacion += 30;
        } else if (difference == 1) {
          puntuacion += 20;
        } else if (difference > 1 && difference <= 7) {
          puntuacion += 10;
        }
      }
      puntuacion += tarea.notas.length > 100 ? 10 : 0;
      puntuacion = (100 * (puntuacion / puntuacionMaxima)).round();
      tarea.puntuacion = puntuacion;
    }
    sortedTareas = List.from(widget.todasLasTareas);
    sortedTareas.sort((a, b) => b.puntuacion.compareTo(a.puntuacion));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      
      appBar: AppBar(
        title: Text(
          'Ordenadas por puntuación',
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
      body: sortedTareas.isEmpty
          ? const Center(child: Text('No hay tareas'))
          : ListView.builder(
              itemCount: sortedTareas.length,
              itemBuilder: (context, index) {
                final tarea = sortedTareas[index];
               
                return TareaWidget(
                  tarea: tarea,
                  onEdit: _onEdit,
                  onDelete: _onDelete,
                  onComplete: _onComplete,
                  showScore: true,
                );
              },
            ),
    );
  }

  
  void _onEdit(Tarea editedTarea) {
    widget.onEdit(
        editedTarea);
    setState(() {
      _calculatePuntuacionAndSort();
    });
  }

  
  void _onDelete(Tarea deletedTarea) {
    widget.onDelete(
        deletedTarea);
    setState(() {
      _calculatePuntuacionAndSort();
    });
  }
  
  void _onComplete(Tarea completeTarea) {
    widget.onDelete(
        completeTarea);
    setState(() {
      _calculatePuntuacionAndSort();
    });
  }
}
