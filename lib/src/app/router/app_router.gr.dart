// dart format width=80
// GENERATED CODE - DO NOT MODIFY BY HAND

// **************************************************************************
// AutoRouterGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes

import 'package:auto_route/auto_route.dart' as _i21;
import 'package:ivistream_dashboard_admin/src/features/ads/presentation/screens/ads_screen.dart'
    as _i3;
import 'package:ivistream_dashboard_admin/src/features/auth/presentation/screens/auth_screen.dart'
    as _i4;
import 'package:ivistream_dashboard_admin/src/features/content_gender/presentation/screens/content_gender_screen.dart'
    as _i6;
import 'package:ivistream_dashboard_admin/src/features/contents/presentation/screens/add_content_screen.dart'
    as _i1;
import 'package:ivistream_dashboard_admin/src/features/contents/presentation/screens/content_detail_screen.dart'
    as _i5;
import 'package:ivistream_dashboard_admin/src/features/contents/presentation/screens/contents_screen.dart'
    as _i7;
import 'package:ivistream_dashboard_admin/src/features/contents/presentation/screens/contents_shell_screen.dart'
    as _i8;
import 'package:ivistream_dashboard_admin/src/features/contents/presentation/screens/edit_content_screen.dart'
    as _i12;
import 'package:ivistream_dashboard_admin/src/features/contents/presentation/screens/video_library_screen.dart'
    as _i19;
import 'package:ivistream_dashboard_admin/src/features/country/presentation/screens/country_screen.dart'
    as _i9;
import 'package:ivistream_dashboard_admin/src/features/dashboard/presentation/screens/dashboard_screen.dart'
    as _i10;
import 'package:ivistream_dashboard_admin/src/features/dashboard/presentation/screens/dashboard_shell_screen.dart'
    as _i11;
import 'package:ivistream_dashboard_admin/src/features/featured/presentation/screens/featured_screen.dart'
    as _i13;
import 'package:ivistream_dashboard_admin/src/features/person/presentation/screens/person_screen.dart'
    as _i14;
import 'package:ivistream_dashboard_admin/src/features/plans/presentation/screens/plans_screen.dart'
    as _i15;
import 'package:ivistream_dashboard_admin/src/features/producers/presentation/screens/producers_screen.dart'
    as _i16;
import 'package:ivistream_dashboard_admin/src/features/revenues/presentation/screens/revenues_screen.dart'
    as _i17;
import 'package:ivistream_dashboard_admin/src/features/team/presentation/screens/admin_team_screen.dart'
    as _i2;
import 'package:ivistream_dashboard_admin/src/features/users/presentation/screens/users_screen.dart'
    as _i18;
import 'package:ivistream_dashboard_admin/src/features/withdrawals/presentation/screens/withdrawals_screen.dart'
    as _i20;
import 'package:material_ui/material_ui.dart' as _i22;

/// generated route for
/// [_i1.AddContentScreen]
class AddContentRoute extends _i21.PageRouteInfo<void> {
  const AddContentRoute({List<_i21.PageRouteInfo>? children})
    : super(AddContentRoute.name, initialChildren: children);

  static const String name = 'AddContentRoute';

  static _i21.PageInfo page = _i21.PageInfo(
    name,
    builder: (data) {
      return const _i1.AddContentScreen();
    },
  );
}

/// generated route for
/// [_i2.AdminTeamScreen]
class AdminTeamRoute extends _i21.PageRouteInfo<void> {
  const AdminTeamRoute({List<_i21.PageRouteInfo>? children})
    : super(AdminTeamRoute.name, initialChildren: children);

  static const String name = 'AdminTeamRoute';

  static _i21.PageInfo page = _i21.PageInfo(
    name,
    builder: (data) {
      return const _i2.AdminTeamScreen();
    },
  );
}

/// generated route for
/// [_i3.AdsScreen]
class AdsRoute extends _i21.PageRouteInfo<void> {
  const AdsRoute({List<_i21.PageRouteInfo>? children})
    : super(AdsRoute.name, initialChildren: children);

  static const String name = 'AdsRoute';

  static _i21.PageInfo page = _i21.PageInfo(
    name,
    builder: (data) {
      return const _i3.AdsScreen();
    },
  );
}

/// generated route for
/// [_i4.AuthScreen]
class AuthRoute extends _i21.PageRouteInfo<void> {
  const AuthRoute({List<_i21.PageRouteInfo>? children})
    : super(AuthRoute.name, initialChildren: children);

  static const String name = 'AuthRoute';

  static _i21.PageInfo page = _i21.PageInfo(
    name,
    builder: (data) {
      return const _i4.AuthScreen();
    },
  );
}

/// generated route for
/// [_i5.ContentDetailScreen]
class ContentDetailRoute extends _i21.PageRouteInfo<ContentDetailRouteArgs> {
  ContentDetailRoute({
    required String contentId,
    _i22.Key? key,
    List<_i21.PageRouteInfo>? children,
  }) : super(
         ContentDetailRoute.name,
         args: ContentDetailRouteArgs(contentId: contentId, key: key),
         rawPathParams: {'contentId': contentId},
         initialChildren: children,
       );

  static const String name = 'ContentDetailRoute';

  static _i21.PageInfo page = _i21.PageInfo(
    name,
    builder: (data) {
      final pathParams = data.inheritedPathParams;
      final args = data.argsAs<ContentDetailRouteArgs>(
        orElse: () => ContentDetailRouteArgs(
          contentId: pathParams.getString('contentId'),
        ),
      );
      return _i5.ContentDetailScreen(contentId: args.contentId, key: args.key);
    },
  );
}

class ContentDetailRouteArgs {
  const ContentDetailRouteArgs({required this.contentId, this.key});

  final String contentId;

  final _i22.Key? key;

  @override
  String toString() {
    return 'ContentDetailRouteArgs{contentId: $contentId, key: $key}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! ContentDetailRouteArgs) return false;
    return contentId == other.contentId && key == other.key;
  }

  @override
  int get hashCode => contentId.hashCode ^ key.hashCode;
}

/// generated route for
/// [_i6.ContentGenderScreen]
class ContentGenderRoute extends _i21.PageRouteInfo<void> {
  const ContentGenderRoute({List<_i21.PageRouteInfo>? children})
    : super(ContentGenderRoute.name, initialChildren: children);

  static const String name = 'ContentGenderRoute';

  static _i21.PageInfo page = _i21.PageInfo(
    name,
    builder: (data) {
      return const _i6.ContentGenderScreen();
    },
  );
}

/// generated route for
/// [_i7.ContentsScreen]
class ContentsRoute extends _i21.PageRouteInfo<void> {
  const ContentsRoute({List<_i21.PageRouteInfo>? children})
    : super(ContentsRoute.name, initialChildren: children);

  static const String name = 'ContentsRoute';

  static _i21.PageInfo page = _i21.PageInfo(
    name,
    builder: (data) {
      return const _i7.ContentsScreen();
    },
  );
}

/// generated route for
/// [_i8.ContentsShellScreen]
class ContentsShellRoute extends _i21.PageRouteInfo<void> {
  const ContentsShellRoute({List<_i21.PageRouteInfo>? children})
    : super(ContentsShellRoute.name, initialChildren: children);

  static const String name = 'ContentsShellRoute';

  static _i21.PageInfo page = _i21.PageInfo(
    name,
    builder: (data) {
      return const _i8.ContentsShellScreen();
    },
  );
}

/// generated route for
/// [_i9.CountryScreen]
class CountryRoute extends _i21.PageRouteInfo<void> {
  const CountryRoute({List<_i21.PageRouteInfo>? children})
    : super(CountryRoute.name, initialChildren: children);

  static const String name = 'CountryRoute';

  static _i21.PageInfo page = _i21.PageInfo(
    name,
    builder: (data) {
      return const _i9.CountryScreen();
    },
  );
}

/// generated route for
/// [_i10.DashboardScreen]
class DashboardRoute extends _i21.PageRouteInfo<void> {
  const DashboardRoute({List<_i21.PageRouteInfo>? children})
    : super(DashboardRoute.name, initialChildren: children);

  static const String name = 'DashboardRoute';

  static _i21.PageInfo page = _i21.PageInfo(
    name,
    builder: (data) {
      return const _i10.DashboardScreen();
    },
  );
}

/// generated route for
/// [_i11.DashboardShellScreen]
class DashboardShellRoute extends _i21.PageRouteInfo<void> {
  const DashboardShellRoute({List<_i21.PageRouteInfo>? children})
    : super(DashboardShellRoute.name, initialChildren: children);

  static const String name = 'DashboardShellRoute';

  static _i21.PageInfo page = _i21.PageInfo(
    name,
    builder: (data) {
      return const _i11.DashboardShellScreen();
    },
  );
}

/// generated route for
/// [_i12.EditContentScreen]
class EditContentRoute extends _i21.PageRouteInfo<EditContentRouteArgs> {
  EditContentRoute({
    required String contentId,
    _i22.Key? key,
    List<_i21.PageRouteInfo>? children,
  }) : super(
         EditContentRoute.name,
         args: EditContentRouteArgs(contentId: contentId, key: key),
         rawPathParams: {'contentId': contentId},
         initialChildren: children,
       );

  static const String name = 'EditContentRoute';

  static _i21.PageInfo page = _i21.PageInfo(
    name,
    builder: (data) {
      final pathParams = data.inheritedPathParams;
      final args = data.argsAs<EditContentRouteArgs>(
        orElse: () =>
            EditContentRouteArgs(contentId: pathParams.getString('contentId')),
      );
      return _i12.EditContentScreen(contentId: args.contentId, key: args.key);
    },
  );
}

class EditContentRouteArgs {
  const EditContentRouteArgs({required this.contentId, this.key});

  final String contentId;

  final _i22.Key? key;

  @override
  String toString() {
    return 'EditContentRouteArgs{contentId: $contentId, key: $key}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! EditContentRouteArgs) return false;
    return contentId == other.contentId && key == other.key;
  }

  @override
  int get hashCode => contentId.hashCode ^ key.hashCode;
}

/// generated route for
/// [_i13.FeaturedScreen]
class FeaturedRoute extends _i21.PageRouteInfo<void> {
  const FeaturedRoute({List<_i21.PageRouteInfo>? children})
    : super(FeaturedRoute.name, initialChildren: children);

  static const String name = 'FeaturedRoute';

  static _i21.PageInfo page = _i21.PageInfo(
    name,
    builder: (data) {
      return const _i13.FeaturedScreen();
    },
  );
}

/// generated route for
/// [_i14.PersonScreen]
class PersonRoute extends _i21.PageRouteInfo<void> {
  const PersonRoute({List<_i21.PageRouteInfo>? children})
    : super(PersonRoute.name, initialChildren: children);

  static const String name = 'PersonRoute';

  static _i21.PageInfo page = _i21.PageInfo(
    name,
    builder: (data) {
      return const _i14.PersonScreen();
    },
  );
}

/// generated route for
/// [_i15.PlansScreen]
class PlansRoute extends _i21.PageRouteInfo<void> {
  const PlansRoute({List<_i21.PageRouteInfo>? children})
    : super(PlansRoute.name, initialChildren: children);

  static const String name = 'PlansRoute';

  static _i21.PageInfo page = _i21.PageInfo(
    name,
    builder: (data) {
      return const _i15.PlansScreen();
    },
  );
}

/// generated route for
/// [_i16.ProducersScreen]
class ProducersRoute extends _i21.PageRouteInfo<void> {
  const ProducersRoute({List<_i21.PageRouteInfo>? children})
    : super(ProducersRoute.name, initialChildren: children);

  static const String name = 'ProducersRoute';

  static _i21.PageInfo page = _i21.PageInfo(
    name,
    builder: (data) {
      return const _i16.ProducersScreen();
    },
  );
}

/// generated route for
/// [_i17.RevenuesScreen]
class RevenuesRoute extends _i21.PageRouteInfo<void> {
  const RevenuesRoute({List<_i21.PageRouteInfo>? children})
    : super(RevenuesRoute.name, initialChildren: children);

  static const String name = 'RevenuesRoute';

  static _i21.PageInfo page = _i21.PageInfo(
    name,
    builder: (data) {
      return const _i17.RevenuesScreen();
    },
  );
}

/// generated route for
/// [_i18.UsersScreen]
class UsersRoute extends _i21.PageRouteInfo<void> {
  const UsersRoute({List<_i21.PageRouteInfo>? children})
    : super(UsersRoute.name, initialChildren: children);

  static const String name = 'UsersRoute';

  static _i21.PageInfo page = _i21.PageInfo(
    name,
    builder: (data) {
      return const _i18.UsersScreen();
    },
  );
}

/// generated route for
/// [_i19.VideoLibraryScreen]
class VideoLibraryRoute extends _i21.PageRouteInfo<void> {
  const VideoLibraryRoute({List<_i21.PageRouteInfo>? children})
    : super(VideoLibraryRoute.name, initialChildren: children);

  static const String name = 'VideoLibraryRoute';

  static _i21.PageInfo page = _i21.PageInfo(
    name,
    builder: (data) {
      return const _i19.VideoLibraryScreen();
    },
  );
}

/// generated route for
/// [_i20.WithdrawalsScreen]
class WithdrawalsRoute extends _i21.PageRouteInfo<void> {
  const WithdrawalsRoute({List<_i21.PageRouteInfo>? children})
    : super(WithdrawalsRoute.name, initialChildren: children);

  static const String name = 'WithdrawalsRoute';

  static _i21.PageInfo page = _i21.PageInfo(
    name,
    builder: (data) {
      return const _i20.WithdrawalsScreen();
    },
  );
}
