import 'package:flutter/material.dart';
import 'package:todo_app/dominio/tarea.dart';
import 'package:todo_app/pantallas/editar_tarea.dart';

class MatrizEisenhower extends StatefulWidget {
  final List<Tarea> todasLasTareas;
  final Function(Tarea) onEdit;
  final Function(Tarea) onDelete;
  final Function(Tarea) onComplete;

  const MatrizEisenhower({
    super.key,
    required this.todasLasTareas,
    required this.onEdit,
    required this.onDelete,
    required this.onComplete,
  });

  @override
  State<MatrizEisenhower> createState() => _MatrizEisenhowerState();
}

class _MatrizEisenhowerState extends State<MatrizEisenhower> {
  late List<Tarea> importantesUrgentes = [];
  late List<Tarea> importantesNoUrgentes = [];
  late List<Tarea> noImportantesUrgentes = [];
  late List<Tarea> noImportantesNoUrgentes = [];

  @override
  void initState() {
    super.initState();
    _categorizarTareas();
  }

  void _categorizarTareas() {
    importantesUrgentes = [];
    importantesNoUrgentes = [];
    noImportantesUrgentes = [];
    noImportantesNoUrgentes = [];

    for (var tarea in widget.todasLasTareas) {
      if (tarea.isImportant && tarea.isUrgent) {
        importantesUrgentes.add(tarea);
      } else if (tarea.isImportant && !tarea.isUrgent) {
        importantesNoUrgentes.add(tarea);
      } else if (!tarea.isImportant && tarea.isUrgent) {
        noImportantesUrgentes.add(tarea);
      } else {
        noImportantesNoUrgentes.add(tarea);
      }
    }

    _sortTasksByDate(importantesUrgentes);
    _sortTasksByDate(importantesNoUrgentes);
    _sortTasksByDate(noImportantesUrgentes);
    _sortTasksByDate(noImportantesNoUrgentes);
  }


  void _sortTasksByDate(List<Tarea> tareas) {
    tareas.sort((a, b) {
      
      if (a.fechaVencimiento != null && b.fechaVencimiento != null) {
        return a.fechaVencimiento!.compareTo(b.fechaVencimiento!);
      }
      else if (a.fechaVencimiento != null) {
        return -1;
      }
      
      else if (b.fechaVencimiento != null) {
        return 1;
      }
      else {
        
        DateTime defaultDate = DateTime.now();
        return (a.fechaVencimiento ?? defaultDate)
            .compareTo(b.fechaVencimiento ?? defaultDate);
      }
    });
  }

  void _handleEdit(Tarea tarea) {
    widget.onEdit(tarea);
    setState(() {
      _categorizarTareas();
    });
  }

  void _handleDelete(Tarea tarea) {
    widget.onDelete(tarea);
    setState(() {
      _categorizarTareas();
    });
  }

  void _handleComplete(Tarea tarea) {
    widget.onComplete(tarea);
    setState(() {
      _categorizarTareas();
    });
  }

  @override
  Widget build(BuildContext context) {
    
    _categorizarTareas();

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Matriz de Eisenhower',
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
      body: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          children: [
            Expanded(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Cuadrante 1: Urgente e Importante
                  Expanded(
                    child: _buildMatrixQuadrant(
                      'Hacer',
                      'Importante y Urgente',
                      importantesUrgentes,
                      Colors.red.shade100,
                    ),
                  ),
                  const SizedBox(width: 8),
                  // Cuadrante 2: No Urgente pero Importante
                  Expanded(
                    child: _buildMatrixQuadrant(
                      'Planificar',
                      'Importante y no urgente',
                      importantesNoUrgentes,
                      Colors.blue.shade100,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Cuadrante 3: Urgente pero No Importante
                  Expanded(
                    child: _buildMatrixQuadrant(
                      'Delegar',
                      'No importante y urgente',
                      noImportantesUrgentes,
                      Colors.yellow.shade100,
                    ),
                  ),
                  const SizedBox(width: 8),
                  // Cuadrante 4: No Urgente y No Importante
                  Expanded(
                    child: _buildMatrixQuadrant(
                      'Eliminar',
                      'No importante y no urgente',
                      noImportantesNoUrgentes,
                      Colors.green.shade100,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMatrixQuadrant(String title, String subtitle, List<Tarea> tareas,
      Color backgroundColor) {
    return Container(
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Column(
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  subtitle,
                  style: const TextStyle(fontSize: 11),
                ),
                Text(
                    '(${tareas.length} ${tareas.length == 1 ? 'tarea' : 'tareas'})'),
              ],
            ),
          ),
          Expanded(
            child: tareas.isEmpty
                ? const Center(child: Text('No hay tareas'))
                : Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 3.0),
                    child: ListView.builder(
                      itemCount: tareas.length,
                      itemBuilder: (context, index) {
                        return _buildCompactTaskItem(tareas[index]);
                      },
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildCompactTaskItem(Tarea tarea) {
    return Padding(
      padding: const EdgeInsets.symmetric(
          horizontal: 2, vertical: 2),
      child: ClipRRect(
        borderRadius:
            BorderRadius.circular(8.0),
        child: Dismissible(
          key: Key(tarea.id.toString()),
          background: Container(
            color: Colors.green,
            alignment: Alignment.centerLeft,
            padding: const EdgeInsets.symmetric(horizontal: 10.0),
            child: const Icon(Icons.check, color: Colors.white, size: 14),
          ),
          secondaryBackground: Container(
            color: Colors.red,
            alignment: Alignment.centerRight,
            padding: const EdgeInsets.symmetric(horizontal: 10.0),
            child: const Icon(Icons.delete, color: Colors.white, size: 14),
          ),
          onDismissed: (direction) async {
            if (direction == DismissDirection.startToEnd) {
              _handleComplete(tarea);
            } else if (direction == DismissDirection.endToStart) {
              _handleDelete(tarea);
            }
          },
          child: GestureDetector(
            onTap: () async {
              
              final editedTarea = await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => EditarTarea(tarea: tarea),
                ),
              );

              
              if (editedTarea != null) {
                _handleEdit(editedTarea);
              }
            },
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(
                  vertical: 10.0, horizontal: 10.0),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primary,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  
                  Text(
                    tarea.nombre,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      decoration:
                          tarea.completada ? TextDecoration.lineThrough : null,
                      fontSize: 12,
                      color: Colors.white,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
            
                  if (tarea.fechaVencimiento != null)
                    Text(
                      _formatDate(tarea.fechaVencimiento!),
                      style: const TextStyle(
                        fontSize: 10,
                        color: Colors.white70,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    final months = [
      'Ene',
      'Feb',
      'Mar',
      'Abr',
      'May',
      'Jun',
      'Jul',
      'Ago',
      'Sep',
      'Oct',
      'Nov',
      'Dic'
    ];
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final dateOnly = DateTime(date.year, date.month, date.day);

    if (dateOnly == today) {
      return 'Hoy ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
    } else if (dateOnly == today.add(const Duration(days: 1))) {
      return 'Mañana ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
    } else if (dateOnly == today.subtract(const Duration(days: 1))) {
      return 'Ayer ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
    } else {
      return '${date.day} ${months[date.month - 1]} ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
    }
  }
}
