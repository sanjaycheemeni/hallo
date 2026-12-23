import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/app_info.dart';
import '../services/support_service.dart';
import 'auth_controller.dart';

final supportServiceProvider = Provider<SupportService>(
  (ref) => SupportService(),
);

final supportInfoProvider = FutureProvider<SupportInfo>(
  (ref) => ref.watch(supportServiceProvider).loadInfo(),
);

class SupportController {
  SupportController(this._ref);

  final Ref _ref;

  /// Each method returns an error message, or null when it worked.
  Future<String?> emailUs() async {
    final failure =
        'Couldn’t open your email app. Write to ${AppInfo.supportEmail}.';
    try {
      final info = await _ref.read(supportInfoProvider.future);
      final account = _ref.read(profileProvider).value?.email ?? '';
      final ok = await _ref
          .read(supportServiceProvider)
          .composeEmail(info: info, account: account);
      return ok ? null : failure;
    } catch (_) {
      return failure;
    }
  }

  Future<String?> openWhatsApp() async {
    final ok = await _ref.read(supportServiceProvider).openWhatsApp();
    return ok ? null : 'Couldn’t open WhatsApp.';
  }
}

final supportControllerProvider =
    Provider<SupportController>((ref) => SupportController(ref));