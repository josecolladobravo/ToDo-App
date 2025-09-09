import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:todo_app/dominio/tarea.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ChatBotScreen extends StatefulWidget {
  final List<Tarea> tareas;
  final List<Tarea> tareasCompletadas;
  final List<Tarea> tareasBorradas;

  const ChatBotScreen({
    super.key, 
    required this.tareas,
    this.tareasCompletadas = const [],
    this.tareasBorradas = const [],
  });

  @override
  State<ChatBotScreen> createState() => _ChatBotScreenState();
}

class _ChatBotScreenState extends State<ChatBotScreen> {
  final TextEditingController _textController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final List<Map<String, String>> _messages = [
    {
      'sender': 'bot',
      'text':
          '¡Hola! Soy Taski 🤖, tu asistente para tareas. ¿En qué puedo ayudarte hoy?'
    }
  ];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _generarContextoTareas();
    _loadMessages();
    _loadConversationHistory();
  }

  // Cargar mensajes guardados
  Future<void> _loadMessages() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final String? messagesJson = prefs.getString('chat_messages');

      if (messagesJson != null) {
        final List<dynamic> decoded = jsonDecode(messagesJson);
        setState(() {
          _messages.clear();
          _messages.addAll(decoded
              .map((item) => Map<String, String>.from(item as Map))
              .toList());
        });

        // Desplazar al final después de cargar
        Future.delayed(const Duration(milliseconds: 300), () {
          _scrollToBottom();
        });
      }
    } catch (e) {
      print('Error al cargar mensajes: $e');
    }
  }

  // Guardar mensajes actuales
  Future<void> _saveMessages() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final String messagesJson = jsonEncode(_messages);
      await prefs.setString('chat_messages', messagesJson);
    } catch (e) {
      print('Error al guardar mensajes: $e');
    }
  }

  // Cargar historial de conversación
  Future<void> _loadConversationHistory() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final String? historyJson = prefs.getString('conversation_history');

      if (historyJson != null) {
        final List<dynamic> decoded = jsonDecode(historyJson);
        setState(() {
          _conversationHistory.clear();
          _conversationHistory.addAll(decoded
              .map((item) => Map<String, dynamic>.from(item as Map))
              .toList());
        });
      }

      // Si el historial está vacío o no tiene el mensaje de sistema, se reinicia
      if (_conversationHistory.isEmpty) {
        _resetConversationHistory();
      } else if (_conversationHistory.first['role'] != 'system') {
        _resetConversationHistory();
      }
    } catch (e) {
      print('Error al cargar historial: $e');
      _resetConversationHistory();
    }
  }

  // Guardar historial de conversación
  Future<void> _saveConversationHistory() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final String historyJson = jsonEncode(_conversationHistory);
      await prefs.setString('conversation_history', historyJson);
    } catch (e) {
      print('Error al guardar historial: $e');
    }
  }

  // Reinicia el historial a su estado inicial
  void _resetConversationHistory() {
    setState(() {
      _conversationHistory.clear();
      _conversationHistory.add({
        'role': 'system',
        'content':
            'Eres un asistente útil de tareas pendientes que siempre responde en español. Usa tildes y caracteres españoles correctamente. No uses asteriscos (**) para dar énfasis; utiliza otras técnicas como emojis 📝. Utiliza el contexto proporcionado para dar respuestas más precisas y personalizadas sobre las tareas del usuario. Ayúdale a priorizar sus tareas, organizar su tiempo y dar consejos útiles sobre su planificación.'
      });
    });
    _saveConversationHistory();
  }

  // Método para limpiar el historial si el usuario lo desea
  void _clearChat() async {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Limpiar chat'),
        content: const Text(
            '¿Estás seguro de que quieres limpiar todo el historial de chat?'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
            },
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () async {
              setState(() {
                _messages.clear();
                _messages.add({
                  'sender': 'bot',
                  'text':
                      '¡Hola! Soy Taski 🤖, tu asistente para tareas. ¿En qué puedo ayudarte hoy?'
                });
              });

              _resetConversationHistory();

              await _saveMessages();
              Navigator.of(context).pop();
            },
            child: const Text('Limpiar'),
          ),
        ],
      ),
    );
  }

  // Método para desplazarse al final de la lista
  void _scrollToBottom() {
    Future.delayed(const Duration(milliseconds: 100), () {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }


  // Método para generar el contexto de tareas
  String _generarContextoTareas() {

    StringBuffer contexto = StringBuffer("Contexto de tareas del usuario:\n\n");

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    contexto.writeln(
        "Eres un asistente virtual dentro de una aplicación de gestión de tareas y te llamas Taski. "
        "Tu objetivo es ayudar al usuario a organizar y gestionar sus tareas de manera eficiente. "
        "Responde de forma breve, sin ser demasiado corta ni demasiado extensa. "
        "Usa saltos de línea para mejorar la legibilidad. "
        "Usa emoticonos para hacer la conversación más amigable. "
        "Hoy es ${now.day}/${now.month}/${now.year}.\n\n"
        "IMPORTANTE - ORDEN DE PRIORIDAD PARA RECOMENDAR TAREAS:\n"
        "1. Tareas VENCIDAS (cuanto más antigua, más prioritaria)\n"
        "2. Tareas para HOY (por orden de urgencia/importancia)\n"
        "3. Tareas IMPORTANTES y URGENTES (futuras)\n"
        "4. Tareas solo IMPORTANTES o solo URGENTES\n"
        "5. Tareas normales (futuras o sin fecha)\n\n");

    // Categorizar tareas
    List<Tarea> tareasVencidas = [];
    List<Tarea> tareasHoy = [];
    List<Tarea> tareasImportantesUrgentes = [];
    List<Tarea> tareasImportantesOUrgentes = [];
    List<Tarea> tareasNormales = [];

    
    for (int i = 0; i < widget.tareas.length; i++) {
      try {
        Tarea tarea = widget.tareas[i];
        
        if (tarea.fechaVencimiento != null) {
          final taskDate = DateTime(tarea.fechaVencimiento!.year,
              tarea.fechaVencimiento!.month, tarea.fechaVencimiento!.day);
          
          if (taskDate.isBefore(today)) {
            tareasVencidas.add(tarea);
          } else if (taskDate == today) {
            tareasHoy.add(tarea);
          } else {
            // Tarea futura - categorizar por importancia/urgencia
            if (tarea.isImportant && tarea.isUrgent) {
              tareasImportantesUrgentes.add(tarea);
            } else if (tarea.isImportant || tarea.isUrgent) {
              tareasImportantesOUrgentes.add(tarea);
            } else {
              tareasNormales.add(tarea);
            }
          }
        } else {
          // Sin fecha - categorizar por importancia/urgencia
          if (tarea.isImportant && tarea.isUrgent) {
            tareasImportantesUrgentes.add(tarea);
          } else if (tarea.isImportant || tarea.isUrgent) {
            tareasImportantesOUrgentes.add(tarea);
          } else {
            tareasNormales.add(tarea);       
          }
        }
      } catch (e) {
      }
    }

    // Ordenar tareas vencidas por fecha (más antigua primero)
    tareasVencidas.sort((a, b) {
      if (a.fechaVencimiento == null) return 1;
      if (b.fechaVencimiento == null) return -1;
      return a.fechaVencimiento!.compareTo(b.fechaVencimiento!);
    });

    // Mostrar tareas categorizadas
    contexto.writeln("=== TAREAS ORGANIZADAS POR PRIORIDAD ===\n");

    // 1. Tareas vencidas
    if (tareasVencidas.isNotEmpty) {
      contexto.writeln("TAREAS VENCIDAS (${tareasVencidas.length}) - MÁXIMA PRIORIDAD:");
      for (int i = 0; i < tareasVencidas.length; i++) {
        Tarea tarea = tareasVencidas[i];
        final diasVencida = today.difference(DateTime(tarea.fechaVencimiento!.year, 
            tarea.fechaVencimiento!.month, tarea.fechaVencimiento!.day)).inDays;
        contexto.writeln("${i + 1}. ${tarea.nombre} - VENCIDA HACE $diasVencida DÍAS");
        contexto.writeln("   Importante: ${tarea.isImportant ? 'Sí' : 'No'} | Urgente: ${tarea.isUrgent ? 'Sí' : 'No'}");
        if (tarea.notas.isNotEmpty) contexto.writeln("   Notas: ${tarea.notas}");
        contexto.writeln("");
      }
    }

    // 2. Tareas para hoy
    if (tareasHoy.isNotEmpty) {
      contexto.writeln("TAREAS PARA HOY (${tareasHoy.length}) - ALTA PRIORIDAD:");
      for (int i = 0; i < tareasHoy.length; i++) {
        Tarea tarea = tareasHoy[i];
        String hora = tarea.fechaVencimiento != null ? 
            " a las ${tarea.fechaVencimiento!.hour}:${tarea.fechaVencimiento!.minute.toString().padLeft(2, '0')}" : "";
        contexto.writeln("${i + 1}. ${tarea.nombre}$hora");
        contexto.writeln("   Importante: ${tarea.isImportant ? 'Sí' : 'No'} | Urgente: ${tarea.isUrgent ? 'Sí' : 'No'}");
        if (tarea.notas.isNotEmpty) contexto.writeln("   Notas: ${tarea.notas}");
        contexto.writeln("");
      }
    }

    // 3. Tareas importantes y urgentes
    if (tareasImportantesUrgentes.isNotEmpty) {
      contexto.writeln("TAREAS IMPORTANTES + URGENTES (${tareasImportantesUrgentes.length}):");
      for (int i = 0; i < tareasImportantesUrgentes.length; i++) {
        Tarea tarea = tareasImportantesUrgentes[i];
        String fecha = tarea.fechaVencimiento != null ? 
            " - Para: ${tarea.fechaVencimiento!.day}/${tarea.fechaVencimiento!.month}" : " - Sin fecha";
        contexto.writeln("${i + 1}. ${tarea.nombre}$fecha");
        if (tarea.notas.isNotEmpty) contexto.writeln("   Notas: ${tarea.notas}");
        contexto.writeln("");
      }
    }

    // 4. Tareas importantes O urgentes
    if (tareasImportantesOUrgentes.isNotEmpty) {
      contexto.writeln("TAREAS IMPORTANTES O URGENTES (${tareasImportantesOUrgentes.length}):");
      for (int i = 0; i < tareasImportantesOUrgentes.length; i++) {
        Tarea tarea = tareasImportantesOUrgentes[i];
        String tipo = tarea.isImportant ? "IMPORTANTE" : "URGENTE";
        String fecha = tarea.fechaVencimiento != null ? 
            " - Para: ${tarea.fechaVencimiento!.day}/${tarea.fechaVencimiento!.month}" : " - Sin fecha";
        contexto.writeln("${i + 1}. ${tarea.nombre} ($tipo)$fecha");
        if (tarea.notas.isNotEmpty) contexto.writeln("   Notas: ${tarea.notas}");
        contexto.writeln("");
      }
    }

    // 5. Tareas normales
    if (tareasNormales.isNotEmpty) {
      contexto.writeln("TAREAS NORMALES (${tareasNormales.length}):");
      for (int i = 0; i < tareasNormales.length; i++) {
        Tarea tarea = tareasNormales[i];
        String fecha = tarea.fechaVencimiento != null ? 
            " - Para: ${tarea.fechaVencimiento!.day}/${tarea.fechaVencimiento!.month}" : " - Sin fecha";
        contexto.writeln("${i + 1}. ${tarea.nombre}$fecha");
        if (tarea.notas.isNotEmpty) contexto.writeln("   Notas: ${tarea.notas}");
        contexto.writeln("");
      }
    }

    String contextoCompleto = contexto.toString();

    return contextoCompleto;
  }

  // Método para verificar conectividad
  Future<bool> _checkConnectivity() async {
    try {
      final response = await http.get(
        Uri.parse('https://www.google.com'),
        headers: {'User-Agent': 'todo_app/1.0'},
      ).timeout(const Duration(seconds: 5));
      
      return response.statusCode == 200;
    } catch (e) {
      print("Error de conectividad: $e");
      return false;
    }
  }

  final List<Map<String, dynamic>> _conversationHistory = [
    {
      'role': 'system',
      'content':
          'Eres un asistente útil de tareas pendientes que siempre responde en español. Usa tildes y caracteres españoles correctamente. No uses asteriscos (**) para dar énfasis; utiliza otras técnicas como emojis 📝. Utiliza el contexto proporcionado para dar respuestas más precisas y personalizadas sobre las tareas del usuario. Ayúdale a priorizar sus tareas, organizar su tiempo y dar consejos útiles sobre su planificación. IMPORTANTE: Cuando te pregunten cuántas tareas tiene el usuario, cuenta exactamente las tareas que aparecen listadas en el contexto. Cada tarea comienza con un guión (-) y tiene un nombre. Cuenta todas las tareas sin excepción.'
    }
  ];

  Future<String> _getChatGPTResponse(String userMessage,
      {String? contexto}) async {
    try {
      final apiKey = dotenv.env['OPENAI_API_KEY'];
      if (apiKey == null) {
        return "Error: No se encontró la clave API. Por favor, configura el archivo .env";
      }

      // Verificar conectividad antes de continuar
      final hasConnectivity = await _checkConnectivity();
      if (!hasConnectivity) {
        return "Sin conexión a internet\n\n";
      }

      setState(() {
        _isLoading = true;
      });

      // Preparar el mensaje con contexto si existe
      String mensajeCompleto = userMessage;
      if (contexto != null && contexto.isNotEmpty) {
        mensajeCompleto = "Contexto: $contexto\n\nPregunta: $userMessage";
      }

      // Agregar el mensaje del usuario al historial
      _conversationHistory.add({'role': 'user', 'content': mensajeCompleto});

      // Limitar el historial a los últimos 10 mensajes (más el mensaje del sistema)
      if (_conversationHistory.length > 11) {
        _conversationHistory.removeAt(1);
      }

      final response = await http.post(
        Uri.parse('https://api.openai.com/v1/chat/completions'),
        headers: {
          'Content-Type': 'application/json; charset=utf-8',
          'Authorization': 'Bearer $apiKey',
        },
        body: jsonEncode({
          'model': 'gpt-3.5-turbo',
          'messages': _conversationHistory,
          'max_tokens': 500,
          'temperature': 0.6,
          'top_p': 0.5,
        }),
      );

      final data = jsonDecode(utf8.decode(response.bodyBytes));

      if (response.statusCode == 200 &&
          data['choices'] != null &&
          data['choices'].isNotEmpty) {
        String respuesta = data['choices'][0]['message']['content'];

        // Añadir la respuesta del asistente al historial
        _conversationHistory.add({'role': 'assistant', 'content': respuesta});

        // Guardar historial actualizado
        await _saveConversationHistory();

        return respuesta;
      } else {
        return "Lo siento, hubo un problema al procesar tu solicitud. ${response.statusCode}: ${data['error']?['message'] ?? 'Error desconocido'}";
      }
    } catch (e) {
      print("Error detallado: $e");
      
      // Verificar tipo específico de error
      if (e.toString().contains('Failed host lookup')) {
        return "Error de conectividad: No se pudo conectar a OpenAI.\n\n"
            "Posibles soluciones:\n"
            "• Verifica tu conexión a internet\n"
            "• Si usas emulador, asegúrate que tenga acceso a internet\n"
            "• Intenta desde un dispositivo físico con datos móviles";
      } else if (e.toString().contains('SocketException')) {
        return "Error de red: Problema de conectividad.\n\n"
            "• Verifica tu conexión WiFi o datos móviles\n"
            "• Intenta cambiar de red";
      } else {
        return "Error inesperado: $e\n\n"
            "Intenta de nuevo en unos momentos.";
      }
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _handleSubmitted(String text) async {
    if (text.trim().isEmpty) return;

    _textController.clear();

    setState(() {
      _messages.add({'sender': 'user', 'text': text});
    });

    _scrollToBottom();

    // Generar contexto dinámico con las tareas actuales
    String contextoTareas = _generarContextoTareas();

    // Obtener respuesta de ChatGPT con el contexto
    String botResponse =
        await _getChatGPTResponse(text, contexto: contextoTareas);

// Eliminar los "**" de la respuesta del bot
    botResponse = botResponse.replaceAll('**', '');

    setState(() {
      _messages.add({'sender': 'bot', 'text': botResponse});
    });

    // Guardar mensajes después de recibir respuesta
    await _saveMessages();

    // Guardar historial de conversación
    await _saveConversationHistory();

    _scrollToBottom();
  }

  @override
  void dispose() {
    _textController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Taski 🤖',
          style: TextStyle(
            color: Theme.of(context).colorScheme.onPrimary,
          ),
        ),
        backgroundColor: Theme.of(context).primaryColor,
        iconTheme: IconThemeData(
          color: Theme.of(context).colorScheme.onPrimary,
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_outline),
            onPressed: _clearChat,
            tooltip: 'Limpiar chat',
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              itemCount: _messages.length,
              padding: const EdgeInsets.all(8.0),
              itemBuilder: (context, index) {
                final message = _messages[index];
                final isUserMessage = message['sender'] == 'user';

                return Align(
                  alignment: isUserMessage
                      ? Alignment.centerRight
                      : Alignment.centerLeft,
                  child: Container(
                    margin:
                        const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color:
                          isUserMessage ? Colors.blue[100] : Colors.grey[200],
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Text(
                      message['text'] ?? '',
                      style: const TextStyle(
                        color: Colors.black87,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          if (_isLoading)
            const Padding(
              padding: EdgeInsets.all(8.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2)),
                  SizedBox(width: 10),
                  Text('Pensando...'),
                ],
              ),
            ),
          
          const Divider(height: 1.0),
          Container(
            decoration: BoxDecoration(
              color: Theme.of(context).cardColor,
              boxShadow: const [
                BoxShadow(
                  color: Colors.black12,
                  blurRadius: 3,
                  offset: Offset(0, -2),
                ),
              ],
            ),
            padding:
                const EdgeInsets.symmetric(horizontal: 8.0, vertical: 10.0),
            child: Row(
              children: [
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.grey.shade200,
                      borderRadius: BorderRadius.circular(24.0),
                      border: Border.all(color: Colors.grey.shade300),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0),
                      child: TextField(
                        controller: _textController,
                        decoration: InputDecoration(
                          hintText: 'Escribe un mensaje...',
                          hintStyle: TextStyle(color: Colors.grey.shade500),
                          border: InputBorder.none,
                          contentPadding: const EdgeInsets.symmetric(vertical: 10.0),
                        ),
                        onSubmitted: _handleSubmitted,
                        maxLines: null,
                        textInputAction: TextInputAction.send,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8.0),
                Container(
                  decoration: BoxDecoration(
                    color: Theme.of(context).primaryColor,
                    shape: BoxShape.circle,
                  ),
                  child: IconButton(
                    icon: const Icon(Icons.send_rounded),
                    color: Theme.of(context).colorScheme.onPrimary,
                    onPressed: () => _handleSubmitted(_textController.text),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
