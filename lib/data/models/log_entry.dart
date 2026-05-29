import 'package:equatable/equatable.dart';

class LogEntry extends Equatable {
  final int id;
  final DateTime createdAt;
  final int vendorId;
  final String? vendorName;
  final String? vendorNameEn;

  const LogEntry({
    required this.id,
    required this.createdAt,
    required this.vendorId,
    this.vendorName,
    this.vendorNameEn,
  });

  factory LogEntry.fromJson(Map<String, dynamic> json) {
    final vendor = json['vendors'] as Map<String, dynamic>?;
    return LogEntry(
      id: json['id'] as int,
      createdAt: DateTime.parse(json['created_at'] as String),
      vendorId: json['vendor'] as int,
      vendorName: vendor?['business_name'] as String?,
      vendorNameEn: vendor?['business_name_en'] as String?,
    );
  }

  @override
  List<Object?> get props =>
      [id, createdAt, vendorId, vendorName, vendorNameEn];
}
