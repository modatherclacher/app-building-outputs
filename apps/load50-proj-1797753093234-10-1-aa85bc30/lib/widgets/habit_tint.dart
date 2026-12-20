import 'package:flutter/material.dart';

Color habitTint(ColorScheme scheme, int index) {
  switch (index % 3) {
    case 1:
      return scheme.tertiaryContainer;
    case 2:
      return scheme.secondaryContainer;
    default:
      return scheme.primaryContainer;
  }
}
