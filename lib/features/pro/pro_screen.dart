import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../core/l10n/labels.dart';
import '../../core/theme/ds_colors.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/brand_mark.dart';
import '../../core/widgets/ds_card.dart';
import '../../core/widgets/pill_button.dart';
import '../../core/widgets/undo_snack_bar.dart';
import '../../data/pro/pro_service.dart';

/// Asked each time the page opens: prices change, and so does the internet.
final proPriceProvider = FutureProvider.autoDispose<String?>(
  (ref) => ref.watch(proStoreProvider).price(),
  retry: (_, _) => null,
);

/// What Pro gives, what it costs and the way to buy it. The payment itself
/// is Google Play's own screen.
class ProScreen extends ConsumerStatefulWidget {
  const ProScreen({super.key});

  @override
  ConsumerState<ProScreen> createState() => _ProScreenState();
}

class _ProScreenState extends ConsumerState<ProScreen> {
  late final StreamSubscription<ProEvent> _events;
  bool _busy = false;
  bool _pending = false;

  @override
  void initState() {
    super.initState();
    // Listens for purchases app-wide too, if start-up has not done so yet.
    ref.read(hasProProvider.notifier).listen();
    _events = ref.read(proStoreProvider).events.listen(_onEvent);
  }

  @override
  void dispose() {
    _events.cancel();
    super.dispose();
  }

  void _onEvent(ProEvent event) {
    if (!mounted) return;
    setState(() {
      _busy = false;
      _pending = event == ProEvent.pending;
    });
    if (event == ProEvent.failed) _say(context.l10n.proFailed);
  }

  void _say(String message) =>
      showMessage(ScaffoldMessenger.of(context), message);

  Future<void> _buy() async {
    setState(() => _busy = true);
    final opened = await ref.read(proStoreProvider).buy();
    if (!mounted) return;
    // From here Google Play's screen is in front; its answer is an event.
    setState(() => _busy = false);
    if (!opened) _say(context.l10n.proFailed);
  }

  Future<void> _restore() async {
    setState(() => _busy = true);
    final owned = await ref.read(hasProProvider.notifier).check();
    if (!mounted) return;
    setState(() => _busy = false);
    final l = context.l10n;
    if (owned == null) _say(l.proCheckFailed);
    if (owned == false) _say(l.proNotFound);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final f = ref.watch(formattersProvider);
    final colors = context.ds;
    final text = Theme.of(context).textTheme;
    final owned = ref.watch(hasProProvider).value ?? false;
    final price = ref.watch(proPriceProvider);
    const gap = SizedBox(height: DsSpacing.md);
    final quiet = text.bodyMedium?.copyWith(color: colors.textSecondary);

    return Scaffold(
      appBar: AppBar(title: Text(l.proTitle)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          DsSpacing.page,
          DsSpacing.lg,
          DsSpacing.page,
          DsSpacing.xl,
        ),
        children: [
          const Center(child: BrandMark()),
          gap,
          Text(
            owned ? l.proOwnedTitle : l.proTagline,
            textAlign: TextAlign.center,
            style: text.headlineSmall,
          ),
          if (owned) ...[
            const SizedBox(height: DsSpacing.xs),
            Text(l.proOwnedBody, textAlign: TextAlign.center, style: quiet),
          ],
          const SizedBox(height: DsSpacing.lg),
          DsCard(
            child: Column(
              children: [
                for (final (i, (icon, benefit)) in [
                  (Icons.block_rounded, l.proNoAds),
                  (Icons.garage_rounded, l.proVehicles),
                  (Icons.favorite_rounded, l.proSupport),
                ].indexed) ...[
                  if (i > 0) gap,
                  Row(
                    children: [
                      Icon(icon, color: colors.brand),
                      const SizedBox(width: DsSpacing.md),
                      Expanded(child: Text(benefit, style: text.bodyLarge)),
                    ],
                  ),
                ],
              ],
            ),
          ),
          gap,
          Text(l.proStaysFree, textAlign: TextAlign.center, style: quiet),
          if (!owned) ...[
            const SizedBox(height: DsSpacing.lg),
            if (_pending)
              DsCard(
                child: Row(
                  children: [
                    Icon(Icons.hourglass_top_rounded, color: colors.dueSoon),
                    const SizedBox(width: DsSpacing.md),
                    Expanded(child: Text(l.proPending)),
                  ],
                ),
              )
            else
              switch (price) {
                AsyncData(value: final value?) => PillButton(
                  label: l.actionBuyPro(f.ltr(value)),
                  icon: Icons.workspace_premium_rounded,
                  onPressed: _busy ? null : _buy,
                  expand: true,
                ),
                AsyncLoading() => PillButton(
                  label: l.actionGetPro,
                  icon: Icons.workspace_premium_rounded,
                  onPressed: null,
                  expand: true,
                ),
                _ => Column(
                  children: [
                    Text(
                      l.proUnavailable,
                      textAlign: TextAlign.center,
                      style: text.bodyMedium,
                    ),
                    const SizedBox(height: DsSpacing.sm),
                    PillButton(
                      label: l.actionTryAgain,
                      icon: Icons.refresh_rounded,
                      variant: PillButtonVariant.tonal,
                      onPressed: () => ref.invalidate(proPriceProvider),
                      expand: true,
                    ),
                  ],
                ),
              },
            TextButton(
              onPressed: _busy ? null : _restore,
              child: Text(l.actionRestorePurchase),
            ),
            Text(
              ref.read(proStoreProvider).isTest ? l.proTestNote : l.proPayment,
              textAlign: TextAlign.center,
              style: text.bodySmall?.copyWith(color: colors.textSecondary),
            ),
          ],
        ],
      ),
    );
  }
}
