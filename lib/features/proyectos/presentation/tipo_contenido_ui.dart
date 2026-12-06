import 'package:flutter/material.dart';
import '../domain/entities/tipo_contenido.dart';

/// Color, emoji e ícono de cada tipo de contenido (los mismos de la app
/// nativa de Plusidea).
extension TipoContenidoUi on TipoContenido {
  String get emoji {
    switch (this) {
      case TipoContenido.reel:
        return '🎬';
      case TipoContenido.videoLargo:
        return '🎥';
      case TipoContenido.fotoPost:
        return '📷';
      case TipoContenido.historia:
        return '⏱️';
      case TipoContenido.unboxing:
        return '📦';
    }
  }

  Color get color {
    switch (this) {
      case TipoContenido.reel:
        return const Color(0xFFE91E63);
      case TipoContenido.videoLargo:
        return const Color(0xFF3F51B5);
      case TipoContenido.fotoPost:
        return const Color(0xFF009688);
      case TipoContenido.historia:
        return const Color(0xFFFF9800);
      case TipoContenido.unboxing:
        return const Color(0xFF795548);
    }
  }

  IconData get icono {
    switch (this) {
      case TipoContenido.reel:
        return Icons.movie_creation_outlined;
      case TipoContenido.videoLargo:
        return Icons.videocam_outlined;
      case TipoContenido.fotoPost:
        return Icons.photo_camera_outlined;
      case TipoContenido.historia:
        return Icons.auto_stories_outlined;
      case TipoContenido.unboxing:
        return Icons.inventory_2_outlined;
    }
  }
}

/// Colores del cuadro con las iniciales de la empresa.
const coloresAvatar = [
  Color(0xFFD81B60),
  Color(0xFF8E24AA),
  Color(0xFF5E35B1),
  Color(0xFF3949AB),
  Color(0xFF0277BD),
  Color(0xFF00897B),
  Color(0xFF388E3C),
  Color(0xFFE65100),
  Color(0xFFF4511E),
  Color(0xFF6D4C41),
  Color(0xFF546E7A),
  Color(0xFFC62828),
];

/// "Empresa Prueba" -> "EP"
String inicialesDe(String nombre) {
  final partes = nombre.split(' ').where((p) => p.trim().isNotEmpty).take(2);
  final texto = partes.map((p) => p.trim()[0].toUpperCase()).join();
  return texto.isEmpty ? '?' : texto;
}

/// Cuadro de color con las iniciales de la empresa.
class AvatarEmpresa extends StatelessWidget {
  const AvatarEmpresa({
    super.key,
    required this.nombre,
    required this.empresaId,
    this.tam = 48,
  });
  final String nombre;
  final int empresaId;
  final double tam;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: tam,
      height: tam,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: coloresAvatar[empresaId % coloresAvatar.length],
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        inicialesDe(nombre),
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}

/// Etiqueta de color con el emoji y el nombre del tipo.
class EtiquetaTipo extends StatelessWidget {
  const EtiquetaTipo({super.key, required this.tipo});
  final TipoContenido tipo;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: tipo.color,
        borderRadius: BorderRadius.circular(50),
      ),
      child: Text(
        '${tipo.emoji} ${tipo.etiqueta}',
        style: Theme.of(context)
            .textTheme
            .labelSmall
            ?.copyWith(color: Colors.white),
      ),
    );
  }
}
