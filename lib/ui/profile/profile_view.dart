import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../data/repositories/auth_repository.dart';
import '../../data/repositories/mock_auth_repository.dart';
import '../login/login_view.dart';
import 'profile_viewmodel.dart';

class ProfileView extends StatefulWidget {
  const ProfileView({super.key, this.authRepository});

  final AuthRepository? authRepository;

  @override
  State<ProfileView> createState() => _ProfileViewState();
}

class _ProfileViewState extends State<ProfileView> {
  late final AuthRepository _repository;

  @override
  void initState() {
    super.initState();
    _repository = widget.authRepository ?? MockAuthRepository();
  }

  Future<void> _handleLogout(
    BuildContext context,
    ProfileViewModel viewModel,
  ) async {
    await viewModel.logout();

    if (!context.mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Signed out'),
        backgroundColor: Colors.orange,
        duration: Duration(seconds: 2),
      ),
    );

    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute<void>(
        builder: (BuildContext context) => const LoginView(),
      ),
      (Route<dynamic> route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<ProfileViewModel>(
      create: (_) => ProfileViewModel(_repository)..loadProfile(),
      child: Scaffold(
        appBar: AppBar(title: const Text('Profile')),
        body: SafeArea(
          child: Consumer<ProfileViewModel>(
            builder:
                (
                  BuildContext context,
                  ProfileViewModel viewModel,
                  Widget? child,
                ) {
                  if (viewModel.isLoading) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  final String userEmail = viewModel.email ?? 'Guest';

                  return ListView(
                    padding: const EdgeInsets.all(AppSpacing.screenPadding),
                    children: <Widget>[
                      const SizedBox(height: AppSpacing.md),
                      Center(
                        child: Stack(
                          alignment: Alignment.center,
                          children: <Widget>[
                            CircleAvatar(
                              radius: 46,
                              backgroundColor: AppColors.primary.withAlpha(38),
                              child: const Icon(
                                Icons.person,
                                size: 54,
                                color: AppColors.primary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Center(
                        child: Text(
                          userEmail,
                          style: Theme.of(context).textTheme.titleLarge
                              ?.copyWith(fontWeight: FontWeight.bold),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Center(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.green.shade50,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: Colors.green.shade200),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: <Widget>[
                              Icon(
                                Icons.check_circle,
                                color: Colors.green.shade700,
                                size: 14,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                'Signed in',
                                style: TextStyle(
                                  color: Colors.green.shade700,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xl),
                      Card(
                        elevation: 0,
                        color: AppColors.surface,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                          side: const BorderSide(color: AppColors.border),
                        ),
                        child: Column(
                          children: <Widget>[
                            ListTile(
                              leading: const Icon(
                                Icons.email_outlined,
                                color: AppColors.textSecondary,
                              ),
                              title: const Text('Email'),
                              subtitle: Text(userEmail),
                            ),
                            const Divider(height: 1, color: AppColors.border),
                            ListTile(
                              leading: const Icon(
                                Icons.security_outlined,
                                color: AppColors.textSecondary,
                              ),
                              title: const Text('Account status'),
                              subtitle: const Text('Active and secure'),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xl),
                      SizedBox(
                        width: double.infinity,
                        height: 52,
                        child: OutlinedButton.icon(
                          onPressed: () => _handleLogout(context, viewModel),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.red.shade700,
                            side: BorderSide(
                              color: Colors.red.shade300,
                              width: 1.5,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          icon: const Icon(Icons.logout_rounded),
                          label: const Text(
                            'Sign out',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ],
                  );
                },
          ),
        ),
      ),
    );
  }
}
