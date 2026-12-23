import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hallo/controllers/call_controller.dart';
import 'package:hallo/controllers/presence_controller.dart';
import 'package:hallo/models/call_state.dart';

import '../../controllers/nav_controller.dart';
import '../profile/profile_tab.dart';
import 'app_bottom_nav.dart';
import 'calls_tab.dart';
import 'friends_tab.dart';
import 'keep_alive_page.dart';

class HomeShell extends ConsumerStatefulWidget {
  const HomeShell({super.key});

  @override
  ConsumerState<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends ConsumerState<HomeShell> {
  final _pages = PageController();

  @override
  void initState() {
    super.initState();
    // Always start on Home, even after logging out from another tab.
    Future.microtask(() => ref.read(navIndexProvider.notifier).select(0));
  }

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  void _goTo(int index) => _pages.animateToPage(
    index,
    duration: const Duration(milliseconds: 300),
    curve: Curves.easeOutCubic,
  );

  @override
  Widget build(BuildContext context) {
    ref.watch(presenceDriverProvider);
    final index = ref.watch(navIndexProvider);
    final inCall = ref.watch(
      callControllerProvider.select((s) => s.phase != CallPhase.idle),
    );

    return PopScope(
      canPop: index == 0 && !inCall,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop || inCall) return;
        _goTo(0);
      },
      child: Scaffold(
        body: SafeArea(
          bottom: false,
          child: PageView(
            controller: _pages,
            onPageChanged: ref.read(navIndexProvider.notifier).select,
            children: const [
              KeepAlivePage(child: FriendsTab()),
              KeepAlivePage(child: CallsTab()),
              KeepAlivePage(child: ProfileTab()),
            ],
          ),
        ),
        bottomNavigationBar: AppBottomNav(
          controller: _pages,
          onSelected: _goTo,
        ),
      ),
    );
  }
}
