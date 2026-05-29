import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:wheretofind/core/localization/app_locale.dart';
import 'package:wheretofind/features/reports/bloc/reports_cubit.dart';
import 'package:wheretofind/features/reports/bloc/reports_state.dart';

class ReportsTab extends StatelessWidget {
  const ReportsTab({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ReportsCubit, ReportsState>(
      builder: (context, state) {
        if (state is ReportsLoading) {
          return const Center(child: CircularProgressIndicator());
        }
        if (state is ReportsError) {
          final locale = Localizations.localeOf(context);
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(state.message),
                const SizedBox(height: 8),
                ElevatedButton(
                  onPressed: () => context.read<ReportsCubit>().loadReports(),
                  child: Text(AppLocale.tr('retry', locale)),
                ),
              ],
            ),
          );
        }
        if (state is ReportsLoaded) {
          return _ReportsContent(state: state);
        }
        return const SizedBox.shrink();
      },
    );
  }
}

class _ReportsContent extends StatelessWidget {
  final ReportsLoaded state;

  const _ReportsContent({required this.state});

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context);
    final dateFormat = DateFormat('yyyy/MM/dd');

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // --- Date Range Picker ---
        Card(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    icon: const Icon(Icons.calendar_today, size: 18),
                    label: Text(
                      '${dateFormat.format(state.dateRange.start)} — ${dateFormat.format(state.dateRange.end)}',
                      style: const TextStyle(fontSize: 13),
                    ),
                    onPressed: () => _pickDateRange(context),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),

        // --- Summary Cards ---
        Row(
          children: [
            _SummaryCard(
              title: AppLocale.tr('total_views', locale),
              value: state.totalViews.toString(),
              icon: Icons.visibility,
              color: Colors.blue,
            ),
            _SummaryCard(
              title: AppLocale.tr('average_daily', locale),
              value: state.averageDailyViews.toStringAsFixed(1),
              icon: Icons.trending_up,
              color: Colors.green,
            ),
            _SummaryCard(
              title: AppLocale.tr('unique_vendors', locale),
              value: state.uniqueVendors.toString(),
              icon: Icons.store,
              color: Colors.orange,
            ),
          ],
        ),
        const SizedBox(height: 20),

        // --- Daily Views Line Chart ---
        Text(
          AppLocale.tr('daily_views', locale),
          style: Theme.of(
            context,
          ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: 220,
          child: state.dailyViews.isEmpty
              ? Center(child: Text(AppLocale.tr('no_data', locale)))
              : _DailyViewsChart(dailyViews: state.dailyViews),
        ),
        const SizedBox(height: 24),

        // --- Top Vendors Bar Chart ---
        Text(
          AppLocale.tr('top_vendors', locale),
          style: Theme.of(
            context,
          ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        if (state.topVendors.isEmpty)
          Padding(
            padding: const EdgeInsets.all(16),
            child: Center(child: Text(AppLocale.tr('no_data', locale))),
          )
        else
          SizedBox(
            height: (state.topVendors.length * 48).toDouble().clamp(100, 500),
            child: _TopVendorsChart(
              topVendors: state.topVendors,
              locale: locale,
            ),
          ),
        const SizedBox(height: 16),

        // --- Top Vendors List ---
        ...state.topVendors.asMap().entries.map((entry) {
          final index = entry.key;
          final stat = entry.value;
          final name = locale.languageCode == 'en'
              ? (stat.vendorNameEn ?? stat.vendorName)
              : stat.vendorName;
          return Card(
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: Theme.of(context).colorScheme.primaryContainer,
                child: Text('${index + 1}'),
              ),
              title: Text(name),
              trailing: Text(
                '${stat.viewCount} ${AppLocale.tr('views', locale)}',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              onTap: () => context.push('/vendor/${stat.vendorId}'),
            ),
          );
        }),
      ],
    );
  }

  Future<void> _pickDateRange(BuildContext context) async {
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      initialDateRange: state.dateRange,
    );
    if (picked != null && context.mounted) {
      context.read<ReportsCubit>().loadReports(range: picked);
    }
  }
}

// --- Summary Card Widget ---
class _SummaryCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const _SummaryCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
          child: Column(
            children: [
              Icon(icon, color: color, size: 28),
              const SizedBox(height: 8),
              Text(
                value,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                title,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// --- Daily Views Line Chart ---
class _DailyViewsChart extends StatelessWidget {
  final Map<String, int> dailyViews;

  const _DailyViewsChart({required this.dailyViews});

  @override
  Widget build(BuildContext context) {
    final entries = dailyViews.entries.toList();
    final maxY = entries
        .fold<int>(0, (m, e) => e.value > m ? e.value : m)
        .toDouble();

    return LineChart(
      LineChartData(
        minY: 0,
        maxY: maxY > 0 ? maxY * 1.2 : 5,
        gridData: const FlGridData(show: true, drawVerticalLine: false),
        titlesData: FlTitlesData(
          topTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          rightTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 30,
              interval: (entries.length / 5).ceilToDouble().clamp(1, 100),
              getTitlesWidget: (value, meta) {
                final idx = value.toInt();
                if (idx < 0 || idx >= entries.length) {
                  return const SizedBox.shrink();
                }
                final date = entries[idx].key;
                return Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(
                    date.substring(5), // MM-dd
                    style: const TextStyle(fontSize: 10),
                  ),
                );
              },
            ),
          ),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 36,
              getTitlesWidget: (value, meta) {
                return Text(
                  value.toInt().toString(),
                  style: const TextStyle(fontSize: 10),
                );
              },
            ),
          ),
        ),
        borderData: FlBorderData(show: false),
        lineBarsData: [
          LineChartBarData(
            spots: entries.asMap().entries.map((e) {
              return FlSpot(e.key.toDouble(), e.value.value.toDouble());
            }).toList(),
            isCurved: true,
            preventCurveOverShooting: true,
            color: const Color(0xFF086302),
            barWidth: 2.5,
            dotData: FlDotData(
              show: entries.length <= 31,
              getDotPainter: (spot, xPercentage, bar, index) =>
                  FlDotCirclePainter(radius: 3, color: const Color(0xFF086302)),
            ),
            belowBarData: BarAreaData(
              show: true,
              color: const Color(0xFF086302).withValues(alpha: 0.15),
            ),
          ),
        ],
      ),
    );
  }
}

// --- Top Vendors Horizontal Bar Chart ---
class _TopVendorsChart extends StatelessWidget {
  final List topVendors;
  final Locale locale;

  const _TopVendorsChart({required this.topVendors, required this.locale});

  @override
  Widget build(BuildContext context) {
    final maxCount = topVendors.fold<int>(
      0,
      (m, v) => v.viewCount > m ? v.viewCount : m,
    );

    return BarChart(
      BarChartData(
        alignment: BarChartAlignment.spaceAround,
        maxY: maxCount > 0 ? maxCount * 1.2 : 5,
        barTouchData: BarTouchData(
          touchTooltipData: BarTouchTooltipData(
            getTooltipItem: (group, groupIndex, rod, rodIndex) {
              final stat = topVendors[group.x.toInt()];
              final name = locale.languageCode == 'en'
                  ? (stat.vendorNameEn ?? stat.vendorName)
                  : stat.vendorName;
              return BarTooltipItem(
                '$name\n${stat.viewCount}',
                const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              );
            },
          ),
        ),
        titlesData: FlTitlesData(
          topTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          rightTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 36,
              getTitlesWidget: (value, meta) {
                final idx = value.toInt();
                if (idx < 0 || idx >= topVendors.length) {
                  return const SizedBox.shrink();
                }
                final stat = topVendors[idx];
                final name = locale.languageCode == 'en'
                    ? (stat.vendorNameEn ?? stat.vendorName)
                    : stat.vendorName;
                return Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(
                    name.length > 8 ? '${name.substring(0, 8)}..' : name,
                    style: const TextStyle(fontSize: 9),
                  ),
                );
              },
            ),
          ),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 32,
              getTitlesWidget: (value, meta) {
                return Text(
                  value.toInt().toString(),
                  style: const TextStyle(fontSize: 10),
                );
              },
            ),
          ),
        ),
        borderData: FlBorderData(show: false),
        gridData: const FlGridData(show: true, drawVerticalLine: false),
        barGroups: topVendors.asMap().entries.map((entry) {
          return BarChartGroupData(
            x: entry.key,
            barRods: [
              BarChartRodData(
                toY: entry.value.viewCount.toDouble(),
                color: const Color(0xFF086302),
                width: 16,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(4),
                ),
              ),
            ],
          );
        }).toList(),
      ),
    );
  }
}
