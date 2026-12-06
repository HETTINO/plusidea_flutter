import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../../core/utils/validadores.dart';
import '../../../../core/widgets/campo_plus.dart';
import '../../../../core/widgets/mensaje_caja.dart';
import '../viewmodels/auth_view_model.dart';
import '../widgets/auth_scaffold.dart';

class RegistroPage extends StatefulWidget {
  const RegistroPage({super.key});

  @override
  State<RegistroPage> createState() => _RegistroPageState();
}

class _RegistroPageState extends State<RegistroPage> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _pass = TextEditingController();
  final _pass2 = TextEditingController();
  bool _ocultar = true;

  @override
  void dispose() {
    _email.dispose();
    _pass.dispose();
    _pass2.dispose();
    super.dispose();
  }

  Future<void> _registrar() async {
    if (!_formKey.currentState!.validate()) return;
    await context.read<AuthViewModel>().signUp(_email.text, _pass.text);
    // Si Supabase no exige confirmar el correo, el router redirige solo.
    // Si lo exige, el ViewModel deja un aviso y se muestra aquí.
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<AuthViewModel>();
    return AuthScaffold(
      titulo: 'Crea tu cuenta',
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (vm.aviso != null) ...[
              MensajeCaja(texto: vm.aviso!),
              FilledButton.tonal(
                onPressed: () => context.go('/login'),
                child: const Text('Ir a iniciar sesión'),
              ),
              const SizedBox(height: 16),
            ],
            CampoPlus(
              controller: _email,
              hint: 'Correo',
              keyboardType: TextInputType.emailAddress,
              prefijo: const Icon(Icons.mail_outline),
              validator: validarCorreo,
            ),
            const SizedBox(height: 12),
            CampoPlus(
              controller: _pass,
              hint: 'Contraseña (mínimo 6 caracteres)',
              obscure: _ocultar,
              prefijo: const Icon(Icons.lock_outline),
              sufijo: IconButton(
                tooltip: _ocultar ? 'Mostrar' : 'Ocultar',
                onPressed: () => setState(() => _ocultar = !_ocultar),
                icon: Icon(_ocultar ? Icons.visibility : Icons.visibility_off),
              ),
              validator: validarContrasena,
            ),
            const SizedBox(height: 12),
            CampoPlus(
              controller: _pass2,
              hint: 'Repite la contraseña',
              obscure: _ocultar,
              prefijo: const Icon(Icons.lock_outline),
              validator: (v) =>
                  v != _pass.text ? 'Las contraseñas no coinciden' : null,
            ),
            const SizedBox(height: 12),
            if (vm.error != null) MensajeCaja(texto: vm.error!, esError: true),
            const SizedBox(height: 4),
            FilledButton(
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(52),
              ),
              onPressed: vm.cargando ? null : _registrar,
              child: Text(
                vm.cargando ? 'Creando...' : 'Crear cuenta',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(height: 6),
            TextButton(
              onPressed: vm.cargando
                  ? null
                  : () {
                      vm.limpiarMensajes();
                      context.go('/login');
                    },
              child: const Text('¿Ya tienes cuenta? Inicia sesión'),
            ),
          ],
        ),
      ),
    );
  }
}
