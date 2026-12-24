import 'package:drive_saathi/platform/device_channel.dart';

/// Remembers the links that would open in another app.
class FakeDevice extends DeviceChannel {
  FakeDevice({this.canOpen = true, this.maker});

  /// False on a phone without a browser or email app.
  final bool canOpen;
  final opened = <Uri>[];

  /// The phone's brand.
  final String? maker;
  int settingsOpened = 0;

  @override
  Future<void> openAppSettings() async {
    settingsOpened++;
  }

  @override
  Future<bool> openLink(Uri link) async {
    if (canOpen) opened.add(link);
    return canOpen;
  }
}
