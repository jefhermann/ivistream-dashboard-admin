import 'package:auto_route/auto_route.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import 'package:ivistream_dashboard_admin/gen/assets.gen.dart';
import 'package:ivistream_dashboard_admin/src/app/theme/theme.dart';
import 'package:ivistream_dashboard_admin/src/features/auth/application/application.dart';
import 'package:ivistream_dashboard_admin/src/shared/shared.dart';

@RoutePage()
class AuthScreen extends HookConsumerWidget {
  const AuthScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final formKey = useMemoized(GlobalKey<FormState>.new);
    final emailController = useTextEditingController();
    final passwordController = useTextEditingController();
    final authState = ref.watch(authControllerProvider);
    final l10n = context.l10n;

    Future<void> submit() async {
      if (!(formKey.currentState?.validate() ?? false)) return;
      await ref
          .read(authControllerProvider.notifier)
          .login(email: emailController.text, password: passwordController.text);
    }

    final form = ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 420),
      child: AutofillGroup(
        child: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (!context.isDesktop) ...[const _BrandMark(), const SizedBox(height: 32)],
              Text(l10n.authTitle, style: context.textTheme.headlineMedium),
              const SizedBox(height: 8),
              Text(
                l10n.authSubtitle,
                style: context.textTheme.bodyMedium?.copyWith(color: context.colors.onSurfaceVariant),
              ),
              const SizedBox(height: 32),
              AppTextField(
                controller: emailController,
                label: l10n.authEmail,
                prefixIcon: LucideIcons.mail,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.username, AutofillHints.email],
                autofocus: true,
                validator: Validators.email(l10n.commonInvalidEmail),
              ),
              const SizedBox(height: 16),
              PasswordField(
                controller: passwordController,
                label: l10n.authPassword,
                textInputAction: TextInputAction.done,
                validator: Validators.required(l10n.commonRequiredField),
                onSubmitted: (_) => submit(),
              ),
              const SizedBox(height: 20),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 200),
                child: authState.hasError
                    ? Padding(
                        padding: const EdgeInsets.only(bottom: 16),
                        child: ErrorView(error: authState.error!, compact: true),
                      )
                    : const SizedBox.shrink(),
              ),
              AppButton(
                label: l10n.authSignIn,
                icon: LucideIcons.logIn,
                isLoading: authState.isLoading,
                expanded: true,
                onPressed: submit,
              ),
            ],
          ),
        ),
      ),
    );

    return Scaffold(
      body: Row(
        children: [
          if (context.isDesktop) const Expanded(child: _HeroPanel()),
          Expanded(
            child: Center(
              child: SingleChildScrollView(padding: const EdgeInsets.all(32), child: form),
            ),
          ),
        ],
      ),
    );
  }
}

class _BrandMark extends StatelessWidget {
  const _BrandMark({this.onDark = false});

  final bool onDark;

  @override
  Widget build(BuildContext context) {
    final color = onDark ? Colors.white : context.colors.onSurface;
    return Row(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Assets.images.logo.image(width: 44, height: 44, cacheWidth: 88),
        ),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('IviStream', style: context.textTheme.titleLarge?.copyWith(color: color)),
            Text(
              context.l10n.appTagline.toUpperCase(),
              style: context.textTheme.labelSmall?.copyWith(color: color.withValues(alpha: .7), letterSpacing: 1.2),
            ),
          ],
        ),
      ],
    );
  }
}

class _HeroPanel extends StatelessWidget {
  const _HeroPanel();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(48),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        gradient: const LinearGradient(
          colors: [AppColors.brand900, AppColors.brand700, AppColors.brand],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _BrandMark(onDark: true),
          const Spacer(),
          Text(
            l10n.authHeroTitle,
            style: context.textTheme.displaySmall?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w800,
              height: 1.15,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            l10n.authHeroSubtitle,
            style: context.textTheme.titleMedium?.copyWith(
              color: Colors.white.withValues(alpha: .85),
              fontWeight: FontWeight.w400,
            ),
          ),
          const SizedBox(height: 40),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              _HeroChip(icon: LucideIcons.clapperboard, label: l10n.navContents),
              _HeroChip(icon: LucideIcons.building2, label: l10n.navProducers),
              _HeroChip(icon: LucideIcons.users, label: l10n.navUsers),
              _HeroChip(icon: LucideIcons.chartColumn, label: l10n.navRevenues),
            ],
          ),
          const Spacer(),
        ],
      ),
    );
  }
}

class _HeroChip extends StatelessWidget {
  const _HeroChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
    decoration: BoxDecoration(
      color: Colors.white.withValues(alpha: .12),
      borderRadius: BorderRadius.circular(999),
      border: Border.all(color: Colors.white.withValues(alpha: .2)),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: Colors.white),
        const SizedBox(width: 8),
        Text(
          label,
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
        ),
      ],
    ),
  );
}
