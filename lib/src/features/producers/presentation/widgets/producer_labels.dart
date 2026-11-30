import 'package:ivistream_dashboard_admin/l10n/app_localizations.dart';
import 'package:ivistream_dashboard_admin/src/features/producers/data/data.dart';

extension ProducerMemberRoleLabel on ProducerMemberRole {
  String label(AppLocalizations l10n) => switch (this) {
    ProducerMemberRole.owner => l10n.producersRoleOwner,
    ProducerMemberRole.manager => l10n.producersRoleManager,
    ProducerMemberRole.comptable => l10n.producersRoleAccountant,
    ProducerMemberRole.viewer => l10n.producersRoleViewer,
  };
}
