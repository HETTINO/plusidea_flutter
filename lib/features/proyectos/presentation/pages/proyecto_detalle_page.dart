import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../../core/utils/formato.dart';
import '../../../../core/widgets/estado_vista.dart';
import '../../../../core/widgets/tarjeta_plus.dart';
import '../../domain/entities/proyecto.dart';
import '../../domain/repositories/proyecto_repository.dart';
import '../tipo_contenido_ui.dart';
import '../viewmodels/proyecto_detalle_view_model.dart';

/// Pantalla de la ruta con parámetro: /proyectos/:id
class ProyectoDetallePage extends StatelessWidget {
  const ProyectoDetallePage({super.key, required this.id});
  final int id;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<ProyectoDetalleViewModel>(
      create: (c) =>
          ProyectoDetalleViewModel(c.read<ProyectoRepository>(), id)..cargar(),
      child: Scaffold(
        body: SafeArea(
          child: Consumer<ProyectoDetalleViewModel>(
            builder: (context, vm, child) => Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(4, 8, 16, 0),
                  child: Row(
                    children: [
                      IconButton(
                        tooltip: 'Volver',
                        onPressed: () => context.pop(),
                        icon: const Icon(Icons.arrow_back),
                      ),
                      Expanded(
                        child: Text(
                          vm.proyecto?.titulo ?? 'Detalle',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context)
                              .textTheme
                              .headlineSmall
                              ?.copyWith(fontWeight: FontWeight.w800),
                        ),
                      ),
                      if (vm.proyecto != null) ...[
                        IconButton(
                          tooltip: 'Editar',
                          onPressed: vm.eliminando
                              ? null
                              : () => _editar(context, vm),
                          icon: const Icon(Icons.edit_outlined),
                        ),
                        IconButton(
                          tooltip: 'Eliminar',
                          onPressed: vm.eliminando
                              ? null
                              : () => _eliminar(context, vm),
                          icon: const Icon(Icons.delete_outline),
                        ),
                      ],
                    ],
                  ),
                ),
                Expanded(
                  child: EstadoVista(
                    estado: vm.estado,
                    error: vm.error,
                    onReintentar: vm.cargar,
                    child: vm.proyecto == null
                        ? const SizedBox.shrink()
                        : _Detalle(proyecto: vm.proyecto!),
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

/// Abre el formulario en modo edición y, si se guardaron cambios, vuelve a
/// consultar el proyecto al servicio.
Future<void> _editar(BuildContext context, ProyectoDetalleViewModel vm) async {
  final cambio = await context.push<bool>('/proyectos/${vm.id}/editar');
  if (cambio == true) await vm.cargar(mostrarCarga: false);
}

/// Pide confirmación y elimina el proyecto.
Future<void> _eliminar(
  BuildContext context,
  ProyectoDetalleViewModel vm,
) async {
  final cs = Theme.of(context).colorScheme;
  final confirmar = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: const Text('Eliminar proyecto'),
      content: const Text(
        '¿Seguro que quieres eliminar este proyecto? Esta acción no se puede deshacer.',
      ),
      actions: [
        OutlinedButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: cs.error,
            foregroundColor: cs.onError,
          ),
          onPressed: () => Navigator.pop(ctx, true),
          child: const Text('Eliminar'),
        ),
      ],
    ),
  );
  if (confirmar != true || !context.mounted) return;

  final error = await vm.eliminar();
  if (!context.mounted) return;
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text(error ?? 'Proyecto eliminado')),
  );
  if (error == null) context.pop(true); // la lista se vuelve a consultar
}

class _Detalle extends StatelessWidget {
  const _Detalle({required this.proyecto});
  final Proyecto proyecto;

  @override
  Widget build(BuildContext context) {
    final p = proyecto;
    final tema = Theme.of(context).textTheme;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        TarjetaPlus(
          child: Row(
            children: [
              AvatarEmpresa(nombre: p.empresaNombre, empresaId: p.empresaId),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      p.empresaNombre,
                      style: tema.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Wrap(
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 8,
                      runSpacing: 4,
                      children: [
                        EtiquetaTipo(tipo: p.tipo),
                        Text(
                          '${formatoLargo(p.fecha)} • ${formatoHora(p.horaInicio)}',
                          style: tema.bodySmall,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        TarjetaPlus(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _Dato('📍 Locación', p.locacionNombre),
              _Dato('⏳ Tiempo estimado', p.tiempoEstimado),
              _Dato('💰 Pago acordado', '\$${p.pagoAcordado.toStringAsFixed(2)}'),
              _Dato('👗 Outfit', p.outfit),
              _Dato('🎒 Materiales', p.materiales),
              _Dato('🔗 Enlace de inspiración', p.enlaceInspiracion),
            ],
          ),
        ),
        const SizedBox(height: 12),
        TarjetaPlus(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _Dato('📝 Guion', p.guion),
            ],
          ),
        ),
      ],
    );
  }
}

class _Dato extends StatelessWidget {
  const _Dato(this.titulo, this.valor);
  final String titulo;
  final String valor;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            titulo,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: cs.primary,
                  fontWeight: FontWeight.w600,
                ),
          ),
          const SizedBox(height: 2),
          SelectableText(valor.trim().isEmpty ? '—' : valor),
        ],
      ),
    );
  }
}
