import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../core/l10n/labels.dart';
import '../../core/theme/ds_colors.dart';
import '../../core/theme/tokens.dart';
import '../../data/ads/ads_platform.dart';
import '../../domain/remote_values.dart';

/// One banner in a list. It takes no room until an ad has arrived, so there
/// is never an empty box, and none at all with Pro, without consent or
/// without internet.
class AdBanner extends ConsumerStatefulWidget {
  const AdBanner({super.key, required this.place});

  final AdPlace place;

  @override
  ConsumerState<AdBanner> createState() => _AdBannerState();
}

class _AdBannerState extends ConsumerState<AdBanner>
    with AutomaticKeepAliveClientMixin {
  LoadedBanner? _banner;

  /// The width asked for. One ad is asked for once, not at every scroll.
  int? _asked;

  // An ad that scrolls away and back is the same ad.
  @override
  bool get wantKeepAlive => _asked != null;

  @override
  void dispose() {
    _banner?.dispose();
    super.dispose();
  }

  Future<void> _load(int width) async {
    _asked = width;
    updateKeepAlive();
    LoadedBanner? banner;
    try {
      banner = await ref.read(adsPlatformProvider).loadBanner(width: width);
    } on Object catch (error) {
      debugPrint('DriveSaathi banner: ${error.runtimeType}');
    }
    if (banner == null) return;
    // Meanwhile the driver left, turned the phone or bought Pro.
    if (!mounted ||
        _asked != width ||
        !ref.read(showsBannerProvider(widget.place))) {
      banner.dispose();
      return;
    }
    setState(() => _banner = banner);
  }

  void _drop() {
    _banner?.dispose();
    _banner = null;
    _asked = null;
    updateKeepAlive();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    ref.listen(showsBannerProvider(widget.place), (_, shows) {
      if (!shows) setState(_drop);
    });
    if (!ref.watch(showsBannerProvider(widget.place))) {
      return const SizedBox.shrink();
    }
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = (constraints.maxWidth - 2 * DsSpacing.page).floor();
        // After turning the phone the old ad may no longer fit.
        if (_asked != width && width > 0) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (!mounted || _asked == width) return;
            setState(_drop);
            _load(width);
          });
        }
        final banner = _banner;
        if (banner == null || banner.size.value.width > width) {
          return const SizedBox(width: double.infinity);
        }
        return Padding(
          padding: const EdgeInsets.fromLTRB(
            DsSpacing.page,
            DsSpacing.lg,
            DsSpacing.page,
            DsSpacing.md,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                context.l10n.adLabel,
                style: Theme.of(context).textTheme.labelSmall
                    ?.copyWith(color: context.ds.textSecondary),
              ),
              const SizedBox(height: DsSpacing.xxs),
              Center(
                child: ValueListenableBuilder<Size>(
                  valueListenable: banner.size,
                  builder: (context, size, view) =>
                      SizedBox.fromSize(size: size, child: view),
                  child: banner.view,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
