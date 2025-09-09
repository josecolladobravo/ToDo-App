import 'package:uuid/uuid.dart';

class Tarea {
  String id;
  String nombre;
  bool isImportant;
  bool isUrgent;
  DateTime? fechaVencimiento; 
  DateTime? recordatorio;
  String? lista;
  String notas;
  bool completada;
  bool borrada;
  DateTime? fechaCompletada; 
  DateTime? fechaEliminada;
  int puntuacion;

  Tarea(
      {String? id,
      required this.nombre,
      required this.isImportant,
      required this.isUrgent,
      this.fechaVencimiento,
      this.recordatorio,
      required this.lista,
      required this.notas,
      this.completada = false,
      this.borrada = false,
      this.puntuacion = 0})
      : id = id ?? const Uuid().v4();

  factory Tarea.fromJson(Map<String, dynamic> json) {
    return Tarea(
      id: json['id'],
      nombre: json['nombre'],
      isImportant: json['isImportant'],
      isUrgent: json['isUrgent'],
      fechaVencimiento: json['fechaVencimiento'] != null
          ? DateTime.parse(json['fechaVencimiento'])
          : null,
      recordatorio: json['recordatorio'] != null
          ? DateTime.parse(json['recordatorio'])
          : null,
      lista: json['lista'],
      notas: json['notas'],
      completada: json['completada'],
      borrada: json['borrada'],
      puntuacion: json['puntuacion'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nombre': nombre,
      'isImportant': isImportant,
      'isUrgent': isUrgent,
      'fechaVencimiento': fechaVencimiento?.toIso8601String(),
      'recordatorio': recordatorio?.toIso8601String(),
      'lista': lista,
      'notas': notas,
      'completada': completada,
      'borrada': borrada,
      'puntuacion': puntuacion,
    };
  }
}
