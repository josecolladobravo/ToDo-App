import 'package:flutter/material.dart';
import 'package:todo_app/dominio/tarea.dart';

class TareasCompletadas extends StatefulWidget {
  final List<Tarea> tareasCompletadas;
  final Function(Tarea) onTareaRestauradaCompletadas;
  final Function(Tarea) onTareaEliminadaDefinitivamenteCompletadas;

  const TareasCompletadas(
      {super.key,
      required this.tareasCompletadas,
      required this.onTareaRestauradaCompletadas,
      required this.onTareaEliminadaDefinitivamenteCompletadas});

  @override
  State<TareasCompletadas> createState() => _TareasCompletadasState();
}

class _TareasCompletadasState extends State<TareasCompletadas> {
  final Set<Tarea> _selectedTasks = {};

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Tareas Borradas',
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
        actions: [
          if (widget.tareasCompletadas.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.delete_forever),
              onPressed: () {
                _showDeleteAllConfirmationDialog();
              },
            ),
          if (_selectedTasks.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.delete_sweep),
              onPressed: () {
                _showDeleteConfirmationDialog();
              },
            ),
        ],
      ),
      body: widget.tareasCompletadas.isEmpty
          ? const Center(child: Text('No hay tareas borradas'))
          : ListView.builder(
              itemCount: widget.tareasCompletadas.length,
              itemBuilder: (context, index) {
                final tarea = widget.tareasCompletadas[index];
                final isSelected = _selectedTasks.contains(tarea);

                return Card(
                  color: isSelected ? Colors.blue[100] : Colors.grey[200],
                  elevation: 0,
                  margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
                  child: Opacity(
                    opacity: 0.7,
                    child: ListTile(
                      title: Text(
                        tarea.nombre,
                        style: TextStyle(
                          decoration: TextDecoration.lineThrough,
                          color: Colors.grey[600],
                        ),
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.restore),
                            onPressed: () {
                              widget.onTareaRestauradaCompletadas(tarea);
                              setState(() {
                                widget.tareasCompletadas.remove(tarea);
                              });
                            },
                          ),
                          Checkbox(
                            value: isSelected,
                            onChanged: (bool? value) {
                              setState(() {
                                if (value == true) {
                                  _selectedTasks.add(tarea);
                                } else {
                                  _selectedTasks.remove(tarea);
                                }
                              });
                            },
                          ),
                        ],
                      ),
                      onTap: () {
                        setState(() {
                          if (_selectedTasks.contains(tarea)) {
                            _selectedTasks.remove(tarea);
                          } else {
                            _selectedTasks.add(tarea);
                          }
                        });
                      },
                    ),
                  ),
                );
              },
            ),
    );
  }

  void _showDeleteConfirmationDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text("Confirmar Eliminación"),
          content: const Text(
              "¿Estás seguro de que quieres eliminar las tareas seleccionadas definitivamente?"),
          actions: [
            TextButton(
              child: const Text("Cancelar"),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
            TextButton(
              child: const Text("Eliminar"),
              onPressed: () {
                _deleteSelectedTasks();
                Navigator.of(context).pop();
              },
            ),
          ],
        );
      },
    );
  }

  void _deleteSelectedTasks() {
    setState(() {
      for (var tarea in _selectedTasks) {
        widget.onTareaEliminadaDefinitivamenteCompletadas(tarea);
        widget.tareasCompletadas.remove(tarea);
      }
      _selectedTasks.clear();
    });
  }

  void _showDeleteAllConfirmationDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text("Confirmar Eliminación"),
          content: const Text(
              "¿Estás seguro de que quieres eliminar TODAS las tareas completadas definitivamente?"),
          actions: [
            TextButton(
              child: const Text("Cancelar"),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
            TextButton(
              child: const Text("Eliminar Todas"),
              onPressed: () {
                _deleteAllTasks();
                Navigator.of(context).pop();
              },
            ),
          ],
        );
      },
    );
  }

  void _deleteAllTasks() {
    List<Tarea> tasksToDelete = List.from(widget.tareasCompletadas);
    setState(() {
      for (var tarea in tasksToDelete) {
        widget.onTareaEliminadaDefinitivamenteCompletadas(tarea);
        widget.tareasCompletadas.remove(tarea);
      }
      _selectedTasks.clear();
    });
  }
}
