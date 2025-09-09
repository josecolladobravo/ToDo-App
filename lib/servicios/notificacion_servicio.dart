import 'dart:convert';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:todo_app/dominio/tarea.dart';

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _notifications = FlutterLocalNotificationsPlugin();
  bool _isInitialized = false;

  
  final List<Function(String title, String body)> _listeners = [];

  void addListener(Function(String title, String body) listener) {
    if (!_listeners.contains(listener)) {
      _listeners.add(listener);
    }
  }

  void removeListener(Function(String title, String body) listener) {
    _listeners.remove(listener);
  }

  Future<void> initNotification() async {
    if (_isInitialized) {
      return;
    }

    try {
      
      tz_data.initializeTimeZones();
      tz.setLocalLocation(tz.getLocation('Europe/Madrid'));  


      
      const AndroidInitializationSettings androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');

      
      const DarwinInitializationSettings iosSettings = DarwinInitializationSettings(
        requestAlertPermission: true,
        requestBadgePermission: true,
        requestSoundPermission: true,
      );

      
      const InitializationSettings settings = InitializationSettings(
        android: androidSettings,
        iOS: iosSettings,
      );

      
      await _notifications.initialize(
        settings,
        onDidReceiveNotificationResponse: _onNotificationTapped,
      );

      
      await _requestPermissions();

      _isInitialized = true;
      
      
      
      await _showPendingNotifications();
      
    } catch (e) {
      _isInitialized = false;
    }
  }

  Future<void> _requestPermissions() async {
    final androidImplementation = _notifications.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
    
    if (androidImplementation != null) {
      
      
      final bool? granted = await androidImplementation.requestNotificationsPermission();
      print(' Permisos de notificación: ${granted ?? false}');
      
      
      final bool? exactAlarms = await androidImplementation.requestExactAlarmsPermission();
      print('Permisos de alarmas exactas: ${exactAlarms ?? false}');
      
  
      final bool? canSchedule = await androidImplementation.canScheduleExactNotifications();
      print('Puede programar notificaciones exactas: ${canSchedule ?? false}');
      
      if (!(canSchedule ?? false)) {
        print('Los permisos de alarmas exactas son necesarios para notificaciones programadas');
        print('Por favor, habilita "Alarmas y recordatorios" en la configuración de la app');
      }
    }
  }

  Future<void> _onNotificationTapped(NotificationResponse response) async {
    
    
    try {
      if (response.payload != null && response.payload!.isNotEmpty) {
        final data = json.decode(response.payload!);
        final String title = data['title'] ?? 'Notificación';
        final String body = data['body'] ?? '';
        
        
        // Usar un delay para asegurar que la app esté completamente cargada
        Future.delayed(const Duration(milliseconds: 100), () {
          for (var listener in _listeners) {
            try {
              listener(title, body);
            } catch (e) {
              print('Error en listener: $e');
            }
          }
        });
      }
      
      print('Notificación procesada sin navegación');
      
    } catch (e) {
      print('Error procesando notificación: $e');
    }
  }

  Future<void> showNotification({
    required String title,
    required String body,
    int id = 0,
  }) async {
    if (!_isInitialized) {
      await initNotification();
      if (!_isInitialized) return;
    }

    
    final prefs = await SharedPreferences.getInstance();
    final bool notificacionesActivas = prefs.getBool('notificaciones_activas') ?? true;
    
    if (!notificacionesActivas) {
      
      return;
    }

    const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
      'todo_channel',
      'Recordatorios de Tareas',
      channelDescription: 'Notificaciones para recordatorios de tareas',
      importance: Importance.high,
      priority: Priority.high,
      showWhen: true,
      enableVibration: true,
      playSound: true,
      icon: '@mipmap/ic_launcher',
    );

    const NotificationDetails details = NotificationDetails(android: androidDetails);

    await _notifications.show(id, title, body, details);
    
    for (var listener in _listeners) {
      listener(title, body);
    }
  }

  Future<void> scheduleNotificationForTask({
    required String id,
    required String title,
    required String body,
    required DateTime scheduledDate,
  }) async {
    if (!_isInitialized) {
     
      await initNotification();
      if (!_isInitialized) return;
    }

    final prefs = await SharedPreferences.getInstance();
    final bool notificacionesActivas = prefs.getBool('notificaciones_activas') ?? true;
    
    if (!notificacionesActivas) {
     
      return;
    }
    
    if (scheduledDate.isBefore(DateTime.now())) {
      
      return;
    }

    const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
      'scheduled_todo_channel',
      'Recordatorios Programados',
      channelDescription: 'Notificaciones programadas para tareas',
      importance: Importance.high,
      priority: Priority.high,
      showWhen: true,
      enableVibration: true,
      playSound: true,
      enableLights: true,
      icon: '@mipmap/ic_launcher',
    );

    const NotificationDetails details = NotificationDetails(android: androidDetails);

    try {      
      await _notifications.zonedSchedule(
        id.hashCode,
        title,
        body,
        tz.TZDateTime.from(scheduledDate, tz.local),
        details,
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
        payload: json.encode({
          'taskId': id,
          'title': title,
          'body': body,
        }),
      );

      await _showPendingNotifications();

    } catch (e) {
      print(' Error programando notificación: $e');
    }
  }

  Future<void> programarNotificacionTarea(Tarea tarea) async {
    
    if (tarea.recordatorio == null) {
      return;
    }
    if (tarea.recordatorio!.isBefore(DateTime.now())) {
      return;
    }

    await scheduleNotificationForTask(
      id: tarea.id,
      title: '📋 Recordatorio de tarea',
      body: tarea.nombre,
      scheduledDate: tarea.recordatorio!,
    );
    
    print('Notificación PUSH REAL programada exitosamente para "${tarea.nombre}"');
  }

  Future<void> cancelNotification(int id) async {
    await _notifications.cancel(id);
    print(' Notificación REAL cancelada: ID $id');
  }

  Future<void> cancelAllNotifications() async {
    await _notifications.cancelAll();
    print('Todas las notificaciones REALES canceladas');
  }

  Future<void> cancelNotificationForTask(String taskId) async {
    await cancelNotification(taskId.hashCode);
  }

  Future<List<PendingNotificationRequest>> getPendingNotifications() async {
    return await _notifications.pendingNotificationRequests();
  }

  Future<void> _showPendingNotifications() async {
    try {
      print('Consultando notificaciones pendientes del sistema...');
      final pending = await _notifications.pendingNotificationRequests();
      print('Notificaciones REALES pendientes encontradas: ${pending.length}');
      
      if (pending.isEmpty) {
        print('No hay notificaciones pendientes en el sistema');
      } else {
        for (var notification in pending) {
          print('   - ID: ${notification.id}');
          print('   - Título: ${notification.title}');
          print('   - Cuerpo: ${notification.body}');
          print('   - Payload: ${notification.payload}');
        }
      }
    } catch (e) {
      print(' Error consultando notificaciones pendientes: $e');
    }
  }

 
  Future<List<Map<String, dynamic>>> getScheduledNotifications() async {
    final pending = await getPendingNotifications();
    
    List<Map<String, dynamic>> result = [];
    for (var notification in pending) {
      result.add({
        'id': notification.id,
        'title': notification.title ?? 'Sin título',
        'body': notification.body ?? 'Sin descripción',
        'scheduledDate': DateTime.now().millisecondsSinceEpoch,
      });
    }
    
    print('Lista de notificaciones REALES programadas (${result.length}):');
    for (var notification in result) {
      print('   - ${notification['title']}');
    }
    
    return result;
  }

  
  Future<void> checkPendingNotifications() async {
    await _showPendingNotifications();
  }

  
  Future<Map<String, bool>> checkAndRequestPermissions() async {
    final androidImplementation = _notifications.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
    
    Map<String, bool> permissionStatus = {
      'notifications': false,
      'exactAlarms': false,
      'canSchedule': false,
    };
    
    if (androidImplementation != null) {
      print('Verificando permisos actuales...');
      
      
      final bool? notificationsEnabled = await androidImplementation.areNotificationsEnabled();
      final bool? canSchedule = await androidImplementation.canScheduleExactNotifications();
      
      permissionStatus['notifications'] = notificationsEnabled ?? false;
      permissionStatus['canSchedule'] = canSchedule ?? false;
      
      print('Permisos actuales:');
      print('  - Notificaciones: ${permissionStatus['notifications']}');
      print('  - Alarmas exactas: ${permissionStatus['canSchedule']}');
      
       
      if (!(notificationsEnabled ?? false)) {
        print('Solicitando permisos de notificación...');
        final bool? granted = await androidImplementation.requestNotificationsPermission();
        permissionStatus['notifications'] = granted ?? false;
      }
      
      if (!(canSchedule ?? false)) {
        print(' Solicitando permisos de alarmas exactas...');
        final bool? exactAlarms = await androidImplementation.requestExactAlarmsPermission();
        permissionStatus['exactAlarms'] = exactAlarms ?? false;
        
        
        final bool? canScheduleAfter = await androidImplementation.canScheduleExactNotifications();
        permissionStatus['canSchedule'] = canScheduleAfter ?? false;
      }
      
      print('Permisos finales:');
      print('  - Notificaciones: ${permissionStatus['notifications']}');
      print('  - Alarmas exactas: ${permissionStatus['canSchedule']}');
      
      if (!permissionStatus['canSchedule']!) {
        print('IMPORTANTE: Ve a Configuración > Aplicaciones > todo_app > Alarmas y recordatorios');
        print('Y habilita manualmente "Permitir configurar alarmas y recordatorios"');
      }
    }
    
    return permissionStatus;
  }

  Future<bool> areNotificationsAllowed() async {
    if (!_isInitialized) return false;
    
    final androidImplementation = _notifications.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
    
    if (androidImplementation != null) {
      final bool? granted = await androidImplementation.areNotificationsEnabled();
      return granted ?? false;
    }
    
    return true;
  }
}
