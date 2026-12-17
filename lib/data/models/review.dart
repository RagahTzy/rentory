// lib/data/models/review.dart
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:hive_flutter/hive_flutter.dart';

part 'review.freezed.dart';
part 'review.g.dart';

@freezed
abstract class Review with _$Review {
  @HiveType(typeId: 5, adapterName: 'ReviewAdapter')
  const factory Review({
    @HiveField(0) required String id,
    @HiveField(1) required String rentalId,
    @HiveField(2) required String bookingId,
    @HiveField(3) required String userId,
    @HiveField(4) required String vendorId,
    @HiveField(5) required String productId,
    @HiveField(6) required int rating, // 1-5
    @HiveField(7) String? comment,
    @HiveField(8) required String createdAt,
  }) = _Review;

  factory Review.fromJson(Map<String, dynamic> json) => _$ReviewFromJson(json);
}

extension ReviewExtension on Review {
  bool get hasComment => comment != null && comment!.isNotEmpty;
}