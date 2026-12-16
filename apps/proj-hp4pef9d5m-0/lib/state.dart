import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'data.dart';
import 'models.dart';

/// Tiny in-memory preference store. CarSpot has no plugins or network, so the
/// chosen appearance is remembered for the lifetime of the app process and
/// reapplied instantly on every screen. The app opens in night mode, matching
/// its night-drive palette, and remembers any switch to light or system.
abstract final class ThemePreference {
  static ThemeMode _mode = ThemeMode.dark;

  static ThemeMode get mode => _mode;

  static void save(ThemeMode mode) {
    _mode = mode;
  }
}

class AppState extends ChangeNotifier {
  AppState() : _themeMode = ThemePreference.mode;

  ThemeMode _themeMode;
  bool _reduceMotion = false;
  bool _hapticsEnabled = true;
  final List<Booking> _bookings = <Booking>[];

  List<ParkingSpot> get spots => kSpots;
  List<Booking> get bookings => List.unmodifiable(_bookings);
  ThemeMode get themeMode => _themeMode;
  bool get reduceMotion => _reduceMotion;
  bool get hapticsEnabled => _hapticsEnabled;
  int get bookingCount => _bookings.length;

  Duration motion(Duration base) => _reduceMotion ? Duration.zero : base;

  void setThemeMode(ThemeMode mode) {
    if (_themeMode == mode) return;
    _themeMode = mode;
    ThemePreference.save(mode);
    notifyListeners();
  }

  void toggleDark(bool currentlyDark) {
    setThemeMode(currentlyDark ? ThemeMode.light : ThemeMode.dark);
  }

  void setReduceMotion(bool value) {
    if (_reduceMotion == value) return;
    _reduceMotion = value;
    notifyListeners();
  }

  void setHapticsEnabled(bool value) {
    if (_hapticsEnabled == value) return;
    _hapticsEnabled = value;
    notifyListeners();
  }

  /// Free spaces left after the bookings made in this session.
  int availableAt(ParkingSpot spot) {
    final reserved = _bookings.where((b) => b.spot.id == spot.id).length;
    final left = spot.free - reserved;
    return left < 0 ? 0 : left;
  }

  Booking reserve(ParkingSpot spot, int hours) {
    final now = DateTime.now();
    final booking = Booking(
      id: '${spot.id}-${now.microsecondsSinceEpoch}',
      spot: spot,
      createdAt: now,
      hours: hours,
    );
    _bookings.insert(0, booking);
    notifyListeners();
    return booking;
  }

  Booking? cancelBooking(String id) {
    final index = _bookings.indexWhere((b) => b.id == id);
    if (index == -1) return null;
    final removed = _bookings.removeAt(index);
    notifyListeners();
    return removed;
  }

  void restoreBooking(Booking booking) {
    if (_bookings.any((b) => b.id == booking.id)) return;
    _bookings.insert(0, booking);
    notifyListeners();
  }
}

/// Haptic feedback paired with primary gestures. Silent when the user turns
/// haptics off in Settings.
abstract final class Haptics {
  static void selection(AppState state) {
    if (!state.hapticsEnabled) return;
    HapticFeedback.selectionClick();
  }

  static void light(AppState state) {
    if (!state.hapticsEnabled) return;
    HapticFeedback.lightImpact();
  }

  static void medium(AppState state) {
    if (!state.hapticsEnabled) return;
    HapticFeedback.mediumImpact();
  }
}
