import 'tipo_contenido.dart';

class Proyecto {
  final int id;
  final String titulo;
  final TipoContenido tipo;
  final int empresaId;
  final String empresaNombre;
  final int locacionId;
  final String locacionNombre;
  final String guion;
  final String materiales;
  final String tiempoEstimado;
  final String outfit;
  final double pagoAcordado;
  final String enlaceInspiracion;
  final DateTime fecha;
  final int horaInicio; // minutos desde las 00:00

  const Proyecto({
    this.id = 0,
    required this.titulo,
    required this.tipo,
    this.empresaId = 0,
    this.empresaNombre = '',
    this.locacionId = 0,
    this.locacionNombre = '',
    this.guion = '',
    this.materiales = '',
    this.tiempoEstimado = '',
    this.outfit = '',
    this.pagoAcordado = 0,
    this.enlaceInspiracion = '',
    required this.fecha,
    required this.horaInicio,
  });

  Proyecto copyWith({int? empresaId, int? locacionId}) => Proyecto(
        id: id,
        titulo: titulo,
        tipo: tipo,
        empresaId: empresaId ?? this.empresaId,
        empresaNombre: empresaNombre,
        locacionId: locacionId ?? this.locacionId,
        locacionNombre: locacionNombre,
        guion: guion,
        materiales: materiales,
        tiempoEstimado: tiempoEstimado,
        outfit: outfit,
        pagoAcordado: pagoAcordado,
        enlaceInspiracion: enlaceInspiracion,
        fecha: fecha,
        horaInicio: horaInicio,
      );
}