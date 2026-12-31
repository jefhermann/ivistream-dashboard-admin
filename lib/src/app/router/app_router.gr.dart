// dart format width=80
// GENERATED CODE - DO NOT MODIFY BY HAND

// **************************************************************************
// AutoRouterGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes

import 'package:auto_route/auto_route.dart' as _i19;
import 'package:ivistream_dashboard_admin/src/features/ads/presentation/screens/ads_screen.dart'
    deferred as _i3;
import 'package:ivistream_dashboard_admin/src/features/auth/presentation/screens/auth_screen.dart'
    deferred as _i4;
import 'package:ivistream_dashboard_admin/src/features/content_gender/presentation/screens/content_gender_screen.dart'
    deferred as _i6;
import 'package:ivistream_dashboard_admin/src/features/contents/presentation/screens/add_content_screen.dart'
    deferred as _i1;
import 'package:ivistream_dashboard_admin/src/features/contents/presentation/screens/content_detail_screen.dart'
    deferred as _i5;
import 'package:ivistream_dashboard_admin/src/features/contents/presentation/screens/contents_screen.dart'
    deferred as _i7;
import 'package:ivistream_dashboard_admin/src/features/contents/presentation/screens/contents_shell_screen.dart'
    deferred as _i8;
import 'package:ivistream_dashboard_admin/src/features/contents/presentation/screens/edit_content_screen.dart'
    deferred as _i12;
import 'package:ivistream_dashboard_admin/src/features/contents/presentation/screens/video_library_screen.dart'
    deferred as _i18;
import 'package:ivistream_dashboard_admin/src/features/country/presentation/screens/country_screen.dart'
    deferred as _i9;
import 'package:ivistream_dashboard_admin/src/features/dashboard/presentation/screens/dashboard_screen.dart'
    deferred as _i10;
import 'package:ivistream_dashboard_admin/src/features/dashboard/presentation/screens/dashboard_shell_screen.dart'
    deferred as _i11;
import 'package:ivistream_dashboard_admin/src/features/featured/presentation/screens/featured_screen.dart'
    deferred as _i13;
import 'package:ivistream_dashboard_admin/src/features/person/presentation/screens/person_screen.dart'
    deferred as _i14;
import 'package:ivistream_dashboard_admin/src/features/producers/presentation/screens/producers_screen.dart'
    deferred as _i15;
import 'package:ivistream_dashboard_admin/src/features/revenues/presentation/screens/revenues_screen.dart'
    deferred as _i16;
import 'package:ivistream_dashboard_admin/src/features/team/presentation/screens/admin_team_screen.dart'
    deferred as _i2;
import 'package:ivistream_dashboard_admin/src/features/users/presentation/screens/users_screen.dart'
    deferred as _i17;
import 'package:material_ui/material_ui.dart' as _i20;

/// generated route for
/// [_i1.AddContentScreen]
class AddContentRoute extends _i19.PageRouteInfo<void> {
  const AddContentRoute({List<_i19.PageRouteInfo>? children})
    : super(AddContentRoute.name, initialChildren: children);

  static const String name = 'AddContentRoute';

  static _i19.PageInfo page = _i19.PageInfo(
    name,
    builder: (data) {
      return _i19.DeferredWidget(_i1.loadLibrary, () => _i1.AddContentScreen());
    },
  );
}

/// generated route for
/// [_i2.AdminTeamScreen]
class AdminTeamRoute extends _i19.PageRouteInfo<void> {
  const AdminTeamRoute({List<_i19.PageRouteInfo>? children})
    : super(AdminTeamRoute.name, initialChildren: children);

  static const String name = 'AdminTeamRoute';

  static _i19.PageInfo page = _i19.PageInfo(
    name,
    builder: (data) {
      return _i19.DeferredWidget(_i2.loadLibrary, () => _i2.AdminTeamScreen());
    },
  );
}

/// generated route for
/// [_i3.AdsScreen]
class AdsRoute extends _i19.PageRouteInfo<void> {
  const AdsRoute({List<_i19.PageRouteInfo>? children})
    : super(AdsRoute.name, initialChildren: children);

  static const String name = 'AdsRoute';

  static _i19.PageInfo page = _i19.PageInfo(
    name,
    builder: (data) {
      return _i19.DeferredWidget(_i3.loadLibrary, () => _i3.AdsScreen());
    },
  );
}

/// generated route for
/// [_i4.AuthScreen]
class AuthRoute extends _i19.PageRouteInfo<void> {
  const AuthRoute({List<_i19.PageRouteInfo>? children})
    : super(AuthRoute.name, initialChildren: children);

  static const String name = 'AuthRoute';

  static _i19.PageInfo page = _i19.PageInfo(
    name,
    builder: (data) {
      return _i19.DeferredWidget(_i4.loadLibrary, () => _i4.AuthScreen());
    },
  );
}

/// generated route for
/// [_i5.ContentDetailScreen]
class ContentDetailRoute extends _i19.PageRouteInfo<ContentDetailRouteArgs> {
  ContentDetailRoute({
    required String contentId,
    _i20.Key? key,
    List<_i19.PageRouteInfo>? children,
  }) : super(
         ContentDetailRoute.name,
         args: ContentDetailRouteArgs(contentId: contentId, key: key),
         rawPathParams: {'contentId': contentId},
         initialChildren: children,
       );

  static const String name = 'ContentDetailRoute';

  static _i19.PageInfo page = _i19.PageInfo(
    name,
    builder: (data) {
      final pathParams = data.inheritedPathParams;
      final args = data.argsAs<ContentDetailRouteArgs>(
        orElse: () => ContentDetailRouteArgs(
          contentId: pathParams.getString('contentId'),
        ),
      );
      return _i19.DeferredWidget(
        _i5.loadLibrary,
        () => _i5.ContentDetailScreen(contentId: args.contentId, key: args.key),
      );
    },
  );
}

class ContentDetailRouteArgs {
  const ContentDetailRouteArgs({required this.contentId, this.key});

  final String contentId;

  final _i20.Key? key;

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
class ContentGenderRoute extends _i19.PageRouteInfo<void> {
  const ContentGenderRoute({List<_i19.PageRouteInfo>? children})
    : super(ContentGenderRoute.name, initialChildren: children);

  static const String name = 'ContentGenderRoute';

  static _i19.PageInfo page = _i19.PageInfo(
    name,
    builder: (data) {
      return _i19.DeferredWidget(
        _i6.loadLibrary,
        () => _i6.ContentGenderScreen(),
      );
    },
  );
}

/// generated route for
/// [_i7.ContentsScreen]
class ContentsRoute extends _i19.PageRouteInfo<void> {
  const ContentsRoute({List<_i19.PageRouteInfo>? children})
    : super(ContentsRoute.name, initialChildren: children);

  static const String name = 'ContentsRoute';

  static _i19.PageInfo page = _i19.PageInfo(
    name,
    builder: (data) {
      return _i19.DeferredWidget(_i7.loadLibrary, () => _i7.ContentsScreen());
    },
  );
}

/// generated route for
/// [_i8.ContentsShellScreen]
class ContentsShellRoute extends _i19.PageRouteInfo<void> {
  const ContentsShellRoute({List<_i19.PageRouteInfo>? children})
    : super(ContentsShellRoute.name, initialChildren: children);

  static const String name = 'ContentsShellRoute';

  static _i19.PageInfo page = _i19.PageInfo(
    name,
    builder: (data) {
      return _i19.DeferredWidget(
        _i8.loadLibrary,
        () => _i8.ContentsShellScreen(),
      );
    },
  );
}

/// generated route for
/// [_i9.CountryScreen]
class CountryRoute extends _i19.PageRouteInfo<void> {
  const CountryRoute({List<_i19.PageRouteInfo>? children})
    : super(CountryRoute.name, initialChildren: children);

  static const String name = 'CountryRoute';

  static _i19.PageInfo page = _i19.PageInfo(
    name,
    builder: (data) {
      return _i19.DeferredWidget(_i9.loadLibrary, () => _i9.CountryScreen());
    },
  );
}

/// generated route for
/// [_i10.DashboardScreen]
class DashboardRoute extends _i19.PageRouteInfo<void> {
  const DashboardRoute({List<_i19.PageRouteInfo>? children})
    : super(DashboardRoute.name, initialChildren: children);

  static const String name = 'DashboardRoute';

  static _i19.PageInfo page = _i19.PageInfo(
    name,
    builder: (data) {
      return _i19.DeferredWidget(
        _i10.loadLibrary,
        () => _i10.DashboardScreen(),
      );
    },
  );
}

/// generated route for
/// [_i11.DashboardShellScreen]
class DashboardShellRoute extends _i19.PageRouteInfo<void> {
  const DashboardShellRoute({List<_i19.PageRouteInfo>? children})
    : super(DashboardShellRoute.name, initialChildren: children);

  static const String name = 'DashboardShellRoute';

  static _i19.PageInfo page = _i19.PageInfo(
    name,
    builder: (data) {
      return _i19.DeferredWidget(
        _i11.loadLibrary,
        () => _i11.DashboardShellScreen(),
      );
    },
  );
}

/// generated route for
/// [_i12.EditContentScreen]
class EditContentRoute extends _i19.PageRouteInfo<EditContentRouteArgs> {
  EditContentRoute({
    required String contentId,
    _i20.Key? key,
    List<_i19.PageRouteInfo>? children,
  }) : super(
         EditContentRoute.name,
         args: EditContentRouteArgs(contentId: contentId, key: key),
         rawPathParams: {'contentId': contentId},
         initialChildren: children,
       );

  static const String name = 'EditContentRoute';

  static _i19.PageInfo page = _i19.PageInfo(
    name,
    builder: (data) {
      final pathParams = data.inheritedPathParams;
      final args = data.argsAs<EditContentRouteArgs>(
        orElse: () =>
            EditContentRouteArgs(contentId: pathParams.getString('contentId')),
      );
      return _i19.DeferredWidget(
        _i12.loadLibrary,
        () => _i12.EditContentScreen(contentId: args.contentId, key: args.key),
      );
    },
  );
}

class EditContentRouteArgs {
  const EditContentRouteArgs({required this.contentId, this.key});

  final String contentId;

  final _i20.Key? key;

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
class FeaturedRoute extends _i19.PageRouteInfo<void> {
  const FeaturedRoute({List<_i19.PageRouteInfo>? children})
    : super(FeaturedRoute.name, initialChildren: children);

  static const String name = 'FeaturedRoute';

  static _i19.PageInfo page = _i19.PageInfo(
    name,
    builder: (data) {
      return _i19.DeferredWidget(_i13.loadLibrary, () => _i13.FeaturedScreen());
    },
  );
}

/// generated route for
/// [_i14.PersonScreen]
class PersonRoute extends _i19.PageRouteInfo<void> {
  const PersonRoute({List<_i19.PageRouteInfo>? children})
    : super(PersonRoute.name, initialChildren: children);

  static const String name = 'PersonRoute';

  static _i19.PageInfo page = _i19.PageInfo(
    name,
    builder: (data) {
      return _i19.DeferredWidget(_i14.loadLibrary, () => _i14.PersonScreen());
    },
  );
}

/// generated route for
/// [_i15.ProducersScreen]
class ProducersRoute extends _i19.PageRouteInfo<void> {
  const ProducersRoute({List<_i19.PageRouteInfo>? children})
    : super(ProducersRoute.name, initialChildren: children);

  static const String name = 'ProducersRoute';

  static _i19.PageInfo page = _i19.PageInfo(
    name,
    builder: (data) {
      return _i19.DeferredWidget(
        _i15.loadLibrary,
        () => _i15.ProducersScreen(),
      );
    },
  );
}

/// generated route for
/// [_i16.RevenuesScreen]
class RevenuesRoute extends _i19.PageRouteInfo<void> {
  const RevenuesRoute({List<_i19.PageRouteInfo>? children})
    : super(RevenuesRoute.name, initialChildren: children);

  static const String name = 'RevenuesRoute';

  static _i19.PageInfo page = _i19.PageInfo(
    name,
    builder: (data) {
      return _i19.DeferredWidget(_i16.loadLibrary, () => _i16.RevenuesScreen());
    },
  );
}

/// generated route for
/// [_i17.UsersScreen]
class UsersRoute extends _i19.PageRouteInfo<void> {
  const UsersRoute({List<_i19.PageRouteInfo>? children})
    : super(UsersRoute.name, initialChildren: children);

  static const String name = 'UsersRoute';

  static _i19.PageInfo page = _i19.PageInfo(
    name,
    builder: (data) {
      return _i19.DeferredWidget(_i17.loadLibrary, () => _i17.UsersScreen());
    },
  );
}

/// generated route for
/// [_i18.VideoLibraryScreen]
class VideoLibraryRoute extends _i19.PageRouteInfo<void> {
  const VideoLibraryRoute({List<_i19.PageRouteInfo>? children})
    : super(VideoLibraryRoute.name, initialChildren: children);

  static const String name = 'VideoLibraryRoute';

  static _i19.PageInfo page = _i19.PageInfo(
    name,
    builder: (data) {
      return _i19.DeferredWidget(
        _i18.loadLibrary,
        () => _i18.VideoLibraryScreen(),
      );
    },
  );
}
