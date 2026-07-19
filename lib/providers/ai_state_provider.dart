import 'package:flutter_riverpod/flutter_riverpod.dart';

class AiStateNotifier extends Notifier<bool> {
  @override
  bool build() => false;

  void toggle() {
    state = !state;
  }
}

final aiStateProvider = NotifierProvider<AiStateNotifier, bool>(() {
  return AiStateNotifier();
});
