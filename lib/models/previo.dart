import 'package:hive_flutter/hive_flutter.dart';

part 'previo.g.dart';

@HiveType(typeId: 0)
class Previo extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String referencia;

  @HiveField(2)
  DateTime fecha;

  @HiveField(3)
  String observaciones;

  @HiveField(4)
  List<String> fotos;

  Previo({
    required this.id,
    required this.referencia,
    required this.fecha,
    this.observaciones = '',
    this.fotos = const [],
  });

  factory Previo.nuevo(String referencia, String observaciones) {
    return Previo(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      referencia: referencia,
      fecha: DateTime.now(),
      observaciones: observaciones,
    );
  }
}