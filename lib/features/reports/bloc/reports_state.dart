import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:wheretofind/data/models/vendor_view_stat.dart';

abstract class ReportsState extends Equatable {
  const ReportsState();

  @override
  List<Object?> get props => [];
}

class ReportsInitial extends ReportsState {}

class ReportsLoading extends ReportsState {}

class ReportsLoaded extends ReportsState {
  final DateTimeRange dateRange;
  final int totalViews;
  final int uniqueVendors;
  final Map<String, int> dailyViews; // 'yyyy-MM-dd' -> count
  final List<VendorViewStat> topVendors;

  const ReportsLoaded({
    required this.dateRange,
    required this.totalViews,
    required this.uniqueVendors,
    required this.dailyViews,
    required this.topVendors,
  });

  double get averageDailyViews {
    final days = dateRange.end.difference(dateRange.start).inDays + 1;
    return days > 0 ? totalViews / days : 0;
  }

  @override
  List<Object?> get props => [
    dateRange,
    totalViews,
    uniqueVendors,
    dailyViews,
    topVendors,
  ];
}

class ReportsError extends ReportsState {
  final String message;

  const ReportsError(this.message);

  @override
  List<Object?> get props => [message];
}
