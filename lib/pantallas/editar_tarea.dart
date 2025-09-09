import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:todo_app/dominio/tarea.dart';

class EditarTarea extends StatefulWidget {
  final Tarea tarea;

  const EditarTarea({super.key, required this.tarea});

  @override
  _EditarTareaState createState() => _EditarTareaState();
}

class _EditarTareaState extends State<EditarTarea> {
  final _formKey = GlobalKey<FormState>();
  late String _taskName;
  late bool _isImportant;
  late bool _isUrgent;
  late bool _hasDueDate;
  late DateTime? _dueDate;
  late String _taskList;
  late String _notes;
  
  late bool _hasReminder; 
  late DateTime _reminderTime; 

  List<String> _taskLists = [];
  @override
  void initState() {
    super.initState();
    _taskName = widget.tarea.nombre;
    _isImportant = widget.tarea.isImportant;
    _isUrgent = widget.tarea.isUrgent;
    _hasDueDate = widget.tarea.fechaVencimiento != null;
    _dueDate = widget.tarea.fechaVencimiento;
    _taskList = widget.tarea.lista ?? '';
    _notes = widget.tarea.notas;
    _hasReminder = widget.tarea.recordatorio != null;  
    _reminderTime = widget.tarea.recordatorio ?? DateTime.now();
    _loadTaskLists();
  }

  Future<void> _loadTaskLists() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _taskLists = prefs.getStringList('taskLists') ?? [];
      if (widget.tarea.lista == null || widget.tarea.lista!.isEmpty) {
        _taskList = '';
      } else if (_taskLists.isNotEmpty && _taskLists.contains(_taskList)) {
        // Si la lista de tareas contiene la lista de la tarea, se asigna
        _taskList = widget.tarea.lista!;
      } else {
        // Si la lista de tareas está vacía, la lista de la tarea estará vacía
        _taskList = '';
      }
    });
  }

  Future<void> _saveTaskLists() async {
    final prefs = await SharedPreferences.getInstance();
    prefs.setStringList('taskLists', _taskLists);
  }

  void _addNewTaskList(BuildContext context) {
    TextEditingController newListController = TextEditingController();
    FocusNode newListFocusNode = FocusNode();
    ValueNotifier<String?> errorText = ValueNotifier(null);

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('Añadir nueva lista',
              style: TextStyle(color: Theme.of(context).primaryColor)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: newListController,
                focusNode: newListFocusNode,
                decoration: InputDecoration(
                  hintText: 'Nombre de la nueva lista',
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
                onChanged: (value) {
                  errorText.value = null;
                },
              ),
              ValueListenableBuilder<String?>(
                valueListenable: errorText,
                builder: (context, value, child) {
                  return Visibility(
                    visible: value != null,
                    child: Padding(
                      padding: const EdgeInsets.only(top: 8.0),
                      child: Text(
                        value ?? '',
                        style: const TextStyle(color: Colors.red),
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
          actions: <Widget>[
            TextButton(
              child: Text('Cancelar',
                  style: TextStyle(color: Theme.of(context).primaryColor)),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
            TextButton(
              child: Text('Añadir',
                  style: TextStyle(color: Theme.of(context).primaryColor)),
              onPressed: () {
                String newListName = newListController.text.trim();
                if (newListName.isEmpty) {
                  errorText.value = 'Debes añadir un nombre';
                } else if (_taskLists.contains(newListName) ||
                    newListName == 'Sin lista') {
                  errorText.value = 'Ya existe una lista con ese nombre';
                } else {
                  setState(() {
                    _taskLists.add(newListName);
                    _taskList = newListName;
                  });
                  _saveTaskLists();
                  Navigator.of(context).pop();
                  errorText.value = null;
                }
              },
            ),
          ],
        );
      },
    );
    Future.delayed(const Duration(milliseconds: 100), () {
      newListFocusNode.requestFocus();
    });
  }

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

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now().subtract(const Duration(days: 30)),
      lastDate: DateTime(2101),
    );
    if (picked != null && picked != _dueDate) {
      setState(() {
        _dueDate = DateTime(
          picked.year,
          picked.month,
          picked.day,
          _dueDate?.hour ?? 0,
          _dueDate?.minute ?? 0,
        );
      });
      _selectTime(context);
    }
  }

  Future<void> _selectTime(BuildContext context) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_dueDate!),
    );
    if (picked != null) {
      setState(() {
        _dueDate = DateTime(
          _dueDate!.year,
          _dueDate!.month,
          _dueDate!.day,
          picked.hour,
          picked.minute,
        );
      });
    }
  }

  Future<void> _selectReminderTime(BuildContext context) async {
    final DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: _reminderTime,
      firstDate: DateTime.now(),
      lastDate: DateTime(2101),
    );

    if (pickedDate != null) {
      final TimeOfDay? pickedTime = await showTimePicker(
        context: context,
        initialTime: TimeOfDay.fromDateTime(_reminderTime),
      );

      if (pickedTime != null) {
        setState(() {
          _reminderTime = DateTime(
            pickedDate.year,
            pickedDate.month,
            pickedDate.day,
            pickedTime.hour,
            pickedTime.minute,
          );

          // Verificar si la fecha y hora seleccionadas son anteriores a la fecha y hora actuales
          if (_reminderTime.isBefore(DateTime.now())) {
            // Mostrar un mensaje de error si la fecha y hora son anteriores a la fecha y hora actuales
            showDialog(
              context: context,
              builder: (BuildContext context) {
                return AlertDialog(
                  title: const Text('Error'),
                  content: const Text(
                      'La fecha y hora del recordatorio no pueden ser anteriores a la fecha y hora actuales.'),
                  actions: <Widget>[
                    TextButton(
                      child: const Text('OK'),
                      onPressed: () {
                        Navigator.of(context).pop();
                        setState(() {
                          _reminderTime = DateTime.now();
                        });
                      },
                    ),
                  ],
                );
              },
            );
          }
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Editar Tarea',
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
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: TextFormField(
                  initialValue: _taskName,
                  decoration: InputDecoration(
                    labelText: 'Nombre',
                    labelStyle:
                        TextStyle(color: Theme.of(context).primaryColor),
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
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10.0),
                    ),
                  ),
                  onChanged: (value) {
                    setState(() {
                      _taskName = value;
                    });
                  },
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'El nombre de la tarea es obligatorio';
                    }
                    return null;
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: SwitchListTile(
                  title: Text('Importante',
                      style: TextStyle(color: Theme.of(context).primaryColor)),
                  value: _isImportant,
                  onChanged: (bool value) {
                    setState(() {
                      _isImportant = value;
                    });
                  },
                  activeThumbColor: Theme.of(context).primaryColor,
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: SwitchListTile(
                  title: Text('Urgente',
                      style: TextStyle(color: Theme.of(context).primaryColor)),
                  value: _isUrgent,
                  onChanged: (bool value) {
                    setState(() {
                      _isUrgent = value;
                    });
                  },
                  activeThumbColor: Theme.of(context).primaryColor,
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: DropdownButtonFormField<String>(
                  decoration: InputDecoration(
                    labelText: 'Lista de tareas',
                    labelStyle:
                        TextStyle(color: Theme.of(context).primaryColor),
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
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10.0),
                    ),                    floatingLabelBehavior: FloatingLabelBehavior.always,
                  ),
                  initialValue: (_taskList.isNotEmpty && _taskLists.contains(_taskList)
                      ? _taskList
                      : ''),
                  items: _taskLists.map((String list) {
                    return DropdownMenuItem<String>(
                      value: list,
                      child: Text(list),
                    );
                  }).toList()
                    ..addAll([
                      const DropdownMenuItem<String>(
                        value: '',
                        child: Text('Sin lista'),
                      ),
                      const DropdownMenuItem<String>(
                        value: 'Añadir nueva lista',
                        child: Text('Añadir nueva lista'),
                      ),
                    ]),
                  onChanged: (String? newValue) {
                    if (newValue == 'Añadir nueva lista') {
                      _addNewTaskList(context);
                    } else {
                      setState(() {
                        _taskList = newValue ?? '';
                      });
                    }
                  },
                  style: TextStyle(
                      color: Theme.of(context).primaryColor, fontSize: 16),
                  dropdownColor:
                      Theme.of(context).canvasColor,
                  icon: Icon(Icons.arrow_drop_down,
                      color: Theme.of(context).primaryColor),
                  iconSize: 24,
                  isExpanded: true,
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: TextFormField(
                  initialValue: _notes,
                  decoration: InputDecoration(
                    labelText: '¡Agrega notas!',
                    labelStyle:
                        TextStyle(color: Theme.of(context).primaryColor),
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
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10.0),
                    ),
                    alignLabelWithHint: true,
                  ),
                  onChanged: (value) {
                    setState(() {
                      _notes = value;
                    });
                  },
                  maxLines: 3,
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: SwitchListTile(
                  title: Text('Fecha de vencimiento',
                      style: TextStyle(color: Theme.of(context).primaryColor)),
                  value: _hasDueDate,
                  onChanged: (bool value) {
                    setState(() {
                      _hasDueDate = value;
                      if (_hasDueDate) {
                        _dueDate = DateTime.now();
                      } else {
                        _dueDate = null;
                      }
                    });
                  },
                  activeThumbColor: Theme.of(context).primaryColor,
                ),
              ),
              if (_hasDueDate)
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: TextFormField(
                    decoration: InputDecoration(
                      labelText: 'Fecha de vencimiento',
                      labelStyle:
                          TextStyle(color: Theme.of(context).primaryColor),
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
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10.0),
                      ),
                    ),
                    controller: TextEditingController(
                      text: _dueDate != null
                          ? '${_dueDate!.day} ${_getMonthName(_dueDate!.month)} ${_dueDate!.year} a las ${_dueDate!.hour}:${_dueDate!.minute.toString().padLeft(2, '0')}'
                          : '',
                    ),
                    readOnly: true,
                    onTap: () {
                      _selectDate(context);
                    },
                  ),                ),
              const SizedBox(height: 20),
              
              
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: SwitchListTile(
                  title: Text('Recordatorio',
                      style: TextStyle(color: Theme.of(context).primaryColor)),
                  value: _hasReminder,
                  onChanged: (bool value) {
                    setState(() {
                      _hasReminder = value;
                    });
                  },
                  activeThumbColor: Theme.of(context).primaryColor,
                ),
              ),
              if (_hasReminder)
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: TextFormField(
                    decoration: InputDecoration(
                      labelText: 'Recordatorio',
                      labelStyle:
                          TextStyle(color: Theme.of(context).primaryColor),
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
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10.0),
                      ),
                    ),
                    controller: TextEditingController(
                      text:
                          '${_reminderTime.day} ${_getMonthName(_reminderTime.month)} ${_reminderTime.year} a las ${_reminderTime.hour}:${_reminderTime.minute.toString().padLeft(2, '0')}',
                    ),
                    readOnly: true,
                    onTap: () {
                      _selectReminderTime(context);
                    },
                  ),
                ),
              
              const SizedBox(height: 20),
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor:
                        Theme.of(context).primaryColor, 
                    foregroundColor: Theme.of(context)
                        .colorScheme
                        .onPrimary, 
                  ),
                  onPressed: () {
                    if (_formKey.currentState!.validate()) {                  
                      bool hasChanges = widget.tarea.nombre != _taskName ||
                          widget.tarea.isImportant != _isImportant ||
                          widget.tarea.isUrgent != _isUrgent ||
                          widget.tarea.fechaVencimiento != _dueDate ||
                          widget.tarea.lista != _taskList ||
                          widget.tarea.notas != _notes ||
                          (_hasReminder && widget.tarea.recordatorio != _reminderTime) ||
                          (!_hasReminder && widget.tarea.recordatorio != null);

                      if (hasChanges) {
                        // Guardar la tarea
                        widget.tarea.nombre = _taskName;
                        widget.tarea.isImportant = _isImportant;
                        widget.tarea.isUrgent = _isUrgent;
                        widget.tarea.fechaVencimiento = _dueDate;
                        widget.tarea.lista = _taskList;
                        widget.tarea.notas = _notes;
                        // Actualizar el recordatorio
                        widget.tarea.recordatorio = _hasReminder ? _reminderTime : null;

                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            duration: const Duration(seconds: 2),
                            content: const Text(
                              'Tarea editada correctamente',
                              textAlign: TextAlign.center,
                              style: TextStyle(fontSize: 16.0),
                            ),
                            behavior: SnackBarBehavior.fixed,
                            backgroundColor:
                                Theme.of(context).colorScheme.secondary,
                          ),
                        );
                      }

                      // Cerrar el teclado
                      FocusScope.of(context).unfocus();
                      // Volver a la pantalla principal
                      Navigator.of(context).pop(widget.tarea);
                    }
                  },
                  child: const Text('Modificar'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
