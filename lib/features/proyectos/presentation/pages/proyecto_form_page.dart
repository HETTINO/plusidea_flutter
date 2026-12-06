import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../../core/state/view_state.dart';
import '../../../../core/utils/formato.dart';
import '../../../../core/utils/validadores.dart';
import '../../../../core/widgets/campo_plus.dart';
import '../../../../core/widgets/estado_vista.dart';
import '../../../empresas/domain/repositories/empresa_repository.dart';
import '../../../locaciones/domain/repositories/locacion_repository.dart';
import '../../domain/entities/proyecto.dart';
import '../../domain/entities/tipo_contenido.dart';
import '../../domain/repositories/proyecto_repository.dart';
import '../../domain/usecases/actualizar_proyecto.dart';
import '../../domain/usecases/crear_proyecto.dart';
import '../tipo_contenido_ui.dart';
import '../viewmodels/proyecto_form_view_model.dart';

/// Formulario para crear un proyecto o, si se indica [id], para editarlo.
class ProyectoFormPage extends StatelessWidget {
  const ProyectoFormPage({super.key, this.id});
  final int? id;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<ProyectoFormViewModel>(
      create: (c) => ProyectoFormViewModel(
        c.read<EmpresaRepository>(),
        c.read<LocacionRepository>(),
        c.read<ProyectoRepository>(),
        c.read<CrearProyecto>(),
        c.read<ActualizarProyecto>(),
        idEdicion: id,
      )..cargarMaestras(),
      child: const _FormView(),
    );
  }
}

class _FormView extends StatefulWidget {
  const _FormView();

  @override
  State<_FormView> createState() => _FormViewState();
}

class _FormViewState extends State<_FormView> {
  // Valor especial de los selectores para "crear una nueva".
  static const _nueva = -1;

  final _formKey = GlobalKey<FormState>();
  final _titulo = TextEditingController();
  final _nuevaEmpresa = TextEditingController();
  final _nuevaLocacion = TextEditingController();
  final _direccion = TextEditingController();
  final _tiempo = TextEditingController();
  final _guion = TextEditingController();
  final _materiales = TextEditingController();
  final _outfit = TextEditingController();
  final _enlace = TextEditingController();
  final _pago = TextEditingController();

  TipoContenido _tipo = TipoContenido.reel;
  int? _empresaSel;
  int? _locacionSel;
  bool _faltaEmpresa = false;
  bool _faltaLocacion = false;
  late DateTime _fecha;
  late int _hora; // minutos desde las 00:00
  late final ProyectoFormViewModel _vm;
  bool _precargado = false;

  @override
  void initState() {
    super.initState();
    // Valores iniciales: la próxima hora en punto (o mañana a las 9:00 si ya
    // no queda día hoy). Nunca se parte de una fecha u hora pasada.
    final ahora = DateTime.now();
    if (ahora.hour >= 23) {
      _fecha = DateTime(ahora.year, ahora.month, ahora.day + 1);
      _hora = 9 * 60;
    } else {
      _fecha = DateTime(ahora.year, ahora.month, ahora.day);
      _hora = (ahora.hour + 1) * 60;
    }
    // Al editar, cuando el proyecto llega del servicio se llenan los campos.
    _vm = context.read<ProyectoFormViewModel>();
    _vm.addListener(_precargar);
  }

  /// Llena el formulario con los datos del proyecto que se está editando.
  void _precargar() {
    final o = _vm.original;
    if (o == null || _precargado || !mounted) return;
    _precargado = true;
    setState(() {
      _titulo.text = o.titulo;
      _tipo = o.tipo;
      _empresaSel = o.empresaId;
      _locacionSel = o.locacionId;
      _fecha = DateTime(o.fecha.year, o.fecha.month, o.fecha.day);
      _hora = o.horaInicio;
      _guion.text = o.guion;
      _materiales.text = o.materiales;
      _tiempo.text = o.tiempoEstimado;
      _outfit.text = o.outfit;
      _enlace.text = o.enlaceInspiracion;
      _pago.text = o.pagoAcordado.toStringAsFixed(2);
    });
  }

  /// Al editar: true si el usuario cambió la fecha o la hora.
  bool get _cambioFechaHora {
    final o = _vm.original;
    if (o == null) return true;
    final f = DateTime(o.fecha.year, o.fecha.month, o.fecha.day);
    return !f.isAtSameMomentAs(_fecha) || o.horaInicio != _hora;
  }

  @override
  void dispose() {
    _vm.removeListener(_precargar);
    for (final c in [
      _titulo,
      _nuevaEmpresa,
      _nuevaLocacion,
      _direccion,
      _tiempo,
      _guion,
      _materiales,
      _outfit,
      _enlace,
      _pago,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  DateTime get _hoy {
    final a = DateTime.now();
    return DateTime(a.year, a.month, a.day);
  }

  int get _minutosAhora {
    final a = DateTime.now();
    return a.hour * 60 + a.minute;
  }

  bool get _esHoy => _fecha.isAtSameMomentAs(_hoy);

  void _aviso(String texto) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(texto)));
  }

  Future<void> _elegirFecha() async {
    final f = await showDatePicker(
      context: context,
      initialDate: _fecha.isBefore(_hoy) ? _hoy : _fecha,
      firstDate: _hoy, // no se pueden elegir días pasados
      lastDate: DateTime(_hoy.year + 5),
    );
    if (f == null || !mounted) return;
    setState(() {
      _fecha = DateTime(f.year, f.month, f.day);
      // Si eligió hoy y la hora que tenía ya pasó, se ajusta a la próxima hora.
      if (_esHoy && _hora < _minutosAhora) {
        final siguiente = (_minutosAhora ~/ 60 + 1) * 60;
        if (siguiente >= 24 * 60) {
          _fecha = _hoy.add(const Duration(days: 1));
          _hora = 9 * 60;
          _aviso('Ya no queda tiempo hoy: se pasó a mañana a las 09:00.');
        } else {
          _hora = siguiente;
          _aviso('La hora se ajustó a ${formatoHora(_hora)}, la próxima disponible.');
        }
      }
    });
  }

  Future<void> _elegirHora() async {
    final t = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: _hora ~/ 60, minute: _hora % 60),
    );
    if (t == null || !mounted) return;
    final minutos = t.hour * 60 + t.minute;
    if (_esHoy && minutos < _minutosAhora) {
      _aviso('Esa hora ya pasó. Elige una posterior.');
      return;
    }
    setState(() => _hora = minutos);
  }

  Future<void> _guardar() async {
    final formOk = _formKey.currentState?.validate() == true;
    final faltaEmpresa = _empresaSel == null;
    final faltaLocacion = _locacionSel == null;
    if (faltaEmpresa != _faltaEmpresa || faltaLocacion != _faltaLocacion) {
      setState(() {
        _faltaEmpresa = faltaEmpresa;
        _faltaLocacion = faltaLocacion;
      });
    }
    if (!formOk || faltaEmpresa || faltaLocacion) return;
    // Al editar, la hora solo se revisa si el usuario la cambió.
    if (_cambioFechaHora && _esHoy && _hora < _minutosAhora) {
      _aviso('Esa hora ya pasó. Elige una posterior.');
      return;
    }

    final vm = context.read<ProyectoFormViewModel>();
    final nuevaEmpresa = _empresaSel == _nueva;
    final nuevaLocacion = _locacionSel == _nueva;

    final proyecto = Proyecto(
      id: vm.original?.id ?? 0,
      titulo: _titulo.text.trim(),
      tipo: _tipo,
      empresaId: nuevaEmpresa ? 0 : (_empresaSel ?? 0),
      locacionId: nuevaLocacion ? 0 : (_locacionSel ?? 0),
      guion: _guion.text.trim(),
      materiales: _materiales.text.trim(),
      tiempoEstimado: _tiempo.text.trim(),
      outfit: _outfit.text.trim(),
      pagoAcordado: double.tryParse(_pago.text.trim().replaceAll(',', '.')) ?? 0,
      enlaceInspiracion: _enlace.text.trim(),
      fecha: _fecha,
      horaInicio: _hora,
    );

    final creado = await vm.guardar(
      proyecto: proyecto,
      nuevaEmpresa: nuevaEmpresa ? _nuevaEmpresa.text : null,
      nuevaLocacion: nuevaLocacion ? _nuevaLocacion.text : null,
      nuevaDireccion: _direccion.text,
    );
    if (creado != null && mounted) {
      context.pop(true); // la lista se vuelve a consultar al servicio
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ProyectoFormViewModel>();
    final cs = Theme.of(context).colorScheme;
    final listo = vm.estado == ViewState.datos;

    String? nombreDe(int? id, Iterable<(int, String)> opciones) {
      if (id == null) return null;
      if (id == _nueva) return '➕ Nueva';
      for (final o in opciones) {
        if (o.$1 == id) return o.$2;
      }
      return null;
    }

    final empresas = [for (final e in vm.empresas) (e.id, e.nombre)];
    final locaciones = [for (final l in vm.locaciones) (l.id, l.nombre)];

    // El botón Guardar va DENTRO del cuerpo (no en bottomNavigationBar) para
    // que quede siempre visible por encima del teclado.
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  TextButton(
                    onPressed: () => context.pop(),
                    child: Text(
                      'Cancelar',
                      style: TextStyle(color: cs.onSurfaceVariant),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      vm.esEdicion ? 'Editar proyecto' : 'Nuevo proyecto',
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
                  TextButton(
                    onPressed: (listo && !vm.guardando) ? _guardar : null,
                    child: const Text(
                      'Aceptar',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: EstadoVista(
                estado: vm.estado,
                error: vm.error,
                onReintentar: vm.cargarMaestras,
                child: Form(
                  key: _formKey,
                  child: ListView(
                    keyboardDismissBehavior:
                        ScrollViewKeyboardDismissBehavior.onDrag,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    children: [
                      CampoPlus(
                        controller: _titulo,
                        hint: 'Título del Proyecto',
                        capitalizar: TextCapitalization.sentences,
                        validator: (v) =>
                            validarObligatorio(v, 'Escribe un título'),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Tipo de contenido',
                        style: Theme.of(context).textTheme.labelMedium,
                      ),
                      const SizedBox(height: 8),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            for (final t in TipoContenido.values)
                              Padding(
                                padding: const EdgeInsets.only(right: 8),
                                child: FilterChip(
                                  label: Text(t.etiqueta),
                                  selected: _tipo == t,
                                  onSelected: (_) => setState(() => _tipo = t),
                                  showCheckmark: false,
                                  shape: const StadiumBorder(),
                                  selectedColor: t.color,
                                  side: BorderSide(
                                    color: _tipo == t
                                        ? t.color
                                        : cs.outlineVariant,
                                  ),
                                  labelStyle: TextStyle(
                                    color: _tipo == t
                                        ? Colors.white
                                        : cs.onSurface,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      _CampoClickable(
                        etiqueta: 'Fecha de grabación',
                        emoji: '📅',
                        texto: formatoLargo(_fecha),
                        onTap: _elegirFecha,
                      ),
                      const SizedBox(height: 12),
                      _CampoClickable(
                        etiqueta: 'Hora de inicio',
                        emoji: '🕒',
                        texto: formatoHora(_hora),
                        onTap: _elegirHora,
                      ),
                      const SizedBox(height: 12),
                      _CampoSelector(
                        etiqueta: 'Empresa',
                        emoji: '🏢',
                        placeholder: 'Seleccionar o + nueva',
                        valor: nombreDe(_empresaSel, empresas),
                        opciones: [...empresas, (_nueva, '➕ Nueva empresa')],
                        error: _faltaEmpresa ? 'Elige una empresa' : null,
                        onElegido: (id) => setState(() {
                          _empresaSel = id;
                          _faltaEmpresa = false;
                        }),
                      ),
                      if (_empresaSel == _nueva) ...[
                        const SizedBox(height: 12),
                        CampoPlus(
                          controller: _nuevaEmpresa,
                          hint: 'Nombre de la nueva empresa',
                          validator: (v) => validarObligatorio(
                              v, 'Escribe el nombre de la empresa'),
                        ),
                      ],
                      const SizedBox(height: 12),
                      _CampoSelector(
                        etiqueta: 'Locación',
                        emoji: '📍',
                        placeholder: 'Seleccionar o + nueva',
                        valor: nombreDe(_locacionSel, locaciones),
                        opciones: [...locaciones, (_nueva, '➕ Nueva locación')],
                        error: _faltaLocacion ? 'Elige una locación' : null,
                        onElegido: (id) => setState(() {
                          _locacionSel = id;
                          _faltaLocacion = false;
                        }),
                      ),
                      if (_locacionSel == _nueva) ...[
                        const SizedBox(height: 12),
                        CampoPlus(
                          controller: _nuevaLocacion,
                          hint: 'Nombre de la nueva locación',
                          validator: (v) => validarObligatorio(
                              v, 'Escribe el nombre del lugar'),
                        ),
                        const SizedBox(height: 12),
                        CampoPlus(controller: _direccion, hint: 'Dirección'),
                      ],
                      const SizedBox(height: 12),
                      CampoPlus(
                        controller: _guion,
                        hint: 'Guion / descripción',
                        minLines: 3,
                        maxLines: 6,
                        keyboardType: TextInputType.multiline,
                      ),
                      const SizedBox(height: 12),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: CampoPlus(
                              controller: _materiales,
                              hint: 'Materiales',
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: CampoPlus(
                              controller: _tiempo,
                              hint: 'Tiempo estimado',
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: CampoPlus(
                              controller: _outfit,
                              hint: 'Outfit',
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: CampoPlus(
                              controller: _pago,
                              hint: 'Pago Acordado',
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                decimal: true,
                              ),
                              validator: validarPago,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      CampoPlus(
                        controller: _enlace,
                        hint: 'Enlace de inspiración',
                        keyboardType: TextInputType.url,
                      ),
                      const SizedBox(height: 16),
                    ],
                  ),
                ),
              ),
            ),
            if (listo)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (vm.errorGuardar != null)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Text(
                          vm.errorGuardar!,
                          style: TextStyle(color: cs.error),
                        ),
                      ),
                    FilledButton(
                      style: FilledButton.styleFrom(
                        minimumSize: const Size.fromHeight(52),
                      ),
                      onPressed: vm.guardando ? null : _guardar,
                      child: Text(
                        vm.guardando
                            ? 'Guardando...'
                            : (vm.esEdicion
                                ? 'Guardar cambios'
                                : 'Guardar Proyecto'),
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Campo que se toca para abrir un selector (fecha u hora). Mismo estilo que
/// en la app nativa: etiqueta rosa, fondo suave y borde de color.
class _CampoClickable extends StatelessWidget {
  const _CampoClickable({
    required this.etiqueta,
    required this.emoji,
    required this.texto,
    this.onTap,
    this.esPlaceholder = false,
    this.conFlecha = false,
    this.error,
  });
  final String etiqueta;
  final String emoji;
  final String texto;
  final VoidCallback? onTap;
  final bool esPlaceholder;
  final bool conFlecha;
  final String? error;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final radio = BorderRadius.circular(12);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 4),
          child: Text(
            etiqueta,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: cs.primary,
                ),
          ),
        ),
        Material(
          color: cs.primaryContainer.withValues(alpha: 0.35),
          shape: RoundedRectangleBorder(
            borderRadius: radio,
            side: BorderSide(
              color: error != null
                  ? cs.error
                  : cs.primary.withValues(alpha: 0.6),
              width: 1.5,
            ),
          ),
          child: InkWell(
            borderRadius: radio,
            onTap: onTap,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 56),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    Text(emoji),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        texto,
                        style: TextStyle(
                          fontWeight:
                              esPlaceholder ? FontWeight.normal : FontWeight.w600,
                          color: esPlaceholder
                              ? cs.onSurfaceVariant
                              : cs.onSurface,
                        ),
                      ),
                    ),
                    if (conFlecha)
                      Icon(Icons.keyboard_arrow_down, color: cs.primary),
                  ],
                ),
              ),
            ),
          ),
        ),
        if (error != null)
          Padding(
            padding: const EdgeInsets.only(left: 16, top: 4),
            child: Text(
              error!,
              style: Theme.of(context)
                  .textTheme
                  .bodySmall
                  ?.copyWith(color: cs.error),
            ),
          ),
      ],
    );
  }
}

/// Campo con menú desplegable de opciones (empresa o locación).
class _CampoSelector extends StatelessWidget {
  const _CampoSelector({
    required this.etiqueta,
    required this.emoji,
    required this.placeholder,
    required this.valor,
    required this.opciones,
    required this.onElegido,
    this.error,
  });
  final String etiqueta;
  final String emoji;
  final String placeholder;
  final String? valor;
  final List<(int, String)> opciones;
  final ValueChanged<int> onElegido;
  final String? error;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return PopupMenuButton<int>(
      position: PopupMenuPosition.under,
      onSelected: onElegido,
      itemBuilder: (context) => [
        for (final o in opciones)
          PopupMenuItem<int>(
            value: o.$1,
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    o.$2,
                    style: TextStyle(
                      fontWeight: o.$2 == valor
                          ? FontWeight.bold
                          : FontWeight.normal,
                    ),
                  ),
                ),
                if (o.$2 == valor) Icon(Icons.check, color: cs.primary),
              ],
            ),
          ),
      ],
      child: _CampoClickable(
        etiqueta: etiqueta,
        emoji: emoji,
        texto: valor ?? placeholder,
        esPlaceholder: valor == null,
        conFlecha: true,
        error: error,
      ),
    );
  }
}
