import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/app_version.dart';
import '../../app/providers.dart';
import '../../core/l10n/labels.dart';
import '../../core/theme/ds_colors.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/pill_button.dart';
import '../../core/widgets/undo_snack_bar.dart';
import '../../data/db/tables.dart' show rowIdGenerator;
import '../../data/feedback/feedback_sender.dart';
import '../../domain/feedback.dart';
import '../../l10n/gen/app_localizations.dart';

extension FeedbackLabels on AppLocalizations {
  String feedbackType(FeedbackType type) => switch (type) {
    FeedbackType.idea => feedbackIdea,
    FeedbackType.problem => feedbackProblem,
    FeedbackType.partner => feedbackPartner,
  };
}

/// An idea, a problem or partner interest, sent only by pressing Send.
class FeedbackScreen extends ConsumerStatefulWidget {
  const FeedbackScreen({super.key});

  @override
  ConsumerState<FeedbackScreen> createState() => _FeedbackScreenState();
}

class _FeedbackScreenState extends ConsumerState<FeedbackScreen> {
  FeedbackType _type = FeedbackType.idea;
  final _message = TextEditingController();
  final _contact = TextEditingController();
  bool _showError = false;
  bool _sending = false;

  /// The last message that was tried, to send the same one again.
  FeedbackEntry? _tried;

  @override
  void initState() {
    super.initState();
    // Keeps the counter and the error line up to date.
    _message.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _message.dispose();
    _contact.dispose();
    super.dispose();
  }

  bool get _isEmpty => _message.text.trim().isEmpty;

  FeedbackEntry _entry() {
    final entry = FeedbackEntry(
      id: rowIdGenerator.v4(),
      type: _type,
      message: _message.text,
      contact: _contact.text,
      appVersion: appVersion,
      language: ref.read(effectiveLanguageProvider),
    );
    final tried = _tried;
    // Unchanged text keeps its number, so it cannot arrive twice.
    if (tried != null && tried.saysTheSameAs(entry)) return tried;
    return _tried = entry;
  }

  Future<void> _send() async {
    if (_sending) return;
    if (_isEmpty) {
      setState(() => _showError = true);
      return;
    }
    setState(() => _sending = true);
    final l = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    try {
      await ref.read(feedbackSenderProvider).send(_entry());
      showMessage(messenger, l.feedbackSent);
      if (mounted) context.pop();
    } on FeedbackNotSent catch (error) {
      showMessage(messenger, switch (error.why) {
        FeedbackFailure.noInternet => l.feedbackNoInternet,
        FeedbackFailure.tooSlow => l.feedbackTooSlow,
        FeedbackFailure.refused => l.feedbackFailed,
        FeedbackFailure.maybeSent => l.feedbackMaybeSent,
      });
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final f = ref.watch(formattersProvider);
    final colors = context.ds;
    final text = Theme.of(context).textTheme;
    final isTest = ref.watch(feedbackSenderProvider).isTest;

    return Scaffold(
      appBar: AppBar(title: Text(l.feedbackTitle)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          DsSpacing.page,
          DsSpacing.xs,
          DsSpacing.page,
          DsSpacing.xl,
        ),
        children: [
          Text(
            l.feedbackBody,
            style: text.bodyMedium?.copyWith(color: colors.textSecondary),
          ),
          const SizedBox(height: DsSpacing.md),
          Wrap(
            spacing: DsSpacing.xs,
            runSpacing: DsSpacing.xs,
            children: [
              for (final type in FeedbackType.values)
                ChoiceChip(
                  label: Text(l.feedbackType(type)),
                  selected: type == _type,
                  onSelected: (_) => setState(() => _type = type),
                ),
            ],
          ),
          const SizedBox(height: DsSpacing.md),
          TextField(
            controller: _message,
            maxLength: FeedbackEntry.maxMessage,
            minLines: 4,
            // Short enough to leave room to scroll above the keyboard.
            maxLines: 6,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(
              labelText: l.fieldFeedbackMessage,
              alignLabelWithHint: true,
              errorText: _showError && _isEmpty
                  ? l.feedbackMessageRequired
                  : null,
              counterText: f.digits(
                l.feedbackLength(
                  '${_message.text.characters.length}',
                  '${FeedbackEntry.maxMessage}',
                ),
              ),
            ),
          ),
          const SizedBox(height: DsSpacing.sm),
          TextField(
            controller: _contact,
            maxLength: FeedbackEntry.maxContact,
            keyboardType: TextInputType.emailAddress,
            autocorrect: false,
            // Phone numbers and addresses read left to right.
            textDirection: TextDirection.ltr,
            textAlign: f.isRtl ? TextAlign.end : TextAlign.start,
            decoration: InputDecoration(
              labelText: l.fieldFeedbackContact,
              counterText: '',
            ),
          ),
          const SizedBox(height: DsSpacing.md),
          Text(
            l.feedbackWhatIsSent,
            style: text.bodyMedium?.copyWith(color: colors.textSecondary),
          ),
          if (isTest) ...[
            const SizedBox(height: DsSpacing.xs),
            Text(l.feedbackTestNote, style: text.bodyMedium),
          ],
          const SizedBox(height: DsSpacing.lg),
          PillButton(
            label: l.actionSend,
            icon: Icons.send_rounded,
            onPressed: _sending ? null : _send,
            expand: true,
          ),
        ],
      ),
    );
  }
}
