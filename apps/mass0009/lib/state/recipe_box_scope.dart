import 'package:flutter/widgets.dart';

import 'recipe_box.dart';

/// Exposes the app-wide [RecipeBox] to the widget tree and rebuilds
/// dependents whenever the box changes.
class RecipeBoxScope extends InheritedNotifier<RecipeBox> {
  const RecipeBoxScope({super.key, required RecipeBox box, required super.child})
      : super(notifier: box);

  static RecipeBox of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<RecipeBoxScope>();
    assert(scope != null, 'No RecipeBoxScope found in the widget tree');
    return scope!.notifier!;
  }
}
