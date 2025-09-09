import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:todo_app/main.dart';
import 'package:todo_app/servicios/notificacion_servicio.dart';

class ConfiguracionScreen extends StatefulWidget {
  const ConfiguracionScreen({super.key});

  @override
  _ConfiguracionScreenState createState() => _ConfiguracionScreenState();
}

class _ConfiguracionScreenState extends State<ConfiguracionScreen> {
  bool _modoOscuro = false;
  bool _notificacionesActivas = true;
  bool _sonidosActivos = true;
  String _colorTema = 'Azul';
  bool _isLoading = true;

  final Map<String, Color> _coloresTema = {
    'Azul': Colors.blue,
    'Verde': Colors.green,
    'Rojo': Colors.red,
    'Morado': Colors.purple,
    'Naranja': Colors.orange,
    'Rosa': Colors.pink,
    'Indigo': Colors.indigo,
    'Cian': Colors.cyan,
  };

  @override
  void initState() {
    super.initState();
    _cargarPreferencias();
  }
  
  Future<void> _cargarPreferencias() async {
    final prefs = await SharedPreferences.getInstance();
    // obtener los valores usando variables temporales pero sin actualizar el estado aún
    final modoOscuro = prefs.getBool('modo_oscuro') ?? false;
    final notificacionesActivas = prefs.getBool('notificaciones_activas') ?? true;
    final sonidosActivos = prefs.getBool('sonidos_activos') ?? true;
    final colorTema = prefs.getString('color_tema') ?? 'Azul';
    
    // Ahora se actualiza el estado una sola vez con todos los valores
    if (mounted) {
      setState(() {
        _modoOscuro = modoOscuro;
        _notificacionesActivas = notificacionesActivas;
        _sonidosActivos = sonidosActivos;
        _colorTema = colorTema;
        _isLoading = false;
      });
    }
  }
  
  Future<void> _guardarModoOscuro(bool value) async {
    
    setState(() {
      _modoOscuro = value;
    });
    
    MyApp.of(context).setThemeMode(value ? ThemeMode.dark : ThemeMode.light);
    
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('modo_oscuro', value);
  }
  
  Future<void> _guardarNotificaciones(bool value) async {
    
    setState(() {
      _notificacionesActivas = value;
    });
    
    
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('notificaciones_activas', value);
    
    // Gestionar notificaciones
    if (value) {
      // Solicitar permisos de notificación
      final notificationService = NotificationService();
      await notificationService.initNotification();
      print('Notificaciones activadas');
    } else {
      // Cancelar todas las notificaciones si se desactivan
      await NotificationService().cancelAllNotifications();
      print('Notificaciones desactivadas');
    }
  }
  
  Future<void> _guardarSonidos(bool value) async {
    // Primero actualiza la UI
    setState(() {
      _sonidosActivos = value;
    });
    
    
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('sonidos_activos', value);
  }
  
  Future<void> _guardarColorTema(String colorName) async {
    final Color color = _coloresTema[colorName]!;
    
    setState(() {
      _colorTema = colorName;
    });
    
    MyApp.of(context).setPrimaryColor(color);
    
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('color_tema', colorName);
  }

  void _mostrarSeleccionColor() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(
            'Selecciona un color',
            style: TextStyle(color: Theme.of(context).primaryColor),
          ),
          content: SizedBox(
            width: double.maxFinite,
            child: GridView.builder(
              shrinkWrap: true,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 4,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
              ),
              itemCount: _coloresTema.length,
              itemBuilder: (context, index) {
                final String colorName = _coloresTema.keys.elementAt(index);
                final Color color = _coloresTema[colorName]!;
                return GestureDetector(
                  onTap: () {
                    
                    Navigator.of(context).pop();
              
                    _guardarColorTema(colorName);
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    decoration: BoxDecoration(
                      color: color,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: _colorTema == colorName
                            ? Colors.white
                            : Colors.transparent,
                        width: 3,
                      ),
                      boxShadow: _colorTema == colorName
                          ? [
                              BoxShadow(
                                color: color.withOpacity(0.5),
                                blurRadius: 10,
                                spreadRadius: 2,
                              )
                            ]
                          : null,
                    ),
                    child: _colorTema == colorName
                        ? const Icon(Icons.check, color: Colors.white)
                        : null,
                  ),
                );
              },
            ),
          ),
          actions: <Widget>[
            TextButton(
              child: Text(
                'Cancelar',
                style: TextStyle(color: Theme.of(context).primaryColor),
              ),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Configuración',
          style: TextStyle(
            color: Theme.of(context).colorScheme.onPrimary,
          ),
        ),
        backgroundColor: Theme.of(context).primaryColor,
        iconTheme: IconThemeData(
          color: Theme.of(context).colorScheme.onPrimary,
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSectionHeader('Apariencia'),
                  Card(
                    elevation: 2,
                    margin: const EdgeInsets.only(bottom: 16),
                    child: Column(
                      children: [                  
                        AnimatedSwitcher(
                          duration: const Duration(milliseconds: 300),
                          child: SwitchListTile(
                            key: ValueKey<bool>(_modoOscuro),
                            title: const Text('Modo oscuro'),
                            subtitle: const Text('Cambia entre tema claro y oscuro'),
                            value: _modoOscuro,
                            activeThumbColor: Theme.of(context).primaryColor,
                            onChanged: _guardarModoOscuro,
                            secondary: AnimatedSwitcher(
                              duration: const Duration(milliseconds: 300),
                              transitionBuilder: (Widget child, Animation<double> animation) {
                                return ScaleTransition(scale: animation, child: child);
                              },
                              child: Icon(
                                _modoOscuro ? Icons.dark_mode : Icons.light_mode,
                                key: ValueKey<bool>(_modoOscuro),
                                color: _modoOscuro ? Colors.amber : null,
                              ),
                            ),
                          ),
                        ),
                        const Divider(height: 1),                  
                        ListTile(
                          leading: AnimatedSwitcher(
                            duration: const Duration(milliseconds: 300),
                            child: Icon(
                              Icons.color_lens,
                              key: ValueKey<String>(_colorTema),
                              color: _coloresTema[_colorTema],
                            ),
                          ),
                          title: const Text('Color del tema'),
                          subtitle: Text(_colorTema),
                          trailing: AnimatedContainer(
                            duration: const Duration(milliseconds: 300),
                            width: 24,
                            height: 24,
                            decoration: BoxDecoration(
                              color: _coloresTema[_colorTema],
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: _coloresTema[_colorTema]!.withOpacity(0.5),
                                  blurRadius: 8,
                                  spreadRadius: 1,
                                ),
                              ],
                            ),
                          ),
                          onTap: _mostrarSeleccionColor,
                        ),
                      ],
                    ),
                  ),


                  _buildSectionHeader('Notificaciones'),
                  Card(
                    elevation: 2,
                    margin: const EdgeInsets.only(bottom: 16),
                    child: SwitchListTile(
                      title: const Text('Activar notificaciones'),
                      subtitle: const Text('Recibe alertas sobre tus tareas'),
                      value: _notificacionesActivas,
                      onChanged: _guardarNotificaciones,
                      secondary: const Icon(Icons.notifications),
                    ),
                  ),


                  _buildSectionHeader('Sonidos'),
                  Card(
                    elevation: 2,
                    margin: const EdgeInsets.only(bottom: 16),
                    child: SwitchListTile(
                      title: const Text('Sonidos de la aplicación'),
                      subtitle: const Text('Activa o desactiva los sonidos'),
                      value: _sonidosActivos,
                      onChanged: _guardarSonidos,
                      secondary: const Icon(Icons.volume_up),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
  
  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 8, bottom: 8),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: Theme.of(context).primaryColor,
        ),
      ),
    );
  }
}
