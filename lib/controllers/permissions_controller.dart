import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:permission_handler/permission_handler.dart';

class PermissionsState {
  const PermissionsState({
    this.camera = PermissionStatus.denied,
    this.microphone = PermissionStatus.denied,
    this.loaded = false,
  });

  final PermissionStatus camera;
  final PermissionStatus microphone;
  final bool loaded;
}

class PermissionsController extends Notifier<PermissionsState> {
  @override
  PermissionsState build() {
    Future.microtask(refresh);
    return const PermissionsState();
  }

  Future<void> refresh() async {
    final camera = await Permission.camera.status;
    final microphone = await Permission.microphone.status;
    state = PermissionsState(
      camera: camera,
      microphone: microphone,
      loaded: true,
    );
  }

  Future<void> request(Permission permission) async {
    await permission.request();
    await refresh();
  }

  Future<void> openSettings() => openAppSettings();
}

final permissionsControllerProvider = NotifierProvider.autoDispose<
    PermissionsController, PermissionsState>(PermissionsController.new);