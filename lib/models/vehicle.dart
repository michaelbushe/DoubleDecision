import 'package:flutter/material.dart';

/// The silhouette of a vehicle shown as the central target.
///
/// In the original Double Decision task the central decision is between two
/// vehicles (classically a car and a truck). As difficulty rises the two
/// candidate vehicles become more *similar*, so we model a small family of
/// silhouettes ordered roughly by how car-like they are. Choosing two
/// silhouettes that are close together in this list produces a hard trial;
/// choosing two that are far apart produces an easy one.
enum VehicleShape {
  sportsCar,
  sedan,
  suv,
  van,
  pickup,
  truck;

  String get label {
    switch (this) {
      case VehicleShape.sportsCar:
        return 'Sports car';
      case VehicleShape.sedan:
        return 'Sedan';
      case VehicleShape.suv:
        return 'SUV';
      case VehicleShape.van:
        return 'Van';
      case VehicleShape.pickup:
        return 'Pickup';
      case VehicleShape.truck:
        return 'Truck';
    }
  }
}

/// A concrete vehicle: a silhouette plus a body colour. The central target and
/// its foil are both [Vehicle]s; the player must report which one was flashed.
@immutable
class Vehicle {
  const Vehicle({required this.shape, required this.color});

  final VehicleShape shape;
  final Color color;

  @override
  bool operator ==(Object other) =>
      other is Vehicle && other.shape == shape && other.color == color;

  @override
  int get hashCode => Object.hash(shape, color);
}
