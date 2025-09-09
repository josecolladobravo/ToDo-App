import 'package:flutter/material.dart';
import 'package:todo_app/dominio/tarea.dart';
import 'package:todo_app/pantallas/editar_tarea.dart';

class TareaWidget extends StatefulWidget {
  final Tarea tarea;
  final Function onComplete;
  final Function(Tarea) onEdit;
  final Function(Tarea) onDelete;
  final bool showScore;
  final bool showSnackBar; 

  const TareaWidget(
      {super.key,
      required this.tarea,
      required this.onComplete,
      required this.onEdit,
      required this.onDelete,
      this.showScore = false,
      this.showSnackBar = true});

  @override
  _TareaWidgetState createState() => _TareaWidgetState();
}

class _TareaWidgetState extends State<TareaWidget> {
  String _getMonthName(int month) {
    const monthNames = [
      'Enero',
      'Febrero',
      'Marzo',
      'Abril',
      'Mayo',
      'Junio',
      'Julio',
      'Agosto',
      'Septiembre',
      'Octubre',
      'Noviembre',
      'Diciembre'
    ];
    return monthNames[month - 1];
  }

  
  String _formatRelativeDate(DateTime date, Tarea tarea) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final tomorrow = today.add(const Duration(days: 1));
    final taskDate = DateTime(date.year, date.month, date.day);

    String formattedTime =
        '${date.hour}:${date.minute.toString().padLeft(2, '0')}';

    if (tarea.fechaVencimiento!.isBefore(now) && taskDate == today) {
      return 'Vencida hoy a las $formattedTime' ' ❗';
    } else if (tarea.fechaVencimiento!.isBefore(now) && taskDate == yesterday) {
      return 'Vencida ayer a las $formattedTime' ' ❗❗';
    } else if (tarea.fechaVencimiento!.isBefore(now) &&
        (taskDate != today || taskDate != yesterday)) {
      return 'Vencida el ${date.day} ${_getMonthName(date.month)} ${date.year != now.year ? date.year : ''}a las $formattedTime' ' ❗❗❗';
    } else if (taskDate == today) {
      return 'Hoy a las $formattedTime';
    } else if (taskDate == tomorrow) {
      return 'Mañana a las $formattedTime';
    } else if (taskDate == yesterday) {
      return 'Ayer a las $formattedTime';
    } else {
      return '${date.day} ${_getMonthName(date.month)} ${date.year != now.year ? date.year : ''} a las $formattedTime';
    }
  }  void _showSnackBar(BuildContext context, String message) {
    
    if (!widget.showSnackBar) return;
    
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        duration: const Duration(seconds: 1),
        content: Text(
          message,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 16.0),
        ),
        behavior: SnackBarBehavior.fixed,
        backgroundColor: Theme.of(context).colorScheme.secondary,
        
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(35.0),
        child: Dismissible(
          key: Key(widget.tarea.id.toString()),
          background: Container(
            color: Colors.green,
            alignment: Alignment.centerLeft,
            padding: const EdgeInsets.symmetric(horizontal: 20.0),
            child: const Icon(Icons.check, color: Colors.white),
          ),
          secondaryBackground: Container(
            color: Colors.red,
            alignment: Alignment.centerRight,
            padding: const EdgeInsets.symmetric(horizontal: 20.0),
            child: const Icon(Icons.delete, color: Colors.white),
          ),
          onDismissed: (direction) async {
            if (direction == DismissDirection.startToEnd) {

              widget.onComplete(widget.tarea);
              _showSnackBar(context, 'Tarea completada');
            } else if (direction == DismissDirection.endToStart) {
              widget.onDelete(widget.tarea);
              _showSnackBar(context, 'Tarea borrada');
            }
          },
          child: GestureDetector(
            onTap: () async {
              final editedTarea = await Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (context) => EditarTarea(tarea: widget.tarea)),
              );
              if (editedTarea != null) {
                widget.onEdit(editedTarea);
              }
            },
            child: Container(
              width: double.infinity, 
              padding: const EdgeInsets.all(20.0),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primary,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.tarea.nombre,
                    style: const TextStyle(
                      fontSize: 18.0,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                  if (widget.showScore)
                    Text(
                      'Puntuación: ${widget.tarea.puntuacion}',
                      style: const TextStyle(
                        fontSize: 14.0,
                        color: Colors.white70,
                      ),
                    ),
                  if (widget.tarea.fechaVencimiento != null)
                    Row(
                      children: [
                        const Icon(Icons.calendar_today,
                            color: Colors.white70, size: 16.0),
                        const SizedBox(width: 4.0),
                        Text(
                          _formatRelativeDate(
                              widget.tarea.fechaVencimiento!, widget.tarea),
                          style: const TextStyle(
                            fontSize: 14.0,
                            color: Colors.white70,
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
