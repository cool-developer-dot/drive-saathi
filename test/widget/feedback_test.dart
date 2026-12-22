import 'package:drive_saathi/app/app_version.dart';
import 'package:drive_saathi/app/flavor.dart';
import 'package:drive_saathi/app/providers.dart';
import 'package:drive_saathi/app/routes.dart';
import 'package:drive_saathi/data/feedback/feedback_sender.dart';
import 'package:drive_saathi/domain/feedback.dart';
import 'package:drive_saathi/features/feedback/feedback_screen.dart';
import 'package:drive_saathi/l10n/gen/app_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/app_pump.dart';

void main() {
  late TestFeedbackSender sender;
  setUp(() => sender = TestFeedbackSender());

  Future<void> pump(
    WidgetTester tester,
    Variant v, {
    AppFlavor flavor = AppFlavor.dev,
  }) => pumpAppWithData(
    tester,
    v.preferences,
    size: const Size(360, 1100),
    extra: [
      appFlavorProvider.overrideWithValue(flavor),
      feedbackSenderProvider.overrideWithValue(sender),
    ],
  );

  for (final v in [goldenVariants[0], goldenVariants[2], goldenVariants[3]]) {
    final l = lookupAppLocalizations(Locale(v.language));

    group(v.language, () {
      testWidgets('sends the type, message, contact, version and language', (
        tester,
      ) async {
        await pump(tester, v);
        await pushRoute(tester, AppRoutes.settings);
        await tester.scrollUntilVisible(find.text(l.feedbackTitle), 200);
        await tester.ensureVisible(find.text(l.feedbackTitle));
        await tester.pumpAndSettle();
        await tester.tap(find.text(l.feedbackTitle));
        await tester.pumpAndSettle();
        expect(find.byType(FeedbackScreen), findsOneWidget);
        expect(find.text(l.feedbackWhatIsSent), findsOneWidget);
        expect(find.text(l.feedbackTestNote), findsOneWidget);

        await tester.tap(find.text(l.feedbackPartner));
        await tester.enterText(find.byType(TextField).first, '  Hello  ');
        await tester.enterText(find.byType(TextField).last, 'a@example.com');
        await tester.tap(find.text(l.actionSend));
        await tester.pumpAndSettle();

        final entry = sender.sent.single;
        expect(entry.type, FeedbackType.partner);
        expect(entry.message, 'Hello');
        expect(entry.contact, 'a@example.com');
        expect(entry.appVersion, appVersion);
        expect(entry.language, v.language);
        expect(find.text(l.feedbackSent), findsOneWidget);
        expect(find.byType(FeedbackScreen), findsNothing);
      });

      testWidgets('needs a message; the contact may be left out', (
        tester,
      ) async {
        await pump(tester, v);
        await pushRoute(tester, AppRoutes.feedback);
        await tester.enterText(find.byType(TextField).first, '   ');
        await tester.tap(find.text(l.actionSend));
        await tester.pumpAndSettle();
        expect(find.text(l.feedbackMessageRequired), findsOneWidget);
        expect(sender.sent, isEmpty);

        await tester.enterText(find.byType(TextField).first, 'x');
        await tester.pumpAndSettle();
        expect(find.text(l.feedbackMessageRequired), findsNothing);
        await tester.tap(find.text(l.actionSend));
        await tester.pumpAndSettle();
        expect(sender.sent.single.contact, isNull);
        expect(sender.sent.single.type, FeedbackType.idea);
      });

      testWidgets('long text stops at the limit', (tester) async {
        await pump(tester, v);
        await pushRoute(tester, AppRoutes.feedback);
        await tester.enterText(find.byType(TextField).first, 'م' * 1500);
        await tester.enterText(find.byType(TextField).last, '1' * 150);
        await tester.pumpAndSettle();
        await tester.ensureVisible(find.text(l.actionSend));
        await tester.tap(find.text(l.actionSend));
        await tester.pumpAndSettle();
        expect(sender.sent.single.message, hasLength(1000));
        expect(sender.sent.single.contact, hasLength(100));
      });

      for (final (why, message) in [
        (FeedbackFailure.refused, l.feedbackFailed),
        (FeedbackFailure.noInternet, l.feedbackNoInternet),
        (FeedbackFailure.tooSlow, l.feedbackTooSlow),
        (FeedbackFailure.maybeSent, l.feedbackMaybeSent),
      ]) {
        testWidgets('not sent (${why.name}): says so and keeps the text', (
          tester,
        ) async {
          await pump(tester, v);
          await pushRoute(tester, AppRoutes.feedback);
          await tester.enterText(find.byType(TextField).first, 'Keep me');
          await tester.enterText(find.byType(TextField).last, '0300');
          sender.failNext = why;
          await tester.tap(find.text(l.actionSend));
          await tester.pumpAndSettle();
          expect(find.text(message), findsOneWidget);
          expect(find.text(l.feedbackSent), findsNothing);
          expect(find.byType(FeedbackScreen), findsOneWidget);
          expect(find.text('Keep me'), findsOneWidget);
          expect(find.text('0300'), findsOneWidget);
          // It waits for the driver: nothing is sent later by itself.
          await tester.pump(const Duration(minutes: 5));
          expect(sender.sent, isEmpty);
          await tester.tap(find.text(l.actionSend));
          await tester.pumpAndSettle();
          expect(sender.sent.single.message, 'Keep me');
        });
      }
    });
  }

  testWidgets('in the store app nothing calls the form a test', (tester) async {
    sender = TestFeedbackSender(isTest: false);
    await pump(tester, goldenVariants[0], flavor: AppFlavor.prod);
    final l = lookupAppLocalizations(const Locale('en'));
    await pushRoute(tester, AppRoutes.settings);
    await tester.scrollUntilVisible(find.text(l.feedbackTitle), 200);
    await tester.ensureVisible(find.text(l.feedbackTitle));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l.feedbackTitle));
    await tester.pumpAndSettle();
    expect(find.byType(FeedbackScreen), findsOneWidget);
    expect(find.text(l.feedbackTestNote), findsNothing);
  });

  testWidgets('the same text keeps its number, a changed one gets a new one', (
    tester,
  ) async {
    final tried = <FeedbackEntry>[];
    await pumpAppWithData(
      tester,
      goldenVariants[0].preferences,
      size: const Size(360, 1100),
      extra: [feedbackSenderProvider.overrideWithValue(_NeverSends(tried))],
    );
    final l = lookupAppLocalizations(const Locale('en'));
    await pushRoute(tester, AppRoutes.feedback);
    for (final text in ['Hello', 'Hello', 'Hello!']) {
      await tester.enterText(find.byType(TextField).first, text);
      await tester.tap(find.text(l.actionSend));
      await tester.pumpAndSettle();
    }
    expect(tried[0].id, matches(RegExp(r'^[0-9a-f-]{36}$')));
    expect(tried[1].id, tried[0].id);
    expect(tried[2].id, isNot(tried[0].id));
  });
}

class _NeverSends implements FeedbackSender {
  _NeverSends(this.tried);

  final List<FeedbackEntry> tried;

  @override
  bool get isTest => false;

  @override
  Future<void> send(FeedbackEntry entry) async {
    tried.add(entry);
    throw const FeedbackNotSent(FeedbackFailure.tooSlow);
  }
}
