import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/widgets/dialogo_textos.dart';
import '../../../../core/widgets/encabezado_lista.dart';
import '../../../../core/widgets/estado_vista.dart';
import '../../../../core/widgets/tarjeta_plus.dart';
import '../viewmodels/locaciones_view_model.dart';

class LocacionesPage extends StatefulWidget {
  const LocacionesPage({super.key});

  @override
  State<LocacionesPage> createState() => _LocacionesPageState();
}

class _LocacionesPageState extends State<LocacionesPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<LocacionesViewModel>().cargar();
    });
  }

  Future<void> _nueva() async {
    final vm = context.read<LocacionesViewModel>();
    final datos = await pedirTextos(
      context,
      titulo: 'Nueva locación',
      etiquetas: const ['Nombre del lugar', 'Dirección (opcional)'],
    );
    if (datos == null) return;
    final error = await vm.crear(datos[0], datos[1]);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(error ?? 'Locación creada')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            children: [
              EncabezadoLista(
                titulo: 'Locaciones',
                tooltipAgregar: 'Nueva locación',
                onAgregar: _nueva,
              ),
              Expanded(
                child: Consumer<LocacionesViewModel>(
                  builder: (context, vm, child) => EstadoVista(
                    estado: vm.estado,
                    error: vm.error,
                    onReintentar: vm.cargar,
                    mensajeVacio:
                        'Aún no hay locaciones.\nAgrega una con el botón +.',
                    iconoVacio: Icons.place_outlined,
                    child: RefreshIndicator(
                      onRefresh: vm.cargar,
                      child: ListView.separated(
                        itemCount: vm.items.length,
                        separatorBuilder: (context, i) =>
                            const SizedBox(height: 10),
                        itemBuilder: (context, i) {
                          final l = vm.items[i];
                          return TarjetaPlus(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  l.nombre,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                if (l.direccion.isNotEmpty)
                                  Text(
                                    l.direccion,
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodySmall
                                        ?.copyWith(color: cs.onSurfaceVariant),
                                  ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
