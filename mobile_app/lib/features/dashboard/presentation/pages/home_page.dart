import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_dimensions.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/router/route_names.dart';
import '../../../authentication/data/repositories/api_auth_repository.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/errors/app_exception.dart';

final apiAuthRepositoryProvider = Provider<ApiAuthRepository>(
  (ref) => ApiAuthRepository(ref.watch(apiClientProvider)),
);

class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> {
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;
  bool _isSigningIn = false;

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: AppColors.referenceNavy,
        statusBarIconBrightness: Brightness.light,
        systemNavigationBarColor: AppColors.referenceNavy,
        systemNavigationBarIconBrightness: Brightness.light,
      ),
      child: Scaffold(
        backgroundColor: AppColors.referenceNavy,
        body: LayoutBuilder(
          builder: (context, constraints) {
            return Stack(
              fit: StackFit.expand,
              children: [
                ClipRect(
                  child: Image.asset(
                    'assets/images/rinson-chory-2vPGGOU-wLA-unsplash.jpg',
                    fit: BoxFit.cover,
                    alignment: Alignment.center,
                    filterQuality: FilterQuality.high,
                  ),
                ),
                const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Color(0x000F172A),
                        Color(0x0818395A),
                        Color(0x3B0F172A),
                        Color(0x7A0F172A),
                        Color(0xA60F172A),
                      ],
                      stops: [0, 0.30, 0.58, 0.80, 1],
                    ),
                  ),
                ),
                SafeArea(
                  child: SingleChildScrollView(
                    keyboardDismissBehavior:
                        ScrollViewKeyboardDismissBehavior.onDrag,
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.lg,
                    ),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: constraints.maxHeight,
                      ),
                      child: Column(
                        children: [
                          SizedBox(height: constraints.maxHeight * 0.14),
                          const _BrandMark(),
                          const SizedBox(height: AppSpacing.lg),
                          Text(
                            'Vessel Draft\nSurvey',
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.headlineLarge
                                ?.copyWith(
                                  color: Colors.white,
                                  fontSize: 34,
                                  height: 1.04,
                                  letterSpacing: -0.8,
                                  fontWeight: FontWeight.w800,
                                ),
                          ),
                          SizedBox(height: constraints.maxHeight * 0.10),
                          _LoginCard(
                            usernameController: _usernameController,
                            passwordController: _passwordController,
                            obscurePassword: _obscurePassword,
                            onTogglePassword: () {
                              setState(
                                () => _obscurePassword = !_obscurePassword,
                              );
                            },
                          ),
                          const SizedBox(height: AppSpacing.lg),
                          SizedBox(
                            width: double.infinity,
                            height: 58,
                            child: FilledButton(
                              onPressed: _isSigningIn ? null : _signIn,
                              style: FilledButton.styleFrom(
                                backgroundColor: AppColors.referenceActionBlue,
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(29),
                                ),
                              ),
                              child: Text(
                                _isSigningIn ? 'Signing in…' : 'Login',
                                style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 0.2,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: AppSpacing.lg),
                          TextButton.icon(
                            onPressed: _showOfflineNotice,
                            icon: const Icon(
                              Icons.file_download_outlined,
                              size: 30,
                            ),
                            label: const Text(
                              'Work Offline',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            style: TextButton.styleFrom(
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppSpacing.md,
                                vertical: AppSpacing.sm,
                              ),
                            ),
                          ),
                          const SizedBox(height: AppSpacing.xl),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Future<void> _signIn() async {
    final identifier = _usernameController.text.trim();
    final password = _passwordController.text;
    if (identifier.isEmpty || password.isEmpty) {
      _showMessage('Enter your username/email and password.');
      return;
    }

    setState(() => _isSigningIn = true);
    try {
      await ref
          .read(apiAuthRepositoryProvider)
          .signIn(identifier: identifier, password: password);
      if (mounted) context.goNamed(RouteNames.dashboard);
    } on AppException catch (error) {
      if (mounted) _showMessage(error.message);
    } finally {
      if (mounted) setState(() => _isSigningIn = false);
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  void _showOfflineNotice() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Offline mode is available for previously authorized users and local data.',
        ),
      ),
    );
  }
}

class _BrandMark extends StatelessWidget {
  const _BrandMark();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 112,
      height: 112,
      decoration: BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
        border: Border.all(
          color: AppColors.referenceBlue.withValues(alpha: 0.24),
          width: 2,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x400F172A),
            blurRadius: 18,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: const Icon(
        Icons.directions_boat_filled,
        color: Colors.black,
        size: 56,
      ),
    );
  }
}

class _LoginCard extends StatelessWidget {
  const _LoginCard({
    required this.usernameController,
    required this.passwordController,
    required this.obscurePassword,
    required this.onTogglePassword,
  });

  final TextEditingController usernameController;
  final TextEditingController passwordController;
  final bool obscurePassword;
  final VoidCallback onTogglePassword;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: Material(
        color: Colors.white,
        child: Column(
          children: [
            _LoginField(
              controller: usernameController,
              icon: Icons.person_outline_rounded,
              hintText: 'Username',
              textInputAction: TextInputAction.next,
            ),
            _LoginField(
              controller: passwordController,
              icon: Icons.lock_outline_rounded,
              hintText: 'Password',
              obscureText: obscurePassword,
              textInputAction: TextInputAction.done,
              trailing: IconButton(
                onPressed: onTogglePassword,
                tooltip: obscurePassword ? 'Show password' : 'Hide password',
                icon: Icon(
                  obscurePassword
                      ? Icons.visibility_off_outlined
                      : Icons.visibility_outlined,
                  color: AppColors.referenceIconBlue,
                  size: AppDimensions.iconSize + 4,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LoginField extends StatelessWidget {
  const _LoginField({
    required this.controller,
    required this.icon,
    required this.hintText,
    this.obscureText = false,
    this.textInputAction,
    this.trailing,
  });

  final TextEditingController controller;
  final IconData icon;
  final String hintText;
  final bool obscureText;
  final TextInputAction? textInputAction;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final trailingWidget = trailing;

    return SizedBox(
      height: 78,
      child: Row(
        children: [
          const SizedBox(width: AppSpacing.lg),
          Icon(icon, color: AppColors.referenceIconBlue, size: 32),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: TextField(
              controller: controller,
              obscureText: obscureText,
              textInputAction: textInputAction,
              style: const TextStyle(
                color: AppColors.referenceBlue,
                fontSize: 18,
                fontWeight: FontWeight.w500,
              ),
              decoration: InputDecoration(
                hintText: hintText,
                hintStyle: const TextStyle(
                  color: AppColors.referenceBlue,
                  fontSize: 20,
                  fontWeight: FontWeight.w400,
                ),
                border: const UnderlineInputBorder(
                  borderSide: BorderSide(color: Color(0xFFD7E2EE)),
                ),
                enabledBorder: const UnderlineInputBorder(
                  borderSide: BorderSide(color: Color(0xFFD7E2EE)),
                ),
                focusedBorder: const UnderlineInputBorder(
                  borderSide: BorderSide(
                    color: AppColors.referenceActionBlue,
                    width: 2,
                  ),
                ),
                isDense: true,
                contentPadding: const EdgeInsets.only(bottom: 8),
              ),
            ),
          ),
          ?trailingWidget,
          const SizedBox(width: AppSpacing.sm),
        ],
      ),
    );
  }
}
