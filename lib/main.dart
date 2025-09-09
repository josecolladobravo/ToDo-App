import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'package:todo_app/dominio/tarea.dart';
import 'package:todo_app/pantallas/chatbot.dart';
import 'package:todo_app/servicios/notificacion_servicio.dart';
import 'package:todo_app/widgets/tarea_widget.dart';
import 'package:todo_app/pantallas/crear_tarea.dart';
import 'package:todo_app/pantallas/drawer.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:todo_app/pantallas/tutorial_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await dotenv.load(fileName: ".env");

  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();

  static _MyAppState of(BuildContext context) =>
      context.findAncestorStateOfType<_MyAppState>()!;
}

class _MyAppState extends State<MyApp> {
  ThemeMode _themeMode = ThemeMode.light;
  Color _primaryColor = Colors.blue;

  @override
  void initState() {
    super.initState();
    _cargarPreferencias();
  }

  Future<void> _cargarPreferencias() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _themeMode = prefs.getBool('modo_oscuro') == true
          ? ThemeMode.dark
          : ThemeMode.light;
      
      String colorTema = prefs.getString('color_tema') ?? 'Azul';
      _primaryColor = _obtenerColor(colorTema);
    });
  }

  // Método para cambiar el tema
  void setThemeMode(ThemeMode mode) {
    if (_themeMode == mode) return; 
    setState(() {
      _themeMode = mode;
    });
  }

  // Método para cambiar el color primario
  void setPrimaryColor(Color color) {
    if (_primaryColor == color) return;
    setState(() {
      _primaryColor = color;
    });
  }

  Color _obtenerColor(String nombreColor) {
    final Map<String, Color> coloresTema = {
      'Azul': Colors.blue,
      'Verde': Colors.green,
      'Rojo': Colors.red,
      'Morado': Colors.purple,
      'Naranja': Colors.orange,
      'Rosa': Colors.pink,
      'Indigo': Colors.indigo,
      'Cian': Colors.cyan,
    };
    return coloresTema[nombreColor] ?? Colors.blue;
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Todo App',
      theme: ThemeData(
        brightness: Brightness.light,
        primaryColor: _primaryColor,
        colorScheme: ColorScheme.fromSeed(
          seedColor: _primaryColor,
          brightness: Brightness.light,
        ),
        appBarTheme: AppBarTheme(
          backgroundColor: _primaryColor,
          foregroundColor: Colors.white,
        ),
        scaffoldBackgroundColor: Colors.grey[50],
        cardTheme: CardThemeData(
          color: Colors.white,
          shadowColor: Colors.grey.withOpacity(0.3),
        ),
      ),
      darkTheme: ThemeData(
        brightness: Brightness.dark,
        primaryColor: _primaryColor,
        colorScheme: ColorScheme.fromSeed(
          seedColor: _primaryColor,
          brightness: Brightness.dark,
        ),
        appBarTheme: AppBarTheme(
          backgroundColor: Colors.grey[900],
          foregroundColor: Colors.white,
        ),
        scaffoldBackgroundColor: Colors.grey[900],
        cardTheme: CardThemeData(
          color: Colors.grey[800],
          shadowColor: Colors.black.withOpacity(0.3),
        ),
      ),
      themeMode: _themeMode,
      home: const HomeScreen(),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final List<Tarea> _tareas = [];
  final List<Tarea> _tareasBorradas = [];    
  final List<Tarea> _tareasCompletadas = [];
  bool _mostrarImportantes = false;
  bool _mostrarUrgentes = false;
  bool _mostrarTodas = true;
  List<Tarea> _tareasFiltradas = [];

  @override
  void initState() {
    super.initState();
    _loadTareasFiltradas();
    _loadTareasBorradas();
    _loadTareasCompletadas();

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await NotificationService().initNotification();
      
      NotificationService().addListener(_showNotificationInApp);
      
      _programarNotificacionesExistentes();
      _checkIfShowTutorial();
    });
  }

  @override
  void dispose() {
    NotificationService().removeListener(_showNotificationInApp);
    super.dispose();
  }

  // Método para mostrar notificaciones en la app
  void _showNotificationInApp(String title, String body) {
    if (!mounted) {
      print('⚠️ Widget no montado, no se puede mostrar SnackBar');
      return;
    }
    
    try {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
              Text(body),
            ],
          ),
          duration: const Duration(seconds: 4),
          behavior: SnackBarBehavior.fixed,
          action: SnackBarAction(
            label: 'Cerrar',
            textColor: Colors.white,
            onPressed: () {
              ScaffoldMessenger.of(context).hideCurrentSnackBar();
            },
          ),
        ),
      );
    } catch (e) {
      print('Error mostrando SnackBar: $e');
    }
  }

  // Método para programar notificaciones para todas las tareas existentes
  void _programarNotificacionesExistentes() {
    for (var tarea in _tareas) {
      if (!tarea.completada && tarea.recordatorio != null) {
        NotificationService().programarNotificacionTarea(tarea);
      }
    }
  }

  Future<void> _checkIfShowTutorial() async {
    final prefs = await SharedPreferences.getInstance();
    final bool tutorialCompleted = prefs.getBool('tutorial_completed') ?? false;
    
    if (!tutorialCompleted) {
      // Mostrar la pantalla de tutorial
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (context) => TutorialScreen(
            onComplete: () {
              Navigator.of(context).pop();
            },
          ),
        ),
      );
    }
  }

  Future<void> _loadTareasBorradas() async {
    final prefs = await SharedPreferences.getInstance();
    final String? tareasString = prefs.getString('tareas_borradas');
    if (tareasString != null) {
      final List<dynamic> tareasJson = jsonDecode(tareasString);
      setState(() {
        _tareasBorradas
            .addAll(tareasJson.map((json) => Tarea.fromJson(json)).toList());
      });
    }
  }

  void _restaurarTareaBorrada(Tarea tarea) {
    setState(() {
      _tareasBorradas.remove(tarea);
      _tareas.add(tarea);
      _saveTareas();
      _saveTareasBorradas();
      _filtrarTareas();
      if (tarea.recordatorio != null) {
        NotificationService().programarNotificacionTarea(tarea);
      } 
    });

  }

  void _restaurarTareaCompletadas(Tarea tarea) {
    setState(() {
      _tareasCompletadas.remove(tarea);
      _tareas.add(tarea);
      _saveTareas();
      _saveTareasCompletadas();
      _filtrarTareas();
      if (tarea.recordatorio != null) {
        NotificationService().programarNotificacionTarea(tarea);
      }
    });
  }

  void _eliminarTareaDefinitivamenteBorradas(Tarea tarea) {
    setState(() {
      _tareasBorradas.remove(tarea);
      _saveTareas();
      _saveTareasBorradas();
      _filtrarTareas();
    });
  }

  void _eliminarTareaDefinitivamenteCompletadas(Tarea tarea) {
    setState(() {
      _tareasCompletadas.remove(tarea);
      _saveTareas();
      _saveTareasCompletadas();
      _filtrarTareas();
    });
  }

  Future<void> _loadTareasCompletadas() async {
    final prefs = await SharedPreferences.getInstance();
    final String? tareasString = prefs.getString('tareas_completadas');
    if (tareasString != null) {
      final List<dynamic> tareasJson = jsonDecode(tareasString);
      setState(() {
        _tareasCompletadas
            .addAll(tareasJson.map((json) => Tarea.fromJson(json)).toList());
      });
    }
  }

  Future<void> _saveTareasBorradas() async {
    final prefs = await SharedPreferences.getInstance();
    final String tareasString =
        jsonEncode(_tareasBorradas.map((tarea) => tarea.toJson()).toList());
    prefs.setString('tareas_borradas', tareasString);
  }

  Future<void> _saveTareasCompletadas() async {
    final prefs = await SharedPreferences.getInstance();
    final String tareasString =
        jsonEncode(_tareasCompletadas.map((tarea) => tarea.toJson()).toList());
    prefs.setString('tareas_completadas', tareasString);
  }

  Future<void> _loadTareasFiltradas() async {
    final prefs = await SharedPreferences.getInstance();
    final String? tareasString = prefs.getString('tareas');
    if (tareasString != null) {
      final List<dynamic> tareasJson = jsonDecode(tareasString);
      setState(() {
        _tareas.addAll(tareasJson.map((json) => Tarea.fromJson(json)).toList());
      });
      _filtrarTareas();
    }
  }

  Future<void> _saveTareas() async {
    final prefs = await SharedPreferences.getInstance();
    final String tareasString =
        jsonEncode(_tareas.map((tarea) => tarea.toJson()).toList());
    prefs.setString('tareas', tareasString);
  }

  void _ordenarPorNombreAsc() {
    setState(() {
      _tareasFiltradas.sort((a, b) => a.nombre.compareTo(b.nombre));
    });
  }

  void _ordenarPorNombreDesc() {
    setState(() {
      _tareasFiltradas.sort((a, b) => b.nombre.compareTo(a.nombre));
    });
  }

  void _ordenarPorFechaAsc() {
    setState(() {
      _tareasFiltradas.sort((a, b) => (a.fechaVencimiento ?? DateTime(0))
          .compareTo(b.fechaVencimiento ?? DateTime(0)));
    });
  }

  void _ordenarPorFechaDesc() {
    setState(() {
      _tareasFiltradas.sort((a, b) => (b.fechaVencimiento ?? DateTime(0))
          .compareTo(a.fechaVencimiento ?? DateTime(0)));
    });
  }

  void _filtrarTareas() {
    setState(() {
      if (_mostrarTodas) {
        // Si mostrarTodas está activado, se muestran todas las tareas
        _tareasFiltradas = List.from(_tareas);
      } else {
        // Si no, se aplica los filtros normales
        _tareasFiltradas = _tareas.where((tarea) {
          if (!_mostrarImportantes && !_mostrarUrgentes) {
            return tarea.isImportant == false &&
                tarea.isUrgent == false; 
          }
          if (_mostrarImportantes && _mostrarUrgentes) {
            return tarea.isImportant == true && tarea.isUrgent == true;
          }
          if (_mostrarImportantes && !_mostrarUrgentes) {
            return tarea.isImportant == true && tarea.isUrgent == false;
          }
          if (!_mostrarImportantes && _mostrarUrgentes) {
            return tarea.isImportant == false && tarea.isUrgent == true;
          }
          return false;
        }).toList();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'ToDo App',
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
          PopupMenuButton<String>(
            itemBuilder: (context) => [
              PopupMenuItem(
                value: 'nombre_asc',
                child: Row(
                  children: [
                    Icon(Icons.sort_by_alpha,
                        color: Theme.of(context).iconTheme.color),
                    const SizedBox(width: 12),
                    Text('Nombre Ascendente',
                        style: TextStyle(
                            fontWeight: FontWeight.w500,
                            color:
                                Theme.of(context).textTheme.bodyLarge?.color)),
                  ],
                ),
              ),
              PopupMenuItem(
                value: 'nombre_desc',
                child: Row(
                  children: [
                    Icon(Icons.sort_by_alpha,
                        color: Theme.of(context).iconTheme.color),
                    const SizedBox(width: 12),
                    Text('Nombre Descendente',
                        style: TextStyle(
                            fontWeight: FontWeight.w500,
                            color:
                                Theme.of(context).textTheme.bodyLarge?.color)),
                  ],
                ),
              ),
              PopupMenuItem(
                value: 'fecha_asc',
                child: Row(
                  children: [
                    Icon(Icons.date_range,
                        color: Theme.of(context).iconTheme.color),
                    const SizedBox(width: 12),
                    Text('Fecha Ascendente',
                        style: TextStyle(
                            fontWeight: FontWeight.w500,
                            color:
                                Theme.of(context).textTheme.bodyLarge?.color)),
                  ],
                ),
              ),
              PopupMenuItem(
                value: 'fecha_desc',
                child: Row(
                  children: [
                    Icon(Icons.date_range,
                        color: Theme.of(context).iconTheme.color),
                    const SizedBox(width: 12),
                    Text('Fecha Descendente',
                        style: TextStyle(
                            fontWeight: FontWeight.w500,
                            color:
                                Theme.of(context).textTheme.bodyLarge?.color)),
                  ],
                ),
              ),              PopupMenuItem(
                child: StatefulBuilder(
                  builder: (BuildContext context, StateSetter setState) {
                    return Column(
                      children: [
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4.0),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text('Mostrar todas',
                                  style: TextStyle(
                                      fontWeight: FontWeight.w500,
                                      color: Theme.of(context)
                                          .textTheme
                                          .bodyLarge
                                          ?.color)),
                              Switch(
                                value: _mostrarTodas,
                                onChanged: (value) {
                                  setState(() {
                                    _mostrarTodas = value;
                                    // Si se activa "mostrar todas", se desactivan los otros filtros
                                    if (value) {
                                      _mostrarImportantes = false;
                                      _mostrarUrgentes = false;
                                    }
                                  });
                                  this.setState(() {});
                                  _filtrarTareas();
                                },
                                activeThumbColor: Theme.of(context).primaryColor,
                              ),
                            ],
                          ),
                        ),
                        // Solo mostrar las opciones de filtro si "Mostrar todas" está desactivado
                        if (!_mostrarTodas) ...[
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 4.0),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text('Importantes',
                                    style: TextStyle(
                                        fontWeight: FontWeight.w500,
                                        color: Theme.of(context)
                                            .textTheme
                                            .bodyLarge
                                            ?.color)),
                                Switch(
                                  value: _mostrarImportantes,
                                  onChanged: (value) {
                                    setState(() {
                                      _mostrarImportantes = value;
                                    });
                                    this.setState(() {});
                                    _filtrarTareas();
                                  },
                                  activeThumbColor: Theme.of(context).primaryColor,
                                ),
                              ],
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 4.0),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text('Urgentes',
                                    style: TextStyle(
                                        fontWeight: FontWeight.w500,
                                        color: Theme.of(context)
                                            .textTheme
                                            .bodyLarge
                                            ?.color)),
                                Switch(
                                  value: _mostrarUrgentes,
                                  onChanged: (value) {
                                    setState(() {
                                      _mostrarUrgentes = value;
                                    });
                                    this.setState(() {});
                                    _filtrarTareas();
                                  },
                                  activeThumbColor: Theme.of(context).primaryColor,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    );
                  },
                ),
              ),
            ],
            onSelected: (valor) {
              if (valor == 'nombre_asc') {
                _ordenarPorNombreAsc();
              } else if (valor == 'nombre_desc') {
                _ordenarPorNombreDesc();
              } else if (valor == 'fecha_asc') {
                _ordenarPorFechaAsc();
              } else if (valor == 'fecha_desc') {
                _ordenarPorFechaDesc();
              }
            },
            icon: Icon(Icons.sort,
                color: Theme.of(context).colorScheme.onPrimary),
          ),
        ],
      ),
      drawer: AppDrawer(
        todasLasTareas: _tareas,
        tareasBorradas: _tareasBorradas,
        tareasCompletadas: _tareasCompletadas,
        onEdit: (editedTarea) {
          setState(() {
            int index = _tareas.indexWhere((t) => t.id == editedTarea.id);
            if (index != -1) {
              // Cancelar notificación existente
              NotificationService().cancelNotification(editedTarea.id.hashCode);

              _tareas[index] = editedTarea;
              _saveTareas();

              if (editedTarea.recordatorio != null) {
                NotificationService().programarNotificacionTarea(editedTarea);
              }
            }
            _filtrarTareas();
          });
        },
        onDelete: (deletedTarea) {
          
          setState(() {
            NotificationService().cancelNotification(deletedTarea.id.hashCode);

            _tareasBorradas.add(deletedTarea);
            _tareas.removeWhere((t) => t.id == deletedTarea.id);
            _saveTareas();
            _saveTareasBorradas();
            _filtrarTareas(); 
          });
        },
        onComplete: (completedTarea) {
          
          setState(() {


            int tareaIndex =
                _tareas.indexWhere((t) => t.id == completedTarea.id);
            if (tareaIndex != -1) {
              // se marca la tarea como completada
              _tareas[tareaIndex].completada = true;
              // se agrega la tarea a la lista de completadas
              _tareasCompletadas.add(_tareas[tareaIndex]);
              _tareas.removeAt(tareaIndex);
              _saveTareas();
              _saveTareasCompletadas();
              NotificationService()
                  .cancelNotification(_tareasCompletadas.last.id.hashCode);
            }
            _filtrarTareas();
          });
        },
        onTareaRestauradaBorradas: _restaurarTareaBorrada,
        onTareaRestauradaCompletadas: _restaurarTareaCompletadas,
        onTareaEliminadaDefinitivamenteBorradas:
            _eliminarTareaDefinitivamenteBorradas,
        onTareaEliminadaDefinitivamenteCompletadas:
            _eliminarTareaDefinitivamenteCompletadas,
        onReiniciarTutorial: () {
          _checkIfShowTutorial();
        },
      ),
      floatingActionButton: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          const SizedBox(height: 8),
          const SizedBox(height: 8),
          FloatingActionButton(
            heroTag: 'chatButton',
            onPressed: () {
              
              Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (context) => ChatBotScreen(
                          tareas: _tareas,
                        )),
              );
            },
            child: const Icon(Icons.smart_toy), 
          ),
          const SizedBox(height: 8),
          FloatingActionButton(
            heroTag: 'addButton',
            onPressed: () async {
              final nuevaTarea = await Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (context) => CrearTarea(tareas: _tareas)),
              );
              if (nuevaTarea != null) {
                setState(() {
                  _tareas.add(nuevaTarea);
                  _saveTareas();
                  _filtrarTareas();
                });
                
                
                // Programar notificación para la nueva tarea
                if (nuevaTarea.recordatorio != null) {
                  NotificationService().programarNotificacionTarea(nuevaTarea);
                } 
              }
            },
            child: const Icon(Icons.add),
          ),
        ],
      ),
      body: ListView.builder(
        itemCount: _tareasFiltradas.length,
        itemBuilder: (context, index) {
          final tarea = _tareasFiltradas[index];
          return TareaWidget(
            tarea: tarea,
            onEdit: (editedTarea) {
              setState(() {
                NotificationService()
                    .cancelNotification(editedTarea.id.hashCode);
                int tareaIndex =
                    _tareas.indexWhere((t) => t.id == editedTarea.id);
                if (tareaIndex != -1) {
                  NotificationService()
                      .cancelNotification(editedTarea.id.hashCode);
                  _tareas[tareaIndex] = editedTarea;
                  _saveTareas();

                  if (editedTarea.recordatorio != null) {
                    NotificationService()
                        .programarNotificacionTarea(editedTarea);
                  }
                }
                _filtrarTareas();
              });
            },
            onDelete: (deletedTarea) {
              
              setState(() {
                NotificationService()
                    .cancelNotification(deletedTarea.id.hashCode);
                _tareasBorradas.add(deletedTarea);
                _tareas.removeWhere((t) => t.id == deletedTarea.id);
                _saveTareas();
                _saveTareasBorradas();
                _filtrarTareas();
              });
            },
            onComplete: (completedTarea) {
              
              setState(() {

                int tareaIndex =
                    _tareas.indexWhere((t) => t.id == completedTarea.id);
                if (tareaIndex != -1) {
                  // se actualiza el atributo completada a true
                  _tareas[tareaIndex].completada = true;
                  // se agrega la tarea actualizada a la lista de completadas
                  _tareasCompletadas.add(_tareas[tareaIndex]);
                  _tareas.removeAt(tareaIndex);
                  _saveTareas();
                  _saveTareasCompletadas();
                  NotificationService()
                      .cancelNotification(_tareasCompletadas.last.id.hashCode);
                }
                _filtrarTareas();
              });
            },
          );
        },
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
    );
  }
}
