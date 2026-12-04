import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart' show Color;

class Vehicle {
  final String model;
  final String vin;
  final int mileageKm;
  final String plate;
  final double fuelPercent;
  final DateTime nextServiceDate;
  final int nextServiceKm;
  final String modelAsset;
  final String paintMaterialName;
  final double latitude;
  final double longitude;
  final String address;

  const Vehicle({
    required this.model,
    required this.vin,
    required this.mileageKm,
    required this.plate,
    required this.fuelPercent,
    required this.nextServiceDate,
    required this.nextServiceKm,
    required this.modelAsset,
    required this.paintMaterialName,
    required this.latitude,
    required this.longitude,
    required this.address,
  });
}

/// A vehicle the customer has actually added themselves, shown on the
/// Profile > My Vehicles list. Deliberately just the two fields a real user
/// can type in — unlike [Vehicle], which carries demo-only data (a 3D model
/// asset, GPS coordinates, paint material) that only the seeded showcase
/// fleet has.
class UserVehicle {
  final String id;
  final String name;
  final String plate;

  /// JPEG bytes, base64-encoded — small enough (photo is downsized before
  /// encoding) to live directly on the Firestore document instead of
  /// needing a separate Storage bucket. Cross-device source of truth; kept
  /// even once [imageLocalPath] exists so the photo can be re-cached on a
  /// fresh install.
  final String? imageBase64;

  /// Path to this device's on-disk copy of the photo (see [PhotoCache]) —
  /// set once [AppState] has written or found the cached file. Preferred
  /// over [imageBase64] since it's already decoded bytes sitting on disk,
  /// not a string to decode on every read.
  final String? imageLocalPath;

  const UserVehicle({
    required this.id,
    required this.name,
    required this.plate,
    this.imageBase64,
    this.imageLocalPath,
  });

  UserVehicle copyWith({String? imageLocalPath}) => UserVehicle(
    id: id,
    name: name,
    plate: plate,
    imageBase64: imageBase64,
    imageLocalPath: imageLocalPath ?? this.imageLocalPath,
  );

  Uint8List? get imageBytes {
    final path = imageLocalPath;
    if (path != null) {
      final file = File(path);
      if (file.existsSync()) return file.readAsBytesSync();
    }
    return imageBase64 == null ? null : base64Decode(imageBase64!);
  }
}

/// The signed-in user's own editable profile — name, phone, and photo, set
/// from Profile > Edit Profile. Empty by default: there's no signup form
/// (auth is anonymous, see `main.dart`), so this is the only place any of
/// this data ever comes from.
class UserProfile {
  final String name;
  final String phone;

  /// Same storage split as [UserVehicle.imageBase64] /
  /// [UserVehicle.imageLocalPath]: base64 synced to Firestore, decoded once
  /// onto disk locally for fast, decode-free reads.
  final String? photoBase64;
  final String? photoLocalPath;

  const UserProfile({
    this.name = '',
    this.phone = '',
    this.photoBase64,
    this.photoLocalPath,
  });

  UserProfile copyWith({
    String? name,
    String? phone,
    String? photoBase64,
    String? photoLocalPath,
  }) => UserProfile(
    name: name ?? this.name,
    phone: phone ?? this.phone,
    photoBase64: photoBase64 ?? this.photoBase64,
    photoLocalPath: photoLocalPath ?? this.photoLocalPath,
  );

  Uint8List? get photoBytes {
    final path = photoLocalPath;
    if (path != null) {
      final file = File(path);
      if (file.existsSync()) return file.readAsBytesSync();
    }
    return photoBase64 == null ? null : base64Decode(photoBase64!);
  }
}

class Dealer {
  final String name;
  final String city;
  final String address;
  final String phone;
  final double distanceKm;
  final List<String> services; // showroom, service, parts

  const Dealer({
    required this.name,
    required this.city,
    required this.address,
    required this.phone,
    required this.distanceKm,
    required this.services,
  });
}

class HealthMetric {
  final String key; // localization key
  final List<List<dynamic>> icon;
  final int score; // 0-100

  const HealthMetric({
    required this.key,
    required this.icon,
    required this.score,
  });
}

class Product {
  final String nameTk;
  final String nameEn;
  final String nameRu;
  final String descriptionTk;
  final String descriptionEn;
  final String descriptionRu;
  final double price;
  final String imageAsset;
  final String oemCode;
  final int warrantyMonths;
  final int stockCount;

  const Product({
    required this.nameTk,
    required this.nameEn,
    required this.nameRu,
    required this.descriptionTk,
    required this.descriptionEn,
    required this.descriptionRu,
    required this.price,
    required this.imageAsset,
    required this.oemCode,
    required this.warrantyMonths,
    required this.stockCount,
  });
}

class Order {
  final String productNameTk;
  final String productNameEn;
  final String productNameRu;
  final DateTime date;
  final double price;
  final String statusTk;
  final String statusEn;
  final String statusRu;
  final String imageAsset;

  const Order({
    required this.productNameTk,
    required this.productNameEn,
    required this.productNameRu,
    required this.date,
    required this.price,
    required this.statusTk,
    required this.statusEn,
    required this.statusRu,
    required this.imageAsset,
  });
}

class ChatMessage {
  final String text;
  final bool isUser;
  final DateTime time;

  const ChatMessage({
    required this.text,
    required this.isUser,
    required this.time,
  });
}

class TrimLevel {
  final String nameTk;
  final String nameEn;
  final String nameRu;
  final double priceDelta;
  final List<String> featuresTk;
  final List<String> featuresEn;
  final List<String> featuresRu;

  const TrimLevel({
    required this.nameTk,
    required this.nameEn,
    required this.nameRu,
    required this.priceDelta,
    required this.featuresTk,
    required this.featuresEn,
    required this.featuresRu,
  });
}

class NewCarListing {
  final String id;
  final String nameTk;
  final String nameEn;
  final String nameRu;
  final double basePrice;
  final String modelAsset;
  final String paintMaterialName;
  final String engineTk;
  final String engineEn;
  final String engineRu;
  final double fuelConsumption; // l/100km
  final String bodyType; // sedan, suv, minivan
  final int trunkCapacityLiters;
  final List<TrimLevel> trims;

  const NewCarListing({
    required this.id,
    required this.nameTk,
    required this.nameEn,
    required this.nameRu,
    required this.basePrice,
    required this.modelAsset,
    required this.paintMaterialName,
    required this.engineTk,
    required this.engineEn,
    required this.engineRu,
    required this.fuelConsumption,
    required this.bodyType,
    required this.trunkCapacityLiters,
    required this.trims,
  });
}

class TestDriveBooking {
  final String carName;
  final Dealer dealer;
  final DateTime date;
  final String name;
  final String phone;

  const TestDriveBooking({
    required this.carName,
    required this.dealer,
    required this.date,
    required this.name,
    required this.phone,
  });
}

class ServiceTicket {
  final Vehicle vehicle;
  final int currentStep; // 0-4
  final DateTime startedAt;
  final DateTime estimatedReadyAt;

  const ServiceTicket({
    required this.vehicle,
    required this.currentStep,
    required this.startedAt,
    required this.estimatedReadyAt,
  });

  ServiceTicket copyWith({int? currentStep}) => ServiceTicket(
    vehicle: vehicle,
    currentStep: currentStep ?? this.currentStep,
    startedAt: startedAt,
    estimatedReadyAt: estimatedReadyAt,
  );
}

class LoyaltyTransaction {
  final String descriptionTk;
  final String descriptionEn;
  final String descriptionRu;
  final int points;
  final DateTime date;
  final List<List<dynamic>> icon;

  const LoyaltyTransaction({
    required this.descriptionTk,
    required this.descriptionEn,
    required this.descriptionRu,
    required this.points,
    required this.date,
    required this.icon,
  });
}

class ServiceHistoryRecord {
  final Vehicle vehicle;
  final DateTime date;
  final int mileageKm;
  final String descriptionTk;
  final String descriptionEn;
  final String descriptionRu;
  final double cost;
  final String dealerName;

  const ServiceHistoryRecord({
    required this.vehicle,
    required this.date,
    required this.mileageKm,
    required this.descriptionTk,
    required this.descriptionEn,
    required this.descriptionRu,
    required this.cost,
    required this.dealerName,
  });
}

class MonthlyExpense {
  final DateTime month;
  final double fuelCost;
  final double serviceCost;
  final double partsCost;

  const MonthlyExpense({
    required this.month,
    required this.fuelCost,
    required this.serviceCost,
    required this.partsCost,
  });

  double get total => fuelCost + serviceCost + partsCost;
}

class SharedKey {
  final String id;
  final String holderName;
  final DateTime grantedAt;
  final DateTime expiresAt;

  const SharedKey({
    required this.id,
    required this.holderName,
    required this.grantedAt,
    required this.expiresAt,
  });
}

class Campaign {
  final String titleTk;
  final String titleEn;
  final String titleRu;
  final String bodyTk;
  final String bodyEn;
  final String bodyRu;
  final List<List<dynamic>> icon;
  final List<Color> gradient;
  final String? linkedProductOemCode;

  const Campaign({
    required this.titleTk,
    required this.titleEn,
    required this.titleRu,
    required this.bodyTk,
    required this.bodyEn,
    required this.bodyRu,
    required this.icon,
    required this.gradient,
    this.linkedProductOemCode,
  });
}

class AppNotification {
  final String titleTk;
  final String titleEn;
  final String titleRu;
  final String bodyTk;
  final String bodyEn;
  final String bodyRu;
  final List<List<dynamic>> icon;
  final DateTime time;
  final bool read;

  const AppNotification({
    required this.titleTk,
    required this.titleEn,
    required this.titleRu,
    required this.bodyTk,
    required this.bodyEn,
    required this.bodyRu,
    required this.icon,
    required this.time,
    this.read = false,
  });
}
