import 'package:flutter_riverpod/flutter_riverpod.dart';

class NavController extends Notifier<int> {
  @override
  int build() => 0;

  void select(int index) => state = index;
}

final navIndexProvider =
    NotifierProvider<NavController, int>(NavController.new);