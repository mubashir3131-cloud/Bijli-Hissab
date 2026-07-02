// lib/screens/settings/account_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../providers/providers.dart';
import '../../repositories/auth_repository.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text_styles.dart';
import '../../theme/app_spacing.dart';
import '../../core/constants/route_names.dart';
import '../../core/utils/validators.dart';

class AccountScreen extends ConsumerStatefulWidget {
  const AccountScreen({super.key});

  @override
  ConsumerState<AccountScreen> createState() => _AccountScreenState();
}

class _AccountScreenState extends ConsumerState<AccountScreen> {
  final _emailCtrl = TextEditingController();
  final _passCtrl  = TextEditingController();
  final _formKey   = GlobalKey<FormState>();
  bool _loading    = false;
  bool _isCreating = false;
  bool _obscure    = true;

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  Future<void> _linkWithEmail() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      await ref.read(authRepositoryProvider).linkAnonymousToEmail(
        email: _emailCtrl.text.trim(),
        password: _passCtrl.text.trim(),
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Account saved! Your data is now protected.')),
      );
      context.pop();
    } on Exception catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(_friendlyError(e.toString()))),
      );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _linkWithGoogle() async {
    setState(() => _loading = true);
    try {
      await ref.read(authRepositoryProvider).linkAnonymousToGoogle();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Account linked! Your data is now protected.')),
      );
      context.pop();
    } on GoogleAccountAlreadyInUseException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(_friendlyError(e.toString()))),
      );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _signOut() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Sign Out?'),
        content: const Text('Are you sure you want to sign out?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          ElevatedButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Sign Out')),
        ],
      ),
    ) ?? false;
    if (!confirmed) return;
    await ref.read(authRepositoryProvider).signOut();
    if (!mounted) return;
    context.go(Routes.splash);
  }

  String _friendlyError(String raw) {
    if (raw.contains('email-already-in-use')) return 'This email is already registered. Please sign in instead.';
    if (raw.contains('weak-password')) return 'Password must be at least 6 characters.';
    if (raw.contains('invalid-email')) return 'Please enter a valid email address.';
    if (raw.contains('credential-already-in-use')) return 'This account is already linked to another profile.';
    return 'Something went wrong. Please try again.';
  }

  @override
  Widget build(BuildContext context) {
    final isDark  = Theme.of(context).brightness == Brightness.dark;
    final isAnon  = ref.watch(isAnonymousProvider);
    final user    = ref.watch(currentUserProvider);
    final count   = ref.watch(totalReadingCountProvider);

    return Scaffold(
      backgroundColor: isDark ? AppColors.backgroundDark : AppColors.backgroundLight,
      appBar: AppBar(title: const Text('Your Account'), backgroundColor: Colors.transparent),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.pagePadding),
        child: isAnon ? _AnonContent(
          emailCtrl: _emailCtrl,
          passCtrl: _passCtrl,
          formKey: _formKey,
          loading: _loading,
          isCreating: _isCreating,
          obscure: _obscure,
          count: count,
          isDark: isDark,
          onToggleCreate: () => setState(() => _isCreating = !_isCreating),
          onToggleObscure: () => setState(() => _obscure = !_obscure),
          onLinkEmail: _linkWithEmail,
          onLinkGoogle: _linkWithGoogle,
        )
        : _LinkedContent(user: user, isDark: isDark, onSignOut: _signOut),
      ),
    );
  }
}

class _AnonContent extends StatelessWidget {
  final TextEditingController emailCtrl, passCtrl;
  final GlobalKey<FormState> formKey;
  final bool loading, isCreating, obscure;
  final int count;
  final bool isDark;
  final VoidCallback onToggleCreate, onToggleObscure, onLinkEmail, onLinkGoogle;

  const _AnonContent({
    required this.emailCtrl, required this.passCtrl, required this.formKey,
    required this.loading, required this.isCreating, required this.obscure,
    required this.count, required this.isDark,
    required this.onToggleCreate, required this.onToggleObscure,
    required this.onLinkEmail, required this.onLinkGoogle,
  });

  @override
  Widget build(BuildContext context) {
    return Form(
      key: formKey,
      child: Column(
        children: [
          AppSpacing.gapXl,
          Container(
            width: 80, height: 80,
            decoration: const BoxDecoration(color: AppColors.accentLight, shape: BoxShape.circle),
            child: const Icon(Icons.lock_outline_rounded, size: 44, color: AppColors.accent),
          ),
          AppSpacing.gapLg,
          Text('Guest Account',
              style: AppTextStyles.headlineMedium.copyWith(
                  color: isDark ? AppColors.nearWhite : AppColors.nearBlack)),
          AppSpacing.gapLg,
          Container(
            padding: const EdgeInsets.all(AppSpacing.cardPadding),
            decoration: BoxDecoration(
              color: AppColors.accentLight,
              borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
              border: Border.all(color: AppColors.accent.withValues(alpha: 0.3)),
            ),
            child: Text(
              'You have $count readings saved in this session. Sign in to protect them if you reinstall the app or switch phones.',
              style: AppTextStyles.bodyMedium.copyWith(color: AppColors.nearBlack),
              textAlign: TextAlign.center,
            ),
          ),
          AppSpacing.gapXl,

          // Google button
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: loading ? null : onLinkGoogle,
              icon: const Text('G',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: Color(0xFF4285F4))),
              label: const Text('Continue with Google'),
            ),
          ),
          AppSpacing.gapMd,
          Row(children: [
            Expanded(child: Divider(color: isDark ? AppColors.borderDark : AppColors.borderLight)),
            Padding(padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Text('or', style: AppTextStyles.bodySmall.copyWith(color: AppColors.midGray))),
            Expanded(child: Divider(color: isDark ? AppColors.borderDark : AppColors.borderLight)),
          ]),
          AppSpacing.gapMd,

          // Email form
          TextFormField(
            controller: emailCtrl,
            validator: Validators.email,
            keyboardType: TextInputType.emailAddress,
            decoration: const InputDecoration(labelText: 'Email Address'),
          ),
          AppSpacing.gapSm,
          TextFormField(
            controller: passCtrl,
            validator: Validators.password,
            obscureText: obscure,
            decoration: InputDecoration(
              labelText: 'Password',
              suffixIcon: IconButton(
                icon: Icon(obscure ? Icons.visibility_off_outlined : Icons.visibility_outlined),
                onPressed: onToggleObscure,
              ),
            ),
          ),
          AppSpacing.gapLg,
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: loading ? null : onLinkEmail,
              child: loading
                  ? const SizedBox(height: 20, width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation(AppColors.nearBlack)))
                  : Text(isCreating ? 'Create Account & Save Data' : 'Sign In & Save Data'),
            ),
          ),
          AppSpacing.gapSm,
          TextButton(
            onPressed: onToggleCreate,
            child: Text(isCreating ? 'Already have an account? Sign In' : 'New here? Create Account'),
          ),
        ],
      ),
    );
  }
}

class _LinkedContent extends StatelessWidget {
  final dynamic user;
  final bool isDark;
  final VoidCallback onSignOut;
  const _LinkedContent({this.user, required this.isDark, required this.onSignOut});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        AppSpacing.gapXxl,
        Container(
          width: 80, height: 80,
          decoration: const BoxDecoration(
              color: Color(0xFFD4EDDA), shape: BoxShape.circle),
          child: const Icon(Icons.check_rounded, size: 44, color: Color(0xFF1E7E3A)),
        ),
        AppSpacing.gapLg,
        Text('Account Linked',
            style: AppTextStyles.headlineMedium.copyWith(
                color: isDark ? AppColors.nearWhite : AppColors.nearBlack)),
        AppSpacing.gapSm,
        Text(
          user?.email ?? 'Signed in',
          style: AppTextStyles.bodyLarge.copyWith(color: AppColors.midGray),
        ),
        AppSpacing.gapSm,
        Text('Your meter history is backed up and protected.',
            style: AppTextStyles.bodyMedium.copyWith(color: AppColors.midGray),
            textAlign: TextAlign.center),
        AppSpacing.gapXxl,
        SizedBox(
          width: double.infinity,
          child: OutlinedButton(onPressed: onSignOut, child: const Text('Sign Out')),
        ),
      ],
    );
  }
}
