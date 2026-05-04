import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/routing/app_route.dart';
import '../../../../../core/auth/app_session.dart';
import '../../application/bloc/login_bloc.dart';
import '../../data/repositories/login_repository.dart';
import '../../../../../core/components/app_text_field.dart';
import '../../../../../core/components/auth_form_scaffold.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _obscure = true;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _submit(BuildContext context) {
    if (!_formKey.currentState!.validate()) return;

    context.read<LoginBloc>().add(
          LoginSubmitted(
            email: _email.text.trim(),
            password: _password.text,
          ),
        );
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => LoginBloc(repository: LoginRepository()),
      child: BlocConsumer<LoginBloc, LoginState>(
        listenWhen: (prev, next) =>
            next is LoginSuccess || next is LoginFailure,
        listener: (context, state) {
          if (state is LoginSuccess) {
            AppSession.setSession(token: state.accessToken, u: state.user);
            ScaffoldMessenger.of(context)
              ..clearSnackBars()
              ..showSnackBar(
                SnackBar(
                  content: Text(
                    state.message,
                    style: const TextStyle(color: Colors.white),
                  ),
                  backgroundColor: Colors.green.shade800,
                ),
              );
            Navigator.of(context).pushNamedAndRemoveUntil(
              AppRoute.home.path,
              (_) => false,
            );
            return;
          }
          if (state is LoginFailure) {
            final scheme = Theme.of(context).colorScheme;
            ScaffoldMessenger.of(context)
              ..clearSnackBars()
              ..showSnackBar(
                SnackBar(
                  content: Text(
                    state.message,
                    style: TextStyle(color: scheme.onError),
                  ),
                  backgroundColor: scheme.error,
                ),
              );
          }
        },
        builder: (context, state) {
          final loading = state is LoginLoading;

          return AuthFormScaffold(
            title: 'Iniciar sesión',
            actions: [
              TextButton(
                onPressed: loading
                    ? null
                    : () => Navigator.of(context)
                        .pushReplacementNamed(AppRoute.register.path),
                child: const Text('Crear cuenta'),
              ),
            ],
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  AppTextField(
                    controller: _email,
                    labelText: 'Correo',
                    keyboardType: TextInputType.emailAddress,
                    autocorrect: false,
                    textInputAction: TextInputAction.next,
                    autofillHints: const [AutofillHints.email],
                    validator: (value) {
                      final email = value?.trim() ?? '';
                      if (email.isEmpty) return 'Introduce el correo';
                      if (!email.contains('@')) return 'Correo no válido';
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  AppTextField(
                    controller: _password,
                    labelText: 'Contraseña',
                    obscureText: _obscure,
                    textInputAction: TextInputAction.done,
                    autofillHints: const [AutofillHints.password],
                    onFieldSubmitted: (_) => _submit(context),
                    suffixIcon: IconButton(
                      onPressed: () => setState(() => _obscure = !_obscure),
                      icon: Icon(
                        _obscure ? Icons.visibility : Icons.visibility_off,
                      ),
                    ),
                    validator: (value) {
                      if (value == null || value.length < 6) {
                        return 'Mínimo 6 caracteres';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 24),
                  FilledButton(
                    onPressed: loading ? null : () => _submit(context),
                    child: loading
                        ? const SizedBox(
                            height: 22,
                            width: 22,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text('Entrar'),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
