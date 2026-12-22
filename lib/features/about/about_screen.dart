import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/app_links.dart';
import '../../app/app_version.dart';
import '../../app/providers.dart';
import '../../core/l10n/labels.dart';
import '../../core/theme/ds_colors.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/brand_mark.dart';
import '../../core/widgets/ds_card.dart';
import '../../core/widgets/undo_snack_bar.dart';

/// Settings > About: version, privacy policy, support and licences.
class AboutScreen extends ConsumerWidget {
  const AboutScreen({super.key});

  /// Hands [link] to the browser or email app. Without one the address is
  /// copied, so the driver can still use it.
  Future<void> _open(BuildContext context, WidgetRef ref, Uri link) async {
    final messenger = ScaffoldMessenger.of(context);
    final copied = context.l10n.aboutLinkCopied;
    if (await ref.read(deviceChannelProvider).openLink(link)) return;
    await Clipboard.setData(
      ClipboardData(
        text: link.scheme == 'mailto' ? link.path : link.toString(),
      ),
    );
    showMessage(messenger, copied);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final f = ref.watch(formattersProvider);
    final language = ref.watch(effectiveLanguageProvider);
    final colors = context.ds;
    final text = Theme.of(context).textTheme;
    // Digits as in the store and in support emails, in every language.
    final version = l.aboutVersion(f.ltr(shownVersion));

    return Scaffold(
      appBar: AppBar(title: Text(l.aboutTitle)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          DsSpacing.page,
          DsSpacing.lg,
          DsSpacing.page,
          DsSpacing.xl,
        ),
        children: [
          const Center(child: BrandMark()),
          const SizedBox(height: DsSpacing.md),
          Text(
            l.appTitle,
            textAlign: TextAlign.center,
            style: text.headlineSmall,
          ),
          Text(
            version,
            textAlign: TextAlign.center,
            style: text.bodyMedium?.copyWith(color: colors.textSecondary),
          ),
          const SizedBox(height: DsSpacing.md),
          Text(
            l.aboutPrivacy,
            textAlign: TextAlign.center,
            style: text.bodyMedium?.copyWith(color: colors.textSecondary),
          ),
          const SizedBox(height: DsSpacing.lg),
          DsCard(
            padding: const EdgeInsets.symmetric(vertical: DsSpacing.xxs),
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.privacy_tip_rounded),
                  title: Text(l.aboutPolicy),
                  subtitle: Text(l.aboutPolicyBody),
                  trailing: const Icon(Icons.open_in_new_rounded),
                  onTap: () =>
                      _open(context, ref, AppLinks.privacyPolicyIn(language)),
                ),
                ListTile(
                  leading: const Icon(Icons.mail_rounded),
                  title: Text(l.aboutSupport),
                  subtitle: Text(f.ltr(AppLinks.supportEmail)),
                  trailing: const Icon(Icons.open_in_new_rounded),
                  onTap: () => _open(context, ref, AppLinks.support),
                ),
                ListTile(
                  leading: const Icon(Icons.description_rounded),
                  title: Text(l.aboutLicences),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => showLicensePage(
                    context: context,
                    applicationName: l.appTitle,
                    applicationVersion: version,
                    applicationIcon: const Padding(
                      padding: EdgeInsets.all(DsSpacing.xs),
                      child: BrandMark(size: 56),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
