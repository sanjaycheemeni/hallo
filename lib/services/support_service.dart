import 'package:device_info_plus/device_info_plus.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../core/app_info.dart';

class SupportInfo {
  const SupportInfo({
    required this.version,
    required this.build,
    required this.device,
  });

  final String version;
  final String build;
  final String device;

  String get versionLabel => 'Version $version ($build)';
}

class SupportService {
  Future<SupportInfo> loadInfo() async {
    final pkg = await PackageInfo.fromPlatform();
    var device = 'Android';
    try {
      final a = await DeviceInfoPlugin().androidInfo;
      device = '${a.manufacturer} ${a.model}, Android ${a.version.release}';
    } catch (_) {}
    return SupportInfo(
      version: pkg.version,
      build: pkg.buildNumber,
      device: device,
    );
  }

  Future<bool> composeEmail({
    required SupportInfo info,
    required String account,
  }) {
    final body = '\n\n---\n'
        'Hallo ${info.version} (${info.build})\n'
        'Phone: ${info.device}\n'
        'Account: $account';
    return _open(
      Uri.parse(
        'mailto:${AppInfo.supportEmail}'
        '?subject=${Uri.encodeComponent('Hallo support')}'
        '&body=${Uri.encodeComponent(body)}',
      ),
    );
  }

  Future<bool> openWhatsApp() => _open(
        Uri.parse(
          'https://wa.me/${AppInfo.supportWhatsApp}'
          '?text=${Uri.encodeComponent('Hi, I need help with Hallo')}',
        ),
      );

  Future<bool> _open(Uri uri) async {
    try {
      return await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      return false;
    }
  }
}