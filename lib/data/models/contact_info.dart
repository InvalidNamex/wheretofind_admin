import 'package:equatable/equatable.dart';

class ContactInfo extends Equatable {
  final int id;
  final String? phoneOne;
  final String? phoneTwo;
  final String? facebook;
  final String? instagram;
  final String? tiktok;
  final String? whatsapp;
  final String? telegram;
  final String? email;

  const ContactInfo({
    required this.id,
    this.phoneOne,
    this.phoneTwo,
    this.facebook,
    this.instagram,
    this.tiktok,
    this.whatsapp,
    this.telegram,
    this.email,
  });

  factory ContactInfo.fromJson(Map<String, dynamic> json) {
    return ContactInfo(
      id: json['id'] as int,
      phoneOne: json['phone_one'] as String?,
      phoneTwo: json['phone_two'] as String?,
      facebook: json['facebook'] as String?,
      instagram: json['instagram'] as String?,
      tiktok: json['tiktok'] as String?,
      whatsapp: json['whatsapp'] as String?,
      telegram: json['telegram'] as String?,
      email: json['email'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'phone_one': phoneOne,
      'phone_two': phoneTwo,
      'facebook': facebook,
      'instagram': instagram,
      'tiktok': tiktok,
      'whatsapp': whatsapp,
      'telegram': telegram,
      'email': email,
    };
  }

  ContactInfo copyWith({
    String? phoneOne,
    String? phoneTwo,
    String? facebook,
    String? instagram,
    String? tiktok,
    String? whatsapp,
    String? telegram,
    String? email,
  }) {
    return ContactInfo(
      id: id,
      phoneOne: phoneOne ?? this.phoneOne,
      phoneTwo: phoneTwo ?? this.phoneTwo,
      facebook: facebook ?? this.facebook,
      instagram: instagram ?? this.instagram,
      tiktok: tiktok ?? this.tiktok,
      whatsapp: whatsapp ?? this.whatsapp,
      telegram: telegram ?? this.telegram,
      email: email ?? this.email,
    );
  }

  @override
  List<Object?> get props => [
        id,
        phoneOne,
        phoneTwo,
        facebook,
        instagram,
        tiktok,
        whatsapp,
        telegram,
        email,
      ];
}
