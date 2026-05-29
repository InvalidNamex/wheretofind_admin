import 'dart:convert';
import 'dart:ui';

import 'package:equatable/equatable.dart';
import 'package:wheretofind/data/models/sub_category.dart';

class Vendor extends Equatable {
  final int id;
  final String businessName;
  final String? businessNameEn;
  final List<String> phoneNumbers;
  final String? url;
  final String? facebook;
  final String? instagram;
  final String? whatsapp;
  final String? address;
  final String? addressEn;
  final int? categoryId;
  final String? profilePhoto;
  final int? priceRange;
  final String? openHour;
  final String? notes;
  final String? closeHour;
  final int? districtId;
  final double? latitude;
  final double? longitude;
  final List<SubCategory> subCategories;
  final bool isActive;
  final bool isFeatured;
  final int? priority;
  final DateTime? featuredStartDate;
  final DateTime? featuredEndDate;

  const Vendor({
    required this.id,
    required this.businessName,
    this.businessNameEn,
    this.phoneNumbers = const [],
    this.url,
    this.facebook,
    this.instagram,
    this.whatsapp,
    this.address,
    this.addressEn,
    this.categoryId,
    this.profilePhoto,
    this.priceRange,
    this.openHour,
    this.notes,
    this.closeHour,
    this.districtId,
    this.latitude,
    this.longitude,
    this.subCategories = const [],
    required this.isActive,
    this.isFeatured = false,
    this.priority,
    this.featuredStartDate,
    this.featuredEndDate,
  });

  factory Vendor.fromJson(Map<String, dynamic> json) {
    return Vendor(
      id: json['id'] as int,
      businessName: json['business_name'] as String,
      businessNameEn: json['business_name_en'] as String?,
      phoneNumbers: _parsePhoneNumbers(json['phone_numbers']),
      facebook: json['facebook'] as String?,
      instagram: json['instagram'] as String?,
      whatsapp: json['whatsapp'] as String?,
      url:json['url'] as String?,
      address: json['address'] as String?,
      addressEn: json['address_en'] as String?,
      categoryId: json['category_id'] as int?,
      profilePhoto: json['profile_photo'] as String?,
      priceRange: json['price_range'] as int?,
      openHour: json['open_hour'] as String?,
      closeHour: json['close_hour'] as String?,
      notes: json['notes'] as String?,
      districtId: json['district'] as int?,
      latitude: (json['latitude'] as num?)?.toDouble(),
      longitude: (json['longitude'] as num?)?.toDouble(),
      subCategories:
          (json['vendor_sub_category'] as List?)
              ?.where((e) => e['sub_category'] != null)
              .map(
                (e) => SubCategory.fromJson(
                  e['sub_category'] as Map<String, dynamic>,
                ),
              )
              .toList() ??
          [],
      isActive: json['is_active'] as bool,
      isFeatured: json['is_featured'] as bool? ?? false,
      priority: json['priority'] as int?,
      featuredStartDate: json['start_date'] != null
          ? DateTime.parse(json['start_date'] as String)
          : null,
      featuredEndDate: json['end_date'] != null
          ? DateTime.parse(json['end_date'] as String)
          : null,
    );
  }

  Vendor copyWith({
    bool? isActive,
    List<String>? phoneNumbers,
    bool? isFeatured,
    int? priority,
    DateTime? featuredStartDate,
    DateTime? featuredEndDate,
  }) {
    return Vendor(
      id: id,
      businessName: businessName,
      businessNameEn: businessNameEn,
      phoneNumbers: phoneNumbers ?? this.phoneNumbers,
      url: url,
      facebook: facebook,
      instagram: instagram,
      whatsapp: whatsapp,
      address: address,
      addressEn: addressEn,
      categoryId: categoryId,
      profilePhoto: profilePhoto,
      priceRange: priceRange,
      openHour: openHour,
      notes: notes,
      closeHour: closeHour,
      districtId: districtId,
      latitude: latitude,
      longitude: longitude,
      subCategories: subCategories,
      isActive: isActive ?? this.isActive,
      isFeatured: isFeatured ?? this.isFeatured,
      priority: priority ?? this.priority,
      featuredStartDate: featuredStartDate ?? this.featuredStartDate,
      featuredEndDate: featuredEndDate ?? this.featuredEndDate,
    );
  }

  String localizedName(Locale locale) {
    if (locale.languageCode == 'en') {
      return businessNameEn ?? businessName;
    }
    return businessName;
  }

  String? localizedAddress(Locale locale) {
    if (locale.languageCode == 'en') {
      return addressEn ?? address;
    }
    return address;
  }

  @override
  List<Object?> get props => [
    id,
    businessName,
    businessNameEn,
    phoneNumbers,
    url,
    facebook,
    instagram,
    whatsapp,
    address,
    addressEn,
    categoryId,
    profilePhoto,
    priceRange,
    openHour,
    notes,
    closeHour,
    districtId,
    latitude,
    longitude,
    subCategories,
    isActive,
    isFeatured,
    priority,
    featuredStartDate,
    featuredEndDate,
  ];

  static List<String> _parsePhoneNumbers(dynamic value) {
    if (value == null) return [];
    if (value is List) return value.cast<String>();
    if (value is String && value.isNotEmpty) {
      try {
        final decoded = jsonDecode(value);
        if (decoded is List) return decoded.cast<String>();
      } catch (_) {
        // Stored as a plain string (legacy), treat as single number
        return [value];
      }
    }
    return [];
  }
}
