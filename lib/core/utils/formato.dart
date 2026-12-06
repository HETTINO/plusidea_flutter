const _meses = [
  'ene', 'feb', 'mar', 'abr', 'may', 'jun',
  'jul', 'ago', 'sep', 'oct', 'nov', 'dic',
];

String _dos(int n) => n.toString().padLeft(2, '0');

String formatoFecha(DateTime d) => '${_dos(d.day)}/${_dos(d.month)}/${d.year}';

/// Ejemplo: 06-dic
String formatoCorto(DateTime d) => '${_dos(d.day)}-${_meses[d.month - 1]}';

/// Ejemplo: 06 dic 2026
String formatoLargo(DateTime d) =>
    '${_dos(d.day)} ${_meses[d.month - 1]} ${d.year}';

/// [minutos] = minutos desde las 00:00 (por ejemplo 600 = 10:00).
String formatoHora(int minutos) => '${_dos(minutos ~/ 60)}:${_dos(minutos % 60)}';

/// "Hoy", "Mañana" o la fecha completa.
String etiquetaFecha(DateTime d) {
  final ahora = DateTime.now();
  final dias = DateTime.utc(d.year, d.month, d.day)
      .difference(DateTime.utc(ahora.year, ahora.month, ahora.day))
      .inDays;
  if (dias == 0) return 'Hoy';
  if (dias == 1) return 'Mañana';
  return formatoFecha(d);
}
