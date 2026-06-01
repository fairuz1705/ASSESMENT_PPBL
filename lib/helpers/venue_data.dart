import 'package:flutter/material.dart';

class Venue {
  final String id;
  final String name;
  final List<String> sports;
  final String address;
  final double distance;
  final double rating;
  final int pricePerHour;
  final List<String> facilities;
  final List<Color> gradientColors;

  Venue({
    required this.id,
    required this.name,
    required this.sports,
    required this.address,
    required this.distance,
    required this.rating,
    required this.pricePerHour,
    required this.facilities,
    required this.gradientColors,
  });
}

class VenueData {
  static final List<Venue> venues = [
    Venue(
      id: 'v1',
      name: 'Epicentrum Padel Club',
      sports: ['Padel', 'Tennis'],
      address: 'Kawasan Rasuna Epicentrum, Kuningan, Jakarta Selatan',
      distance: 0.6,
      rating: 4.8,
      pricePerHour: 150000,
      facilities: ['Shower', 'Locker Room', 'Racket Rental', 'Cafe', 'WiFi'],
      gradientColors: [const Color(0xFF0F766E), const Color(0xFF111827)],
    ),
    Venue(
      id: 'v2',
      name: 'Cilandak Tennis Center',
      sports: ['Tennis'],
      address: 'Jl. Cilandak Raya No. 15, Cilandak, Jakarta Selatan',
      distance: 1.2,
      rating: 4.7,
      pricePerHour: 90000,
      facilities: ['Parking', 'Ball Boy', 'Locker Room', 'Floodlights'],
      gradientColors: [const Color(0xFF1E3A8A), const Color(0xFF111827)],
    ),
    Venue(
      id: 'v3',
      name: 'Pancoran Soccer Field',
      sports: ['Sepak Bola', 'Futsal'],
      address: 'Jl. Gatot Subroto No. 72, Pancoran, Jakarta Selatan',
      distance: 2.5,
      rating: 4.9,
      pricePerHour: 250000,
      facilities: ['FIFA Turf', 'Shower', 'Cafe', 'Parking Space', 'Locker'],
      gradientColors: [const Color(0xFFB91C1C), const Color(0xFF111827)],
    ),
    Venue(
      id: 'v4',
      name: 'Champion Futsal Arena',
      sports: ['Futsal'],
      address: 'Karet Pedurenan No. 45, Setiabudi, Jakarta Selatan',
      distance: 1.8,
      rating: 4.6,
      pricePerHour: 120000,
      facilities: ['Parking', 'Shower', 'Drinks Stand', 'Bibs Included'],
      gradientColors: [const Color(0xFF047857), const Color(0xFF111827)],
    ),
    Venue(
      id: 'v5',
      name: 'Sudirman Badminton Hall',
      sports: ['Badminton'],
      address: 'Kawasan SCBD, SCBD Sudirman, Jakarta Pusat',
      distance: 1.5,
      rating: 4.5,
      pricePerHour: 60000,
      facilities: ['Canteen', 'Racket Stringing', 'Parking', 'Locker'],
      gradientColors: [const Color(0xFF701A75), const Color(0xFF111827)],
    ),
    Venue(
      id: 'v6',
      name: 'Gelora Bung Karno Volleyball Court',
      sports: ['Volleyball', 'Basketball'],
      address: 'Kawasan Gelora Bung Karno, Senayan, Jakarta Pusat',
      distance: 3.2,
      rating: 4.8,
      pricePerHour: 100000,
      facilities: ['International Standard', 'Shower', 'Spectator Stand'],
      gradientColors: [const Color(0xFFC2410C), const Color(0xFF111827)],
    ),
  ];
}
