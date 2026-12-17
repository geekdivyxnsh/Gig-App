import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:gig_task_manager/core/utils/validators.dart';
import 'package:gig_task_manager/core/widgets/common_widgets.dart';
import 'package:gig_task_manager/features/auth/presentation/cubit/auth_form_cubit.dart';
import 'package:gig_task_manager/features/auth/presentation/pages/login_page.dart';
import 'package:gig_task_manager/features/auth/presentation/widgets/auth_header.dart';
import 'package:gig_task_manager/injection_container.dart';

class RegisterPage extends StatelessWidget {
  const RegisterPage({super.key});

  static Route<void> route() => MaterialPageRoute<void>(
        builder: (_) => BlocProvider(
          create: (_) => sl<AuthFormCubit>(),
          child: const RegisterPage(),
        ),
      );

  @override
  Widget build(BuildContext context) => const _RegisterView();
}

class _RegisterView extends StatefulWidget {
  const _RegisterView();

  @override
  State<_RegisterView> createState() => _RegisterViewState();
}

class _RegisterViewState extends State<_RegisterView> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();
  bool _obscurePassword = true;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;
    context.read<AuthFormCubit>().signUp(
          name: _nameController.text,
          email: _emailController.text,
          password: _passwordController.text,
        );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(backgroundColor: Colors.white),
      body: SafeArea(
        child: BlocBuilder<AuthFormCubit, AuthFormState>(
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
                          title: "Let's get started!",
                          subtitle: 'Create an account to organise your gigs.',
                        ),
                        LabeledField(
                          label: 'Full name',
                          child: TextFormField(
                            controller: _nameController,
                            textCapitalization: TextCapitalization.words,
                            textInputAction: TextInputAction.next,
                            autofillHints: const [AutofillHints.name],
                            decoration:
                                const InputDecoration(hintText: 'Your name'),
                            validator: (v) =>
                                Validators.notEmpty(v, field: 'Name'),
                          ),
                        ),
                        LabeledField(
                          label: 'Email address',
                          child: TextFormField(
                            controller: _emailController,
                            keyboardType: TextInputType.emailAddress,
                            textInputAction: TextInputAction.next,
                            autofillHints: const [AutofillHints.email],
                            decoration: const InputDecoration(
                              hintText: 'you@example.com',
                            ),
                            validator: Validators.email,
                            onChanged: (_) => cubit.clearError(),
                          ),
                        ),
                        LabeledField(
                          label: 'Password',
                          child: TextFormField(
                            controller: _passwordController,
                            obscureText: _obscurePassword,
                            textInputAction: TextInputAction.next,
                            autofillHints: const [AutofillHints.newPassword],
                            decoration: InputDecoration(
                              hintText: 'At least 6 characters',
                              suffixIcon: PasswordVisibilityButton(
                                obscured: _obscurePassword,
                                onPressed: () => setState(
                                  () => _obscurePassword = !_obscurePassword,
                                ),
                              ),
                            ),
                            validator: Validators.newPassword,
                          ),
                        ),
                        LabeledField(
                          label: 'Confirm password',
                          child: TextFormField(
                            controller: _confirmController,
                            obscureText: _obscurePassword,
                            textInputAction: TextInputAction.done,
                            decoration: const InputDecoration(
                              hintText: 'Re-enter your password',
                            ),
                            validator: (v) => v != _passwordController.text
                                ? 'Passwords do not match'
                                : null,
                            onFieldSubmitted: (_) => _submit(),
                          ),
                        ),
                        if (state.errorMessage != null) ...[
                          ErrorBanner(message: state.errorMessage!),
                          const SizedBox(height: 16),
                        ],
                        const SizedBox(height: 8),
                        LoadingButton(
                          label: 'Sign up',
                          isLoading: state.status.isSubmitting,
                          onPressed: _submit,
                        ),
                        const SizedBox(height: 16),
                        AuthSwitchPrompt(
                          prompt: 'Already have an account?',
                          action: 'Log in',
                          onPressed: () => Navigator.of(context)
                              .pushReplacement(LoginPage.route()),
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
