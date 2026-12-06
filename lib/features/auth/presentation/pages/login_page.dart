import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../../core/utils/validadores.dart';
import '../../../../core/widgets/campo_plus.dart';
import '../../../../core/widgets/mensaje_caja.dart';
import '../viewmodels/auth_view_model.dart';
import '../widgets/auth_scaffold.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _pass = TextEditingController();
  bool _ocultar = true;

  @override
  void dispose() {
    _email.dispose();
    _pass.dispose();
    super.dispose();
  }

  Future<void> _entrar() async {
    if (!_formKey.currentState!.validate()) return;
    await context.read<AuthViewModel>().signIn(_email.text, _pass.text);
    // Si sale bien, el router redirige solo a /proyectos.
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<AuthViewModel>();
    return AuthScaffold(
      titulo: 'Inicia sesión',
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (vm.aviso != null) MensajeCaja(texto: vm.aviso!),
            CampoPlus(
              controller: _email,
              hint: 'Correo',
              keyboardType: TextInputType.emailAddress,
              autofillHints: const [AutofillHints.email],
              prefijo: const Icon(Icons.mail_outline),
              validator: validarCorreo,
            ),
            const SizedBox(height: 12),
            CampoPlus(
              controller: _pass,
              hint: 'Contraseña',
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
            if (vm.error != null) MensajeCaja(texto: vm.error!, esError: true),
            const SizedBox(height: 4),
            FilledButton(
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(52),
              ),
              onPressed: vm.cargando ? null : _entrar,
              child: Text(
                vm.cargando ? 'Entrando...' : 'Iniciar sesión',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(height: 6),
            TextButton(
              onPressed: vm.cargando
                  ? null
                  : () {
                      vm.limpiarMensajes();
                      context.go('/registro');
                    },
              child: const Text('¿No tienes cuenta? Regístrate'),
            ),
          ],
        ),
      ),
    );
  }
}
