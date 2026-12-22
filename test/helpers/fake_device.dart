import 'package:drive_saathi/platform/device_channel.dart';

/// Remembers the links that would open in another app.
class FakeDevice extends DeviceChannel {
  FakeDevice({this.canOpen = true});

  /// False on a phone without a browser or email app.
  final bool canOpen;
  final opened = <Uri>[];

  @override
  Future<bool> openLink(Uri link) async {
    if (canOpen) opened.add(link);
    return canOpen;
  }
}
