import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:gig_task_manager/core/utils/snackbar_x.dart';
import 'package:gig_task_manager/core/utils/validators.dart';
import 'package:gig_task_manager/core/widgets/common_widgets.dart';
import 'package:gig_task_manager/features/auth/presentation/cubit/auth_form_cubit.dart';
import 'package:gig_task_manager/features/auth/presentation/pages/register_page.dart';
import 'package:gig_task_manager/features/auth/presentation/widgets/auth_header.dart';
import 'package:gig_task_manager/injection_container.dart';

class LoginPage extends StatelessWidget {
  const LoginPage({super.key});

  static Route<void> route() => MaterialPageRoute<void>(
        builder: (_) => BlocProvider(
          create: (_) => sl<AuthFormCubit>(),
          child: const LoginPage(),
        ),
      );

  @override
  Widget build(BuildContext context) => const _LoginView();
}

class _LoginView extends StatefulWidget {
  const _LoginView();

  @override
  State<_LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<_LoginView> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;
    context.read<AuthFormCubit>().signIn(
          email: _emailController.text,
          password: _passwordController.text,
        );
  }

  void _forgotPassword() {
    final email = _emailController.text.trim();
    if (Validators.email(email) != null) {
      context.showSnack(
        'Enter your email above, then tap "Forgot password?" again.',
      );
      return;
    }
    context.read<AuthFormCubit>().sendPasswordReset(email);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(backgroundColor: Colors.white),
      body: SafeArea(
        child: BlocConsumer<AuthFormCubit, AuthFormState>(
          listenWhen: (p, c) => c.infoMessage != null && p.infoMessage != c.infoMessage,
          listener: (context, state) => context.showSnack(state.infoMessage!),
          builder: (context, state) {
            final cubit = context.read<AuthFormCubit>();
            return SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
              child: MaxWidthBox(
                maxWidth: 420,
                child: AutofillGroup(
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const AuthHeader(
                          title: 'Welcome back!',
                          subtitle: 'Log in to pick up where you left off.',
                        ),
                        LabeledField(
                          label: 'Email address',
                          child: TextFormField(
                            controller: _emailController,
                            keyboardType: TextInputType.emailAddress,
                            textInputAction: TextInputAction.next,
                            autofillHints: const [AutofillHints.email],
                            decoration:
                                const InputDecoration(hintText: 'you@example.com'),
                            validator: Validators.email,
                            onChanged: (_) => cubit.clearError(),
                          ),
                        ),
                        LabeledField(
                          label: 'Password',
                          trailing: TextButton(
                            onPressed:
                                state.status.isSubmitting ? null : _forgotPassword,
                            style: TextButton.styleFrom(
                              padding: EdgeInsets.zero,
                              visualDensity: VisualDensity.compact,
                              textStyle: const TextStyle(fontSize: 12),
                            ),
                            child: const Text('Forgot password?'),
                          ),
                          child: TextFormField(
                            controller: _passwordController,
                            obscureText: _obscurePassword,
                            textInputAction: TextInputAction.done,
                            autofillHints: const [AutofillHints.password],
                            decoration: InputDecoration(
                              hintText: 'Your password',
                              suffixIcon: PasswordVisibilityButton(
                                obscured: _obscurePassword,
                                onPressed: () => setState(
                                  () => _obscurePassword = !_obscurePassword,
                                ),
                              ),
                            ),
                            validator: (v) =>
                                Validators.notEmpty(v, field: 'Password'),
                            onChanged: (_) => cubit.clearError(),
                            onFieldSubmitted: (_) => _submit(),
                          ),
                        ),
                        if (state.errorMessage != null) ...[
                          ErrorBanner(message: state.errorMessage!),
                          const SizedBox(height: 16),
                        ],
                        const SizedBox(height: 8),
                        LoadingButton(
                          label: 'Log in',
                          isLoading: state.status.isSubmitting,
                          onPressed: _submit,
                        ),
                        const SizedBox(height: 16),
                        AuthSwitchPrompt(
                          prompt: "Don't have an account?",
                          action: 'Get started!',
                          onPressed: () => Navigator.of(context)
                              .pushReplacement(RegisterPage.route()),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
