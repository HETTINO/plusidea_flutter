import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/widgets/dialogo_textos.dart';
import '../../../../core/widgets/encabezado_lista.dart';
import '../../../../core/widgets/estado_vista.dart';
import '../../../../core/widgets/tarjeta_plus.dart';
import '../viewmodels/empresas_view_model.dart';

class EmpresasPage extends StatefulWidget {
  const EmpresasPage({super.key});

  @override
  State<EmpresasPage> createState() => _EmpresasPageState();
}

class _EmpresasPageState extends State<EmpresasPage> {
  @override
  void initState() {
    super.initState();
    // Cada vez que se abre la pestaña se vuelve a consultar al servicio.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<EmpresasViewModel>().cargar();
    });
  }

  Future<void> _nueva() async {
    final vm = context.read<EmpresasViewModel>();
    final datos = await pedirTextos(
      context,
      titulo: 'Nueva empresa',
      etiquetas: const ['Nombre de la empresa'],
    );
    if (datos == null) return;
    final error = await vm.crear(datos[0]);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(error ?? 'Empresa creada')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            children: [
              EncabezadoLista(
                titulo: 'Empresas',
                tooltipAgregar: 'Nueva empresa',
                onAgregar: _nueva,
              ),
              Expanded(
                child: Consumer<EmpresasViewModel>(
                  builder: (context, vm, child) => EstadoVista(
                    estado: vm.estado,
                    error: vm.error,
                    onReintentar: vm.cargar,
                    mensajeVacio:
                        'Aún no hay empresas.\nAgrega una con el botón +.',
                    iconoVacio: Icons.business_outlined,
                    child: RefreshIndicator(
                      onRefresh: vm.cargar,
                      child: ListView.separated(
                        itemCount: vm.items.length,
                        separatorBuilder: (context, i) =>
                            const SizedBox(height: 10),
                        itemBuilder: (context, i) => TarjetaPlus(
                          padding: const EdgeInsets.all(16),
                          child: Text(
                            vm.items[i].nombre,
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                        ),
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
