import 'package:ivistream_dashboard_admin/l10n/app_localizations.dart';
import 'package:ivistream_dashboard_admin/src/features/auth/auth.dart';

extension AdminRoleLabel on AdminRole {
  String label(AppLocalizations l10n) => switch (this) {
    AdminRole.superAdmin => l10n.roleSuperAdmin,
    AdminRole.contentManager => l10n.roleContentManager,
    AdminRole.financeManager => l10n.roleFinanceManager,
    AdminRole.supportAgent => l10n.roleSupportAgent,
    AdminRole.analyst => l10n.roleAnalyst,
  };
}
