enum TipoContenido {
  reel('REEL', 'Reel'),
  videoLargo('VIDEO_LARGO', 'Video largo'),
  fotoPost('FOTO_POST', 'Foto/Post'),
  historia('HISTORIA', 'Historia'),
  unboxing('UNBOXING', 'Unboxing');

  const TipoContenido(this.codigo, this.etiqueta);
  final String codigo;
  final String etiqueta;

  static TipoContenido desdeCodigo(String c) =>
      values.firstWhere((t) => t.codigo == c, orElse: () => reel);
}