import 'package:ivistream_dashboard_admin/l10n/app_localizations.dart';
import 'package:ivistream_dashboard_admin/src/features/auth/auth.dart';
import 'package:ivistream_dashboard_admin/src/shared/shared.dart';

extension TeamRoleLabelX on AdminRole {
  String label(AppLocalizations l10n) => switch (this) {
    AdminRole.superAdmin => l10n.roleSuperAdmin,
    AdminRole.contentManager => l10n.roleContentManager,
    AdminRole.financeManager => l10n.roleFinanceManager,
    AdminRole.supportAgent => l10n.roleSupportAgent,
    AdminRole.analyst => l10n.roleAnalyst,
  };

  StatusTone get tone => switch (this) {
    AdminRole.superAdmin => StatusTone.danger,
    AdminRole.contentManager => StatusTone.primary,
    AdminRole.financeManager => StatusTone.success,
    AdminRole.supportAgent => StatusTone.info,
    AdminRole.analyst => StatusTone.violet,
  };
}
