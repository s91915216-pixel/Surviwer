import 'package:surviwer/core/widgets/async_action_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/config/app_config.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_dimensions.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/router/route_names.dart';
import '../../../authentication/presentation/providers/auth_providers.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/errors/app_exception.dart';

final apiAuthRepositoryProvider = authRepositoryProvider;

class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key, this.restoreSession = false});

  final bool restoreSession;

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> {
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;
  bool _isSigningIn = false;
  late final bool _checkingSession;

  @override
  void initState() {
    super.initState();
    _checkingSession = widget.restoreSession;
    if (_checkingSession) _restoreSession();
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_checkingSession) return const _StartupSplash();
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
                          Align(
                            alignment: Alignment.centerRight,
                            child: AsyncTextButton(
                              onPressed: _showForgotPassword,
                              child: const Text(
                                'Forgot password?',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 15,
                                ),
                              ),
                            ),
                          ),
                          AsyncTextButton(
                            onPressed: _checkingSession ? null : _showOtpLogin,
                            child: const Text(
                              'Login with email / mobile OTP',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 15,
                              ),
                            ),
                          ),
                          const SizedBox(height: AppSpacing.lg),
                          SizedBox(
                            width: double.infinity,
                            height: 58,
                            child: AsyncFilledButton(
                              onPressed: _isSigningIn || _checkingSession
                                  ? null
                                  : _signIn,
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
                          AsyncTextButton(
                            onPressed: _checkingSession ? null : _showRegister,
                            child: const Text(
                              'Create a new account',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 15,
                              ),
                            ),
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          AsyncTextButton.icon(
                            onPressed: _showSupport,
                            icon: const Icon(
                              Icons.support_agent_outlined,
                              size: 26,
                            ),
                            label: const Text(
                              'Support',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 17,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            style: TextButton.styleFrom(
                              foregroundColor: Colors.white,
                            ),
                          ),
                          AsyncTextButton(
                            onPressed: () => context.push('/privacy'),
                            child: const Text(
                              'Privacy and evidence storage',
                              style: TextStyle(color: Colors.white),
                            ),
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          AsyncTextButton.icon(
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

  Future<void> _restoreSession() async {
    var restoreDashboard = false;
    try {
      final token = await ref.read(apiClientProvider).readAccessToken();
      if (token == null || token.isEmpty) return;
      final previousUser = await ref.read(apiClientProvider).readCachedUser();
      final response = await ref
          .read(apiClientProvider)
          .get<Map<String, dynamic>>('/api/v1/auth/me');
      final user = response.data?['user'] as Map<String, dynamic>?;
      if (user == null ||
          user['is_active'] != true ||
          (previousUser != null && previousUser['role'] != user['role']))
        throw const ApiException('Account is inactive.', statusCode: 403);
      await ref.read(apiClientProvider).saveCachedUser(user);
      restoreDashboard = true;
    } catch (error) {
      final serverRejected =
          error is ApiException &&
          (error.statusCode == 401 || error.statusCode == 403);
      if (!serverRejected &&
          AppConfig.allowOfflineAccess &&
          await ref.read(apiClientProvider).hasValidOfflineSession()) {
        restoreDashboard = true;
      } else {
        await ref.read(apiClientProvider).clearAccessToken();
        if (serverRejected) {
          await ref.read(apiClientProvider).clearCachedUser();
        }
      }
    } finally {
      if (mounted) {
        context.goNamed(
          restoreDashboard ? RouteNames.dashboard : RouteNames.home,
        );
      }
    }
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

  Future<void> _showForgotPassword() async {
    final formKey = GlobalKey<FormState>();
    final identifierController = TextEditingController();
    final codeController = TextEditingController();
    final passwordController = TextEditingController();
    String? challengeId;
    var busy = false;
    final completed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Reset password'),
          content: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: identifierController,
                  validator: (v) => (v?.trim().length ?? 0) < 3
                      ? 'Enter a valid email, username or mobile number.'
                      : null,
                  decoration: const InputDecoration(
                    labelText: 'Email or mobile number',
                  ),
                ),
                if (challengeId != null) ...[
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: codeController,
                    validator: (v) =>
                        v == null || !RegExp(r'^\d{6}$').hasMatch(v.trim())
                        ? 'Enter the 6-digit code. Codes expire after 10 minutes.'
                        : null,
                    keyboardType: TextInputType.number,
                    maxLength: 6,
                    decoration: const InputDecoration(
                      labelText: '6-digit verification code',
                    ),
                  ),
                  TextFormField(
                    controller: passwordController,
                    validator: (v) => (v?.length ?? 0) < 8
                        ? 'Use at least 8 characters.'
                        : null,
                    obscureText: true,
                    decoration: const InputDecoration(
                      labelText: 'New password (8+ characters)',
                    ),
                  ),
                ],
              ],
            ),
          ),
          actions: [
            AsyncTextButton(
              onPressed: busy
                  ? null
                  : () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel'),
            ),
            AsyncFilledButton(
              onPressed: busy
                  ? null
                  : () async {
                      if (!formKey.currentState!.validate()) return;
                      setDialogState(() => busy = true);
                      try {
                        if (challengeId == null) {
                          challengeId = await ref
                              .read(apiAuthRepositoryProvider)
                              .requestOtp(
                                identifier: identifierController.text,
                                purpose: 'password_reset',
                              );
                          if (dialogContext.mounted) {
                            ScaffoldMessenger.of(dialogContext).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'Reset code sent to the registered contact.',
                                ),
                              ),
                            );
                          }
                        } else {
                          await ref
                              .read(apiAuthRepositoryProvider)
                              .resetPassword(
                                challengeId: challengeId!,
                                code: codeController.text,
                                newPassword: passwordController.text,
                              );
                          if (dialogContext.mounted) {
                            Navigator.pop(dialogContext, true);
                          }
                        }
                      } catch (error) {
                        if (dialogContext.mounted) {
                          ScaffoldMessenger.of(dialogContext).showSnackBar(
                            SnackBar(content: Text(error.toString())),
                          );
                        }
                      } finally {
                        if (dialogContext.mounted) {
                          setDialogState(() => busy = false);
                        }
                      }
                    },
              child: Text(challengeId == null ? 'Send code' : 'Reset password'),
            ),
          ],
        ),
      ),
    );
    identifierController.dispose();
    codeController.dispose();
    passwordController.dispose();
    if (completed == true && mounted) {
      _showMessage('Password reset successfully.');
    }
  }

  Future<void> _showOtpLogin() async {
    final formKey = GlobalKey<FormState>();
    final identifierController = TextEditingController(
      text: _usernameController.text.trim(),
    );
    final codeController = TextEditingController();
    String? challengeId;
    var busy = false;
    final verified = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Login with OTP'),
          content: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: identifierController,
                  validator: (v) => (v?.trim().length ?? 0) < 3
                      ? 'Enter a valid email, username or mobile number.'
                      : null,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(
                    labelText: 'Email or mobile number',
                  ),
                ),
                if (challengeId != null) ...[
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: codeController,
                    validator: (v) =>
                        v == null || !RegExp(r'^\d{6}$').hasMatch(v.trim())
                        ? 'Enter the 6-digit code. Codes expire after 10 minutes.'
                        : null,
                    keyboardType: TextInputType.number,
                    maxLength: 6,
                    decoration: const InputDecoration(
                      labelText: '6-digit verification code',
                    ),
                  ),
                ],
              ],
            ),
          ),
          actions: [
            AsyncTextButton(
              onPressed: busy
                  ? null
                  : () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel'),
            ),
            AsyncFilledButton(
              onPressed: busy
                  ? null
                  : () async {
                      if (!formKey.currentState!.validate()) return;
                      setDialogState(() => busy = true);
                      try {
                        if (challengeId == null) {
                          challengeId = await ref
                              .read(apiAuthRepositoryProvider)
                              .requestOtp(
                                identifier: identifierController.text,
                              );
                          if (dialogContext.mounted) {
                            ScaffoldMessenger.of(dialogContext).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'Verification code sent to the registered contact.',
                                ),
                              ),
                            );
                          }
                        } else {
                          await ref
                              .read(apiAuthRepositoryProvider)
                              .verifyOtp(
                                challengeId: challengeId!,
                                code: codeController.text,
                              );
                          if (dialogContext.mounted) {
                            Navigator.pop(dialogContext, true);
                          }
                        }
                      } catch (error) {
                        if (dialogContext.mounted) {
                          ScaffoldMessenger.of(dialogContext).showSnackBar(
                            SnackBar(content: Text(error.toString())),
                          );
                        }
                      } finally {
                        if (dialogContext.mounted) {
                          setDialogState(() => busy = false);
                        }
                      }
                    },
              child: Text(challengeId == null ? 'Send code' : 'Verify & Login'),
            ),
          ],
        ),
      ),
    );
    identifierController.dispose();
    codeController.dispose();
    if (verified == true && mounted) context.goNamed(RouteNames.dashboard);
  }

  void _showSupport() {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Support'),
        content: const Text(
          'Please contact your assigned administrator for login, vessel or survey support.',
        ),
        actions: [
          AsyncTextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Future<void> _showRegister() async {
    final formKey = GlobalKey<FormState>();
    final nameController = TextEditingController();
    final emailController = TextEditingController();
    final passwordController = TextEditingController();
    final confirmController = TextEditingController();
    var busy = false;
    final created = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Create account'),
          content: Form(
            key: formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: nameController,
                    validator: (v) => v == null || v.trim().isEmpty
                        ? 'Enter your full name.'
                        : null,
                    decoration: const InputDecoration(labelText: 'Full name'),
                  ),
                  TextFormField(
                    controller: emailController,
                    validator: (v) =>
                        v == null ||
                            !RegExp(
                              r'^[^\s@]+@[^\s@]+\.[^\s@]+$',
                            ).hasMatch(v.trim())
                        ? 'Enter a valid email address.'
                        : null,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(labelText: 'Email'),
                  ),
                  TextFormField(
                    controller: passwordController,
                    validator: (v) => (v?.length ?? 0) < 8
                        ? 'Use at least 8 characters.'
                        : null,
                    obscureText: true,
                    decoration: const InputDecoration(
                      labelText: 'Password (8+ characters)',
                    ),
                  ),
                  TextFormField(
                    controller: confirmController,
                    validator: (v) => v != passwordController.text
                        ? 'Passwords do not match.'
                        : null,
                    obscureText: true,
                    decoration: const InputDecoration(
                      labelText: 'Confirm password',
                    ),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            AsyncTextButton(
              onPressed: busy
                  ? null
                  : () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel'),
            ),
            AsyncFilledButton(
              onPressed: busy
                  ? null
                  : () async {
                      if (!formKey.currentState!.validate()) return;
                      if (nameController.text.trim().isEmpty ||
                          emailController.text.trim().isEmpty ||
                          passwordController.text.length < 8) {
                        ScaffoldMessenger.of(dialogContext).showSnackBar(
                          const SnackBar(
                            content: Text(
                              'Enter name, email and an 8+ character password.',
                            ),
                          ),
                        );
                        return;
                      }
                      if (passwordController.text != confirmController.text) {
                        ScaffoldMessenger.of(dialogContext).showSnackBar(
                          const SnackBar(
                            content: Text('Passwords do not match.'),
                          ),
                        );
                        return;
                      }
                      setDialogState(() => busy = true);
                      try {
                        await ref
                            .read(apiAuthRepositoryProvider)
                            .register(
                              name: nameController.text,
                              email: emailController.text,
                              password: passwordController.text,
                            );
                        if (dialogContext.mounted) {
                          Navigator.pop(dialogContext, true);
                        }
                      } catch (error) {
                        if (dialogContext.mounted) {
                          ScaffoldMessenger.of(dialogContext).showSnackBar(
                            SnackBar(content: Text(error.toString())),
                          );
                        }
                      } finally {
                        if (dialogContext.mounted) {
                          setDialogState(() => busy = false);
                        }
                      }
                    },
              child: Text(busy ? 'Creating…' : 'Create account'),
            ),
          ],
        ),
      ),
    );
    nameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    confirmController.dispose();
    if (created == true && mounted) context.goNamed(RouteNames.dashboard);
  }
}

class _StartupSplash extends StatelessWidget {
  const _StartupSplash();

  @override
  Widget build(BuildContext context) =>
      const AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.light,
        child: Scaffold(
          backgroundColor: AppColors.referenceNavy,
          body: SafeArea(
            child: Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _BrandMark(),
                    SizedBox(height: 24),
                    Text(
                      'Vessel Draft\nSurvey',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 30,
                        height: 1.1,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    SizedBox(height: 32),
                    SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                        semanticsLabel: 'Checking saved session',
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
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
              trailing: AsyncIconButton(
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
