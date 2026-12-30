import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../data/repositories/mock_auth_repository.dart';
import '../products/products_view.dart';
import '../widgets/app_button.dart';
import '../widgets/app_text_field.dart';
import '../widgets/error_banner.dart';
import 'login_viewmodel.dart';

/// The Login screen: a brand header, then one card that holds the form.
///
/// The View only reads state from [LoginViewModel] and calls its methods.
/// It never validates anything itself.
class LoginView extends StatefulWidget {
  const LoginView({super.key});

  @override
  State<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<LoginView> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  // The password starts hidden. The eye button flips this.
  bool _obscurePassword = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleLogin(
    BuildContext context,
    LoginViewModel viewModel,
  ) async {
    // Close the keyboard first so the SnackBar is not hidden behind it.
    FocusScope.of(context).unfocus();

    final bool success = await viewModel.login(
      _emailController.text,
      _passwordController.text,
    );

    if (!context.mounted) return;

    // On failure the ViewModel already holds the message and the banner
    // inside the card shows it, so there is nothing else to do here.
    if (!success) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Welcome back!'),
        backgroundColor: AppColors.success,
        duration: Duration(seconds: 2),
      ),
    );
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (BuildContext context) => const ProductsView(),
      ),
    );
  }

  /// Used by the two links this project does not implement yet.
  void _showNotInScope(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    // Login is the app's home screen, so normally there is no way back.
    // When another screen pushes it, Flutter adds the back arrow for us.
    final bool canGoBack = ModalRoute.of(context)?.canPop ?? false;

    return ChangeNotifierProvider<LoginViewModel>(
      create: (_) => LoginViewModel(MockAuthRepository()),
      child: Scaffold(
        appBar: canGoBack
            ? AppBar(
                backgroundColor: Colors.transparent,
                elevation: 0,
                scrolledUnderElevation: 0,
              )
            : null,
        body: SafeArea(
          child: SingleChildScrollView(
            // Scrollable so the form never overflows on a small phone
            // and the keyboard can push the fields up.
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.screenPadding,
              AppSpacing.lg,
              AppSpacing.screenPadding,
              AppSpacing.xl,
            ),
            child: Center(
              child: ConstrainedBox(
                // Stops the form from stretching too wide on tablets and web.
                constraints: const BoxConstraints(maxWidth: 420),
                child: Consumer<LoginViewModel>(
                  builder:
                      (
                        BuildContext context,
                        LoginViewModel viewModel,
                        Widget? child,
                      ) {
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: <Widget>[
                            const _BrandHeader(),
                            const SizedBox(height: AppSpacing.xl),
                            Text(
                              'Welcome back',
                              style: Theme.of(context).textTheme.headlineSmall
                                  ?.copyWith(fontSize: 26, height: 1.15),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Sign in to pick up where you left off.',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                            const SizedBox(height: AppSpacing.lg),
                            Container(
                              padding: const EdgeInsets.all(AppSpacing.lg),
                              decoration: BoxDecoration(
                                color: AppColors.surface,
                                borderRadius: BorderRadius.circular(
                                  AppSpacing.radius,
                                ),
                                border: Border.all(color: AppColors.border),
                                boxShadow: const <BoxShadow>[
                                  BoxShadow(
                                    color: Color(0x0D000000),
                                    blurRadius: 24,
                                    offset: Offset(0, 10),
                                  ),
                                ],
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: <Widget>[
                                  if (viewModel.hasError) ...<Widget>[
                                    ErrorBanner(
                                      message: viewModel.errorMessage!,
                                    ),
                                    const SizedBox(height: AppSpacing.md),
                                  ],
                                  AutofillGroup(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.stretch,
                                      children: <Widget>[
                                        AppTextField(
                                          label: 'Email',
                                          hint: 'name@example.com',
                                          controller: _emailController,
                                          keyboardType:
                                              TextInputType.emailAddress,
                                          textInputAction: TextInputAction.next,
                                          autofillHints: const <String>[
                                            AutofillHints.email,
                                          ],
                                          prefixIcon: Icons.mail_outline,
                                          onChanged: (_) =>
                                              viewModel.clearError(),
                                        ),
                                        const SizedBox(height: AppSpacing.md),
                                        AppTextField(
                                          label: 'Password',
                                          hint: 'At least 6 characters',
                                          controller: _passwordController,
                                          obscureText: _obscurePassword,
                                          textInputAction: TextInputAction.done,
                                          autofillHints: const <String>[
                                            AutofillHints.password,
                                          ],
                                          prefixIcon: Icons.lock_outline,
                                          onChanged: (_) =>
                                              viewModel.clearError(),
                                          onSubmitted: (_) =>
                                              _handleLogin(context, viewModel),
                                          suffixIcon: IconButton(
                                            onPressed: () {
                                              setState(() {
                                                _obscurePassword =
                                                    !_obscurePassword;
                                              });
                                            },
                                            tooltip: _obscurePassword
                                                ? 'Show password'
                                                : 'Hide password',
                                            padding: EdgeInsets.zero,
                                            constraints:
                                                const BoxConstraints.tightFor(
                                                  width: 40,
                                                  height: 40,
                                                ),
                                            icon: Icon(
                                              _obscurePassword
                                                  ? Icons.visibility_outlined
                                                  : Icons
                                                        .visibility_off_outlined,
                                              size: 20,
                                              color: AppColors.textSecondary,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: AppSpacing.xs),
                                  Align(
                                    alignment: AlignmentDirectional.centerEnd,
                                    child: TextButton(
                                      onPressed: () => _showNotInScope(
                                        context,
                                        'Password reset is not part of this project.',
                                      ),
                                      style: TextButton.styleFrom(
                                        foregroundColor: AppColors.primary,
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: AppSpacing.sm,
                                          vertical: AppSpacing.xs,
                                        ),
                                        minimumSize: const Size(0, 36),
                                        tapTargetSize:
                                            MaterialTapTargetSize.shrinkWrap,
                                        textStyle: const TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      child: const Text('Forgot password?'),
                                    ),
                                  ),
                                  const SizedBox(height: AppSpacing.sm),
                                  AppButton(
                                    label: 'Sign in',
                                    isLoading: viewModel.isLoading,
                                    onPressed: () =>
                                        _handleLogin(context, viewModel),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: AppSpacing.md),
                            // Wrap instead of Row: on a very narrow phone, or
                            // with a large system font, the button drops to the
                            // next line instead of overflowing.
                            Wrap(
                              alignment: WrapAlignment.center,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: <Widget>[
                                Text(
                                  'New here?',
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                                TextButton(
                                  onPressed: () => _showNotInScope(
                                    context,
                                    'Sign-up is not part of this project.',
                                  ),
                                  style: TextButton.styleFrom(
                                    foregroundColor: AppColors.primary,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: AppSpacing.sm,
                                    ),
                                    minimumSize: const Size(0, 36),
                                    tapTargetSize:
                                        MaterialTapTargetSize.shrinkWrap,
                                    textStyle: const TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  child: const Text('Create account'),
                                ),
                              ],
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            Text(
                              'Demo account: test@example.com / 123456',
                              textAlign: TextAlign.center,
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        );
                      },
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The app mark plus the wordmark, so the screen feels branded from the top.
class _BrandHeader extends StatelessWidget {
  const _BrandHeader();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: <Color>[AppColors.primary, AppColors.primaryDark],
            ),
            borderRadius: BorderRadius.circular(14),
          ),
          child: const Icon(
            Icons.shopping_bag_outlined,
            color: Colors.white,
            size: 26,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              const Text(
                'MINI SHOP',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 2.4,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                'Everyday essentials',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
