import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:wheretofind/data/models/log_entry.dart';
import 'package:wheretofind/data/models/vendor_view_stat.dart';
import 'package:wheretofind/data/repositories/log_repository.dart';
import 'package:wheretofind/features/reports/bloc/reports_state.dart';

class ReportsCubit extends Cubit<ReportsState> {
  final LogRepository repository;

  ReportsCubit({required this.repository}) : super(ReportsInitial());

  Future<void> loadReports({DateTimeRange? range}) async {
    emit(ReportsLoading());
    try {
      final now = DateTime.now();
      final dateRange =
          range ??
          DateTimeRange(
            start: now.subtract(const Duration(days: 30)),
            end: now,
          );

      // Fetch raw logs with vendor join
      final rawLogs = await repository.getLogsBetween(
        dateRange.start,
        dateRange.end,
      );

      final logs = rawLogs.map((e) => LogEntry.fromJson(e)).toList();

      // Total views
      final totalViews = logs.length;

      // Unique vendors
      final uniqueVendorIds = logs.map((l) => l.vendorId).toSet();
      final uniqueVendors = uniqueVendorIds.length;

      // Daily views map
      final dailyViews = <String, int>{};
      final dateFormat = DateFormat('yyyy-MM-dd');
      // Fill all days in range with 0
      for (
        var d = dateRange.start;
        !d.isAfter(dateRange.end);
        d = d.add(const Duration(days: 1))
      ) {
        dailyViews[dateFormat.format(d)] = 0;
      }
      for (final log in logs) {
        final key = dateFormat.format(log.createdAt);
        dailyViews[key] = (dailyViews[key] ?? 0) + 1;
      }

      // Top vendors by view count
      final vendorCounts = <int, _VendorInfo>{};
      for (final log in logs) {
        vendorCounts.putIfAbsent(
          log.vendorId,
          () => _VendorInfo(
            name: log.vendorName ?? 'Unknown',
            nameEn: log.vendorNameEn,
          ),
        );
        vendorCounts[log.vendorId]!.count++;
      }

      final topVendors = vendorCounts.entries.map((e) {
        return VendorViewStat(
          vendorId: e.key,
          vendorName: e.value.name,
          vendorNameEn: e.value.nameEn,
          viewCount: e.value.count,
        );
      }).toList()..sort((a, b) => b.viewCount.compareTo(a.viewCount));

      emit(
        ReportsLoaded(
          dateRange: dateRange,
          totalViews: totalViews,
          uniqueVendors: uniqueVendors,
          dailyViews: dailyViews,
          topVendors: topVendors.take(10).toList(),
        ),
      );
    } catch (e) {
      emit(ReportsError(e.toString()));
    }
  }
}

class _VendorInfo {
  final String name;
  final String? nameEn;
  int count = 0;

  _VendorInfo({required this.name, this.nameEn});
}
