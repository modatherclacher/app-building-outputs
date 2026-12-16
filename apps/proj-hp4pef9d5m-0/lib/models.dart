import 'package:flutter/material.dart';

enum SpotFeature { covered, ev, security, disabled }

extension SpotFeatureX on SpotFeature {
  String get label => switch (this) {
        SpotFeature.covered => 'مظلة',
        SpotFeature.ev => 'شحن كهربائي',
        SpotFeature.security => 'أمن ومراقبة',
        SpotFeature.disabled => 'دخول مهيأ',
      };

  String get shortLabel => switch (this) {
        SpotFeature.covered => 'مغطى',
        SpotFeature.ev => 'شحن',
        SpotFeature.security => 'أمن',
        SpotFeature.disabled => 'وصول',
      };

  IconData get icon => switch (this) {
        SpotFeature.covered => Icons.roofing_rounded,
        SpotFeature.ev => Icons.ev_station_rounded,
        SpotFeature.security => Icons.shield_rounded,
        SpotFeature.disabled => Icons.accessible_rounded,
      };
}

enum SpotAvailability { open, busy, full }

extension SpotAvailabilityX on SpotAvailability {
  String get label => switch (this) {
        SpotAvailability.open => 'متاح',
        SpotAvailability.busy => 'أماكن قليلة',
        SpotAvailability.full => 'ممتلئ',
      };

  String get helper => switch (this) {
        SpotAvailability.open => 'افتح التفاصيل للحجز',
        SpotAvailability.busy => 'بادر بالحجز قبل نفادها',
        SpotAvailability.full => 'لا توجد أماكن الآن',
      };
}

@immutable
class ParkingSpot {
  const ParkingSpot({
    required this.id,
    required this.name,
    required this.area,
    required this.street,
    required this.emoji,
    required this.distanceKm,
    required this.pricePerHour,
    required this.free,
    required this.total,
    required this.rating,
    required this.features,
    this.open24 = false,
  });

  final String id;
  final String name;
  final String area;
  final String street;
  final String emoji;
  final double distanceKm;
  final double pricePerHour;
  final int free;
  final int total;
  final double rating;
  final List<SpotFeature> features;
  final bool open24;

  SpotAvailability availabilityFor(int available) {
    if (available <= 0) return SpotAvailability.full;
    if (total == 0) return SpotAvailability.full;
    return available / total >= 0.3
        ? SpotAvailability.open
        : SpotAvailability.busy;
  }
}

enum BookingStatus { upcoming, active, ended }

extension BookingStatusX on BookingStatus {
  String get label => switch (this) {
        BookingStatus.upcoming => 'قادم',
        BookingStatus.active => 'جارٍ الآن',
        BookingStatus.ended => 'منتهٍ',
      };

  IconData get icon => switch (this) {
        BookingStatus.upcoming => Icons.schedule_rounded,
        BookingStatus.active => Icons.local_parking_rounded,
        BookingStatus.ended => Icons.check_circle_outline_rounded,
      };
}

@immutable
class Booking {
  Booking({
    required this.id,
    required this.spot,
    required this.createdAt,
    required this.hours,
  }) : start = createdAt.add(const Duration(minutes: 20));

  final String id;
  final ParkingSpot spot;
  final DateTime createdAt;
  final int hours;
  final DateTime start;

  DateTime get end => start.add(Duration(hours: hours));

  double get total => spot.pricePerHour * hours;

  BookingStatus statusAt(DateTime now) {
    if (now.isBefore(start)) return BookingStatus.upcoming;
    if (now.isBefore(end)) return BookingStatus.active;
    return BookingStatus.ended;
  }
}
