import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import 'package:ivistream_dashboard_admin/l10n/app_localizations.dart';
import 'package:ivistream_dashboard_admin/src/app/theme/theme.dart';
import 'package:ivistream_dashboard_admin/src/features/producers/producers.dart';

import '../../helpers/fake_http.dart';

class _MockRepository extends Mock implements ProducersRepository {}

void main() {
  setUpAll(() => registerFallbackValue(ProducerMemberRole.viewer));

  test("lien renvoyé seulement si l'email n'est pas parti", () async {
    final http = FakeHttpAdapter();
    final repository = ProducersRepository(ProducersApi(fakeDio(http)));
    Future<String?> add(ProducerMemberRole role, String body) async {
      http.body = body;
      return (await repository.addMember(producerId: 'p', email: 'a@b.c', role: role)).getOrElse((f) => throw f);
    }

    const failed = '{"hasError":false,"item":{"email_sent":false,"invite_url":"https://api/i/t"}}';
    expect(await add(ProducerMemberRole.viewer, failed), 'https://api/i/t');
    expect(await add(ProducerMemberRole.owner, failed), 'https://api/i/t');
    expect(http.lastCall, 'POST /admin/producers/p/owner');
    expect(await add(ProducerMemberRole.viewer, '{"hasError":false,"item":{"email_sent":true}}'), isNull);
    // Compte déjà existant : pas d'item.
    expect(await add(ProducerMemberRole.viewer, '{"hasError":false}'), isNull);
  });

  group('AddMemberDialog', () {
    Future<void> submit(WidgetTester tester, String? url) async {
      final repository = _MockRepository();
      when(
        () => repository.addMember(
          producerId: any(named: 'producerId'),
          email: any(named: 'email'),
          role: any(named: 'role'),
          firstName: any(named: 'firstName'),
          lastName: any(named: 'lastName'),
        ),
      ).thenAnswer((_) async => Right(url));
      await tester.pumpWidget(
        ProviderScope(
          overrides: [producersRepositoryProvider.overrideWithValue(repository)],
          child: MaterialApp(
            theme: ThemeData(extensions: AppTheme.light.extensions.values),
            locale: const Locale('fr'),
            localizationsDelegates: const [AppLocalizations.delegate, ...GlobalMaterialLocalizations.delegates],
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(
              body: Builder(
                builder: (context) =>
                    TextButton(onPressed: () => AddMemberDialog.show(context, 'p'), child: const Text('ouvrir')),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('ouvrir'));
      await tester.pumpAndSettle();
      await tester.enterText(find.widgetWithText(TextFormField, 'Email *'), ' a@b.ci ');
      await tester.tap(find.text('Ajouter'));
      await tester.pumpAndSettle();
      expect(find.byType(AddMemberDialog), findsNothing);
    }

    testWidgets('email non parti : lien affiché et copiable', (tester) async {
      String? copied;
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
        if (call.method == 'Clipboard.setData') copied = (call.arguments as Map)['text'] as String;
        return null;
      });
      await submit(tester, 'https://api/i/t');
      expect(find.text('https://api/i/t'), findsOneWidget);
      expect(find.textContaining('a@b.ci'), findsOneWidget);
      await tester.tap(find.text('Copier le lien'));
      await tester.pumpAndSettle();
      expect(copied, 'https://api/i/t');
    });

    testWidgets('email parti : simple confirmation', (tester) async {
      await submit(tester, null);
      expect(find.byType(InviteLinkDialog), findsNothing);
      expect(find.text('Invitation envoyée'), findsOneWidget);
    });
  });
}
