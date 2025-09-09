import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:todo_app/dominio/tarea.dart';
import 'package:todo_app/pantallas/atrasadas.dart';
import 'package:todo_app/pantallas/calendario.dart';
import 'package:todo_app/pantallas/configuracion_screen.dart';
import 'package:todo_app/pantallas/esta_semana.dart';
import 'package:todo_app/pantallas/hoy.dart';
import 'package:todo_app/pantallas/listas_tareas.dart';
import 'package:todo_app/pantallas/matriz_eisenhower.dart';
import 'package:todo_app/pantallas/ordenadas_formula.dart';
import 'package:todo_app/pantallas/proximamente.dart';
import 'package:todo_app/pantallas/sin_vencimiento.dart';
import 'package:todo_app/pantallas/tareas_borradas.dart';
import 'package:todo_app/pantallas/tareas_completadas.dart';
import 'package:todo_app/pantallas/tareas_sin_lista.dart';
import 'package:todo_app/pantallas/todas_las_tareas.dart';

class AppDrawer extends StatefulWidget {
  final List<Tarea> todasLasTareas;
  final List<Tarea> tareasBorradas;
  final List<Tarea> tareasCompletadas;
  final Function(Tarea) onEdit;
  final Function(Tarea) onDelete;
  final Function(Tarea) onComplete;
  final Function(Tarea) onTareaRestauradaBorradas;
  final Function(Tarea) onTareaRestauradaCompletadas;
  final Function(Tarea) onTareaEliminadaDefinitivamenteBorradas;
  final Function(Tarea) onTareaEliminadaDefinitivamenteCompletadas;
  final VoidCallback onReiniciarTutorial;

  const AppDrawer({
    super.key,
    required this.todasLasTareas,
    required this.tareasBorradas,
    required this.tareasCompletadas,
    required this.onEdit,
    required this.onDelete,
    required this.onComplete,
    required this.onTareaRestauradaBorradas,
    required this.onTareaRestauradaCompletadas,
    required this.onTareaEliminadaDefinitivamenteBorradas,
    required this.onTareaEliminadaDefinitivamenteCompletadas,
    required this.onReiniciarTutorial,
  });

  @override
  State<AppDrawer> createState() => _AppDrawerState();
}

class _AppDrawerState extends State<AppDrawer> {
  List<String> _taskLists = [];
  final ScrollController _scrollController = ScrollController();
  double _scrollPosition = 0.0;

  @override
  void initState() {
    super.initState();
    _loadTaskLists();
    _loadScrollPosition();
  }

  Future<void> _loadTaskLists() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _taskLists = prefs.getStringList('taskLists') ?? [];
    });
  }

  Future<void> _loadScrollPosition() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _scrollPosition = prefs.getDouble('drawerScrollPosition') ?? 0.0;
      _scrollController.jumpTo(_scrollPosition);
    });
  }

  Future<void> _saveScrollPosition() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(
        'drawerScrollPosition', _scrollController.position.pixels);
  }

  Future<void> _updateTasksWithoutList(String listName) async {
    setState(() {
      for (var tarea in widget.todasLasTareas) {
        if (tarea.lista == listName) {
          tarea.lista = null;
        }
      }
    });
  }

  Future<void> _deleteTaskList(String listName) async {
    final prefs = await SharedPreferences.getInstance();
    await _updateTasksWithoutList(listName);
    setState(() {
      _taskLists.remove(listName);
      prefs.setStringList('taskLists', _taskLists);
    });
  }

  Future<bool> _handleEditTaskList(BuildContext context, String list) async {
    final TextEditingController controller = TextEditingController(text: list);
    ValueNotifier<String?> errorText = ValueNotifier(null);

    final result = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text('Editar nombre de la lista',
              style: TextStyle(color: Theme.of(context).primaryColor)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: controller,
                decoration: InputDecoration(
                  hintText: "Nuevo nombre",
                  hintStyle: TextStyle(color: Theme.of(context).primaryColor),
                  enabledBorder: OutlineInputBorder(
                    borderSide:
                        BorderSide(color: Theme.of(context).primaryColor),
                    borderRadius: BorderRadius.circular(10.0),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderSide: BorderSide(
                        color: Theme.of(context).primaryColor, width: 2.0),
                    borderRadius: BorderRadius.circular(10.0),
                  ),
                ),
              ),
              ValueListenableBuilder<String?>(
                valueListenable: errorText,
                builder: (context, value, child) {
                  return Visibility(
                    visible: value != null,
                    child: Text(
                      value ?? '',
                      style: const TextStyle(color: Colors.red),
                    ),
                  );
                },
              ),
            ],
          ),
          actions: <Widget>[
            TextButton(
              child: const Text('Cancelar'),
              onPressed: () {
                Navigator.of(context, rootNavigator: true).pop(false);
              },
            ),
            TextButton(
              child: const Text('Guardar'),
              onPressed: () {
                String newListName = controller.text.trim();
                if (newListName.isEmpty) {
                  errorText.value = 'Debes añadir un nombre';
                } else if (_taskLists.contains(newListName) ||
                    newListName == 'Sin lista') {
                  errorText.value = 'Ya existe una lista con ese nombre';
                } else {
                  _saveNewTaskListName(list, newListName);
                }
              },
            ),
          ],
        );
      },
    );

    return result ?? false;
  }

  Future<void> _saveNewTaskListName(
      String oldListName, String newListName) async {
    final prefs = await SharedPreferences.getInstance();
    List<String> currentLists = prefs.getStringList('taskLists') ?? [];

    int index = currentLists.indexOf(oldListName);
    if (index != -1) {
      currentLists[index] = newListName;
    }

    await prefs.setStringList('taskLists', currentLists);

    for (var tarea in widget.todasLasTareas) {
      if (tarea.lista == oldListName) {
        tarea.lista = newListName;
      }
    }

    if (mounted) {
      setState(() {
        _taskLists = currentLists;
        Navigator.of(context, rootNavigator: true).pop();
      });
    }
  }

  Future<void> _showCreateNewListDialog(BuildContext context) async {
    final TextEditingController controller = TextEditingController();
    final FocusNode focusNode = FocusNode();
    ValueNotifier<String?> errorText = ValueNotifier(null);

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(
            'Crear nueva lista',
            style: TextStyle(color: Theme.of(context).primaryColor),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: controller,
                focusNode: focusNode,
                decoration: InputDecoration(
                  hintText: "Nombre de la lista",
                  hintStyle: TextStyle(color: Theme.of(context).primaryColor),
                  enabledBorder: OutlineInputBorder(
                    borderSide:
                        BorderSide(color: Theme.of(context).primaryColor),
                    borderRadius: BorderRadius.circular(10.0),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderSide: BorderSide(
                        color: Theme.of(context).primaryColor, width: 2.0),
                    borderRadius: BorderRadius.circular(10.0),
                  ),
                ),
              ),
              ValueListenableBuilder<String?>(
                valueListenable: errorText,
                builder: (context, value, child) {
                  return Visibility(
                    visible: value != null,
                    child: Text(
                      value ?? '',
                      style: const TextStyle(color: Colors.red),
                    ),
                  );
                },
              ),
            ],
          ),
          actions: <Widget>[
            TextButton(
              child: const Text('Cancelar'),
              onPressed: () {
                Navigator.of(context, rootNavigator: true).pop();
              },
            ),
            TextButton(
              child: const Text('Crear'),
              onPressed: () {
                String newListName = controller.text.trim();
                if (newListName.isEmpty) {
                  errorText.value = 'Debes añadir un nombre';
                } else if (_taskLists.contains(newListName) ||
                    newListName == 'Sin lista') {
                  errorText.value = 'Ya existe una lista con ese nombre';
                } else {
                  _saveNewTaskList(newListName);
                }
              },
            ),
          ],
        );
      },
    );

    Future.delayed(const Duration(milliseconds: 100), () {
      focusNode.requestFocus();
    });
  }

  Future<void> _saveNewTaskList(String newListName) async {
    if (newListName.isNotEmpty) {
      final prefs = await SharedPreferences.getInstance();
      List<String> currentLists = prefs.getStringList('taskLists') ?? [];
      if (!currentLists.contains(newListName)) {
        currentLists.add(newListName);
        await prefs.setStringList('taskLists', currentLists);
        if (mounted) {
          setState(() {
            _taskLists = currentLists;
            Navigator.of(context, rootNavigator: true).pop();
          });
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: NotificationListener<ScrollNotification>(
        onNotification: (ScrollNotification scrollInfo) {
          if (scrollInfo is ScrollEndNotification) {
            _saveScrollPosition();
          }
          return false;
        },
        child: ListView(
          controller: _scrollController,
          padding: EdgeInsets.zero,
          children: <Widget>[
            DrawerHeader(
              decoration: BoxDecoration(
                color: Theme.of(context).primaryColor,
              ),
              child: const Text(
                '[ToDo App]',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Text(
                'Vista general',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).primaryColor,
                ),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.task_alt),
              title: const Text('Todas las tareas'),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => TodasLasTareas(
                      todasLasTareas: widget.todasLasTareas,
                      onEdit: widget.onEdit,
                      onDelete: widget.onDelete,
                      onComplete: widget.onComplete,
                    ),
                  ),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.event),
              title: const Text('Hoy'),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => Hoy(
                      todasLasTareas: widget.todasLasTareas,
                      onEdit: widget.onEdit,
                      onDelete: widget.onDelete,
                      onComplete: widget.onComplete,
                    ),
                  ),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.trending_up),
              title: const Text('Próximamente'),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => Proximamente(
                      todasLasTareas: widget.todasLasTareas,
                      onEdit: widget.onEdit,
                      onDelete: widget.onDelete,
                      onComplete: widget.onComplete,
                    ),
                  ),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.date_range),
              title: const Text('Esta semana'),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => EstaSemana(
                      todasLasTareas: widget.todasLasTareas,
                      onEdit: widget.onEdit,
                      onDelete: widget.onDelete,
                      onComplete: widget.onComplete,
                    ),
                  ),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.rotate_left),
              title: const Text('Atrasadas'),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => Atrasadas(
                      todasLasTareas: widget.todasLasTareas,
                      onEdit: widget.onEdit,
                      onDelete: widget.onDelete,
                      onComplete: widget.onComplete,
                    ),
                  ),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.hide_source),
              title: const Text('Sin vencimiento'),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => SinVencimiento(
                      todasLasTareas: widget.todasLasTareas,
                      onEdit: widget.onEdit,
                      onDelete: widget.onDelete,
                      onComplete: widget.onComplete,
                    ),
                  ),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.sort),
              title: const Text('Ordenadas por puntuación'),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => TareasOrdenadasPorPuntuacion(
                      todasLasTareas: widget.todasLasTareas,
                      onEdit: widget.onEdit,
                      onDelete: widget.onDelete,
                      onComplete: widget.onComplete,
                    ),
                  ),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.grid_view),
              title: const Text('Matriz de Eisenhower'),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => MatrizEisenhower(
                      todasLasTareas: widget.todasLasTareas,
                      onEdit: widget.onEdit,
                      onDelete: widget.onDelete,
                      onComplete: widget.onComplete,
                    ),
                  ),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.calendar_month_outlined),
              title: const Text('Calendario'),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => Calendario(
                      todasLasTareas: widget.todasLasTareas,
                      onEdit: widget.onEdit,
                      onDelete: widget.onDelete,
                      onComplete: widget.onComplete,
                    ),
                  ),
                );
              },
            ),
            const Divider(),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Text(
                'Listas',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).primaryColor,
                ),
              ),
            ),
            ..._taskLists.map((list) => Dismissible(
                  key: Key(list),
                  direction: DismissDirection.horizontal,
                  confirmDismiss: (direction) async {
                    if (direction == DismissDirection.startToEnd) {
                      return await _handleEditTaskList(context, list);
                    } else if (direction == DismissDirection.endToStart) {
                      final bool? confirmDelete = await showDialog<bool>(
                        context: context,
                        builder: (BuildContext context) {
                          return AlertDialog(
                            title: Text('Confirmar eliminación',
                                style: TextStyle(
                                    color: Theme.of(context).primaryColor)),
                            content: Text(
                                '¿Estás seguro de que quieres eliminar la lista "$list"? Todas las tareas pertencientes a la lista quedarán sin lista asignada.'),
                            actions: <Widget>[
                              TextButton(
                                onPressed: () =>
                                    Navigator.of(context).pop(false),
                                child: const Text('Cancelar'),
                              ),
                              TextButton(
                                onPressed: () {
                                  Navigator.of(context).pop(true);
                                  _deleteTaskList(list);
                                },
                                child: const Text('Eliminar',
                                    style: TextStyle(color: Colors.red)),
                              ),
                            ],
                          );
                        },
                      );
                      return confirmDelete ?? false;
                    }
                    return false;
                  },
                  background: Container(
                    color: Colors.amber,
                    alignment: Alignment.centerLeft,
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: const Icon(Icons.edit, color: Colors.white),
                  ),
                  secondaryBackground: Container(
                    color: Colors.red,
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: const Icon(Icons.delete, color: Colors.white),
                  ),
                  child: ListTile(
                    leading: const Icon(Icons.list),
                    title: Text(list),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => ListaTareas(
                            listaNombre: list,
                            todasLasTareas: widget.todasLasTareas,
                            onEdit: widget.onEdit,
                            onDelete: widget.onDelete,
                            onComplete: widget.onComplete,
                          ),
                        ),
                      );
                    },
                  ),
                )),
            ListTile(
              leading: const Icon(Icons.list),
              title: const Text('Sin lista'),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => TareasSinLista(
                      todasLasTareas: widget.todasLasTareas,
                      onEdit: widget.onEdit,
                      onDelete: widget.onDelete,
                      onComplete: widget.onComplete,
                    ),
                  ),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.add),
              title: const Text('Crear nueva lista'),
              onTap: () {
                _showCreateNewListDialog(context);
              },
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.check_circle),
              title: const Text('Tareas Completadas'),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => TareasCompletadas(
                      tareasCompletadas: widget.tareasCompletadas,
                      onTareaRestauradaCompletadas:
                          widget.onTareaRestauradaCompletadas,
                      onTareaEliminadaDefinitivamenteCompletadas:
                          widget.onTareaEliminadaDefinitivamenteCompletadas,
                    ),
                  ),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.delete),
              title: const Text('Papelera'),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => TareasBorradas(
                      tareasBorradas: widget.tareasBorradas,
                      onTareaRestauradaBorradas:
                          widget.onTareaRestauradaBorradas,
                      onTareaEliminadaDefinitivamenteBorradas:
                          widget.onTareaEliminadaDefinitivamenteBorradas,
                    ),
                  ),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.settings),
              title: const Text('Configuración'),
              onTap: () {
                Navigator.pop(context);

                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const ConfiguracionScreen(),
                  ),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.help_outline),
              title: const Text('Reiniciar tutorial'),
              onTap: () async {
                Navigator.pop(context);
                // Restablecer el estado del tutorial para mostrarlo nuevamente
                final prefs = await SharedPreferences.getInstance();
                await prefs.setBool('tutorial_completed', false);
                // Mostrar el tutorial
                widget.onReiniciarTutorial();
              },
            ),
          ],
        ),
      ),
    );
  }
}
