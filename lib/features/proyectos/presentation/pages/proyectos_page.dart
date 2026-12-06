import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/formato.dart';
import '../../../../core/widgets/encabezado_lista.dart';
import '../../../../core/widgets/estado_vista.dart';
import '../../../../core/widgets/tarjeta_plus.dart';
import '../../../auth/presentation/viewmodels/auth_view_model.dart';
import '../../domain/entities/proyecto.dart';
import '../../domain/entities/tipo_contenido.dart';
import '../tipo_contenido_ui.dart';
import '../viewmodels/proyectos_view_model.dart';

class ProyectosPage extends StatefulWidget {
  const ProyectosPage({super.key});

  @override
  State<ProyectosPage> createState() => _ProyectosPageState();
}

class _ProyectosPageState extends State<ProyectosPage> {
  final _busqueda = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      // Al abrir la pestaña se empieza sin búsqueda y se consulta al servicio.
      final vm = context.read<ProyectosViewModel>();
      vm.buscar('');
      vm.cargar();
    });
  }

  @override
  void dispose() {
    _busqueda.dispose();
    super.dispose();
  }

  Future<void> _nuevo() async {
    final vm = context.read<ProyectosViewModel>();
    final creado = await context.push<bool>('/proyectos/nuevo');
    // Al volver se consulta otra vez al servicio, no se agrega a mano.
    if (creado == true) await vm.cargar(mostrarCarga: false);
  }

  Future<void> _abrir(int id) async {
    final vm = context.read<ProyectosViewModel>();
    await context.push('/proyectos/$id');
    // Al volver del detalle (se pudo editar o eliminar) se consulta de nuevo.
    if (mounted) await vm.cargar(mostrarCarga: false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Consumer<ProyectosViewModel>(
            builder: (context, vm, child) => Column(
              children: [
                EncabezadoLista(
                  titulo: 'Mis Proyectos',
                  subtitulo: context.watch<AuthViewModel>().email,
                  tooltipAgregar: 'Nuevo proyecto',
                  onAgregar: _nuevo,
                ),
                Expanded(
                  child: EstadoVista(
                    estado: vm.estado,
                    error: vm.error,
                    onReintentar: vm.cargar,
                    mensajeVacio:
                        'No hay proyectos para mostrar.\nCrea el primero con el botón +.',
                    iconoVacio: Icons.movie_creation_outlined,
                    child: _Contenido(
                      vm: vm,
                      busqueda: _busqueda,
                      onAbrir: _abrir,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Contenido extends StatelessWidget {
  const _Contenido({
    required this.vm,
    required this.busqueda,
    required this.onAbrir,
  });
  final ProyectosViewModel vm;
  final TextEditingController busqueda;
  final void Function(int id) onAbrir;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final items = vm.filtrados;
    return Column(
      children: [
        TextField(
          controller: busqueda,
          onChanged: vm.buscar,
          textInputAction: TextInputAction.search,
          decoration: decoracionNativa(
            context,
            'Buscar proyecto...',
            prefijo: const Icon(Icons.search),
            radio: 16,
          ),
        ),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Row(
            children: [
              _Filtro(
                texto: 'Todos',
                activo: vm.filtro == null,
                color: cs.primary,
                onTap: () => vm.filtrar(null),
              ),
              for (final t in TipoContenido.values) ...[
                const SizedBox(width: 8),
                _Filtro(
                  texto: t.etiqueta,
                  activo: vm.filtro == t,
                  color: cs.primary,
                  onTap: () => vm.filtrar(t),
                ),
              ],
            ],
          ),
        ),
        Expanded(
          child: items.isEmpty
              ? const Center(
                  child: Padding(
                    padding: EdgeInsets.all(32),
                    child: Text(
                      'No hay proyectos para mostrar.\nCrea el primero con el botón +.',
                      textAlign: TextAlign.center,
                    ),
                  ),
                )
              : RefreshIndicator(
                  onRefresh: vm.cargar,
                  child: ListView.separated(
                    padding: const EdgeInsets.only(bottom: 16),
                    itemCount: items.length,
                    separatorBuilder: (context, i) =>
                        const SizedBox(height: 12),
                    itemBuilder: (context, i) => _TarjetaProyecto(
                      proyecto: items[i],
                      onTap: () => onAbrir(items[i].id),
                    ),
                  ),
                ),
        ),
      ],
    );
  }
}

class _Filtro extends StatelessWidget {
  const _Filtro({
    required this.texto,
    required this.activo,
    required this.color,
    required this.onTap,
  });
  final String texto;
  final bool activo;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return FilterChip(
      label: Text(texto),
      selected: activo,
      onSelected: (_) => onTap(),
      showCheckmark: false,
      shape: const StadiumBorder(),
      selectedColor: color,
      side: BorderSide(color: activo ? color : cs.outlineVariant),
      labelStyle: TextStyle(color: activo ? Colors.white : cs.onSurface),
    );
  }
}

class _TarjetaProyecto extends StatelessWidget {
  const _TarjetaProyecto({required this.proyecto, required this.onTap});
  final Proyecto proyecto;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = proyecto;
    final tema = Theme.of(context).textTheme;
    return TarjetaPlus(
      onTap: onTap,
      child: Row(
        children: [
          AvatarEmpresa(nombre: p.empresaNombre, empresaId: p.empresaId),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  p.titulo,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: tema.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                ),
                Text(
                  p.empresaNombre,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: tema.bodyMedium,
                ),
                const SizedBox(height: 4),
                Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 8,
                  runSpacing: 4,
                  children: [
                    EtiquetaTipo(tipo: p.tipo),
                    Text(
                      '${formatoCorto(p.fecha)} • ${formatoHora(p.horaInicio)}',
                      style: tema.bodySmall,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
