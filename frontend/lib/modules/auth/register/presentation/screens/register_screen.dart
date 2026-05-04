import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/routing/app_route.dart';
import '../../../../../core/auth/app_session.dart';
import '../../../../../core/auth/auth_user.dart';
import '../../../../../core/components/app_text_field.dart';
import '../../../../../core/components/auth_form_scaffold.dart';
import '../../application/bloc/register_bloc.dart';
import '../../data/repositories/register_repository.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _name = TextEditingController();
  bool _obscure = true;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    _name.dispose();
    super.dispose();
  }

  void _submit(BuildContext context) {
    if (!_formKey.currentState!.validate()) return;

    context.read<RegisterBloc>().add(
          RegisterSubmitted(
            email: _email.text.trim(),
            password: _password.text,
            name: _name.text.trim().isEmpty ? null : _name.text.trim(),
          ),
        );
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => RegisterBloc(repository: RegisterRepository()),
      child: BlocConsumer<RegisterBloc, RegisterState>(
        listenWhen: (prev, next) =>
            next is RegisterSuccess || next is RegisterFailure,
        listener: (context, state) {
          if (state is RegisterSuccess) {
            AppSession.setSession(
              token: state.accessToken,
              u: AuthUser(
                id: state.userId,
                email: state.userEmail,
                name: null,
              ),
            );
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
          if (state is RegisterFailure) {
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
          final loading = state is RegisterLoading;

          return AuthFormScaffold(
            title: 'Crear cuenta',
            actions: [
              TextButton(
                onPressed: loading
                    ? null
                    : () => Navigator.of(context)
                        .pushReplacementNamed(AppRoute.login.path),
                child: const Text('Ya tengo cuenta'),
              ),
            ],
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  AppTextField(
                    controller: _name,
                    labelText: 'Nombre (opcional)',
                    textInputAction: TextInputAction.next,
                  ),
                  const SizedBox(height: 16),
                  AppTextField(
                    controller: _email,
                    labelText: 'Correo',
                    keyboardType: TextInputType.emailAddress,
                    autocorrect: false,
                    textInputAction: TextInputAction.next,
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
                    onFieldSubmitted: (_) => _submit(context),
                    suffixIcon: IconButton(
                      onPressed: () => setState(() => _obscure = !_obscure),
                      icon: Icon(
                        _obscure ? Icons.visibility : Icons.visibility_off,
                      ),
                    ),
                    validator: (value) {
                      if (value == null || value.length < 8) {
                        return 'Mínimo 8 caracteres';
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
                        : const Text('Registrarse'),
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
