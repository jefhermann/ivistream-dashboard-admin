import 'package:hooks_riverpod/hooks_riverpod.dart';

import 'package:ivistream_dashboard_admin/src/core/core.dart';
import 'package:ivistream_dashboard_admin/src/features/dashboard/data/data.dart';

final dashboardApiProvider = Provider<DashboardApi>((ref) => DashboardApi(ref.watch(dioProvider)));

final dashboardRepositoryProvider = Provider<DashboardRepository>(
  (ref) => DashboardRepository(ref.watch(dashboardApiProvider)),
);

final FutureProvider<AdminStatsModel> adminStatsProvider = FutureProvider.autoDispose<AdminStatsModel>(
  (ref) async => (await ref.watch(dashboardRepositoryProvider).getStats()).getOrThrow(),
);

final FutureProvider<List<RecentUserModel>> recentUsersProvider = FutureProvider.autoDispose<List<RecentUserModel>>(
  (ref) async => (await ref.watch(dashboardRepositoryProvider).getRecentUsers()).getOrThrow(),
);

final FutureProvider<List<RecentContentModel>> recentContentsProvider =
    FutureProvider.autoDispose<List<RecentContentModel>>(
      (ref) async => (await ref.watch(dashboardRepositoryProvider).getRecentContents()).getOrThrow(),
    );
