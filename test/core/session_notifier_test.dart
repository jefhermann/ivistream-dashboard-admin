import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import 'package:ivistream_dashboard_admin/src/core/core.dart';

void main() {
  test('expire() ne fait rien hors session ouverte', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final notifier = container.read(sessionProvider.notifier)..expire();
    expect(container.read(sessionProvider), SessionStatus.unknown);

    notifier
      ..open()
      ..expire();
    expect(container.read(sessionProvider), SessionStatus.expired);
  });
}
