import 'package:flutter/widgets.dart';

import 'audio_controller.dart';
import 'library_controller.dart';

class LibraryScope extends InheritedNotifier<LibraryController> {
  const LibraryScope({
    super.key,
    required LibraryController controller,
    required super.child,
  }) : super(notifier: controller);

  static LibraryController of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<LibraryScope>();
    assert(scope != null, 'LibraryScope is missing above this context');
    return scope!.notifier!;
  }

  static LibraryController read(BuildContext context) {
    final scope = context.getInheritedWidgetOfExactType<LibraryScope>();
    assert(scope != null, 'LibraryScope is missing above this context');
    return scope!.notifier!;
  }
}

class AudioScope extends InheritedNotifier<AudioController> {
  const AudioScope({
    super.key,
    required AudioController controller,
    required super.child,
  }) : super(notifier: controller);

  static AudioController of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AudioScope>();
    assert(scope != null, 'AudioScope is missing above this context');
    return scope!.notifier!;
  }

  static AudioController read(BuildContext context) {
    final scope = context.getInheritedWidgetOfExactType<AudioScope>();
    assert(scope != null, 'AudioScope is missing above this context');
    return scope!.notifier!;
  }
}
