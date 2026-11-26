import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../models/health_record_model.dart';
import '../../providers/health_provider.dart';
import '../../widgets/common_widgets.dart';

/// Simple trend visualization — plots the most recent readings in
/// chronological order. Purely visual/informational, no interpretation or
/// diagnosis is generated from the trend (per SRS scope: "Do not create
/// fake medical conclusions").
class HealthTrendsScreen extends StatelessWidget {
  const HealthTrendsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final health = context.watch<HealthProvider>();

    // Oldest -> newest, capped to the most recent 14 entries for readability.
    final bp = health.bpRecords.reversed.toList();
    final bpRecent = bp.length > 14 ? bp.sublist(bp.length - 14) : bp;

    final sugar = health.sugarRecords.reversed.toList();
    final sugarRecent = sugar.length > 14 ? sugar.sublist(sugar.length - 14) : sugar;

    return Scaffold(
      appBar: AppBar(title: const Text('Health Trends')),
      body: health.isLoading
          ? const LoadingIndicator()
          : ListView(
              padding: const EdgeInsets.all(20),
              children: [
                const Text('Blood Pressure Trend',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                const SizedBox(height: 12),
                bpRecent.length < 2
                    ? const _NotEnoughData()
                    : AppCard(child: SizedBox(height: 200, child: _BpChart(records: bpRecent))),
                const SizedBox(height: 12),
                const _Legend(items: [
                  _LegendItem(color: AppColors.primary, label: 'Systolic'),
                  _LegendItem(color: AppColors.accent, label: 'Diastolic'),
                ]),
                const SizedBox(height: 28),
                const Text('Blood Sugar Trend',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                const SizedBox(height: 12),
                sugarRecent.length < 2
                    ? const _NotEnoughData()
                    : AppCard(child: SizedBox(height: 200, child: _SugarChart(records: sugarRecent))),
              ],
            ),
    );
  }
}

class _NotEnoughData extends StatelessWidget {
  const _NotEnoughData();

  @override
  Widget build(BuildContext context) {
    return const AppCard(
      child: SizedBox(
        height: 120,
        child: Center(
          child: Text(
            'Not enough readings yet to show a trend.\nSave at least 2 readings.',
            textAlign: TextAlign.center,
            style: TextStyle(color: AppColors.textSecondary, fontSize: 12.5),
          ),
        ),
      ),
    );
  }
}

class _BpChart extends StatelessWidget {
  final List<HealthRecordModel> records;
  const _BpChart({required this.records});

  @override
  Widget build(BuildContext context) {
    return LineChart(
      LineChartData(
        gridData: const FlGridData(show: true, drawVerticalLine: false),
        titlesData: const FlTitlesData(
          topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
          bottomTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(showTitles: true, reservedSize: 32),
          ),
        ),
        borderData: FlBorderData(show: false),
        lineBarsData: [
          LineChartBarData(
            spots: [
              for (int i = 0; i < records.length; i++)
                FlSpot(i.toDouble(), (records[i].systolic ?? 0).toDouble()),
            ],
            isCurved: true,
            color: AppColors.primary,
            barWidth: 3,
            dotData: const FlDotData(show: false),
          ),
          LineChartBarData(
            spots: [
              for (int i = 0; i < records.length; i++)
                FlSpot(i.toDouble(), (records[i].diastolic ?? 0).toDouble()),
            ],
            isCurved: true,
            color: AppColors.accent,
            barWidth: 3,
            dotData: const FlDotData(show: false),
          ),
        ],
      ),
    );
  }
}

class _SugarChart extends StatelessWidget {
  final List<HealthRecordModel> records;
  const _SugarChart({required this.records});

  @override
  Widget build(BuildContext context) {
    return LineChart(
      LineChartData(
        gridData: const FlGridData(show: true, drawVerticalLine: false),
        titlesData: const FlTitlesData(
          topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
          bottomTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(showTitles: true, reservedSize: 32),
          ),
        ),
        borderData: FlBorderData(show: false),
        lineBarsData: [
          LineChartBarData(
            spots: [
              for (int i = 0; i < records.length; i++)
                FlSpot(i.toDouble(), (records[i].bloodSugar ?? 0).toDouble()),
            ],
            isCurved: true,
            color: AppColors.primary,
            barWidth: 3,
            dotData: const FlDotData(show: false),
            belowBarData: BarAreaData(
              show: true,
              color: AppColors.primary.withOpacity(0.12),
            ),
          ),
        ],
      ),
    );
  }
}

class _LegendItem {
  final Color color;
  final String label;
  const _LegendItem({required this.color, required this.label});
}

class _Legend extends StatelessWidget {
  final List<_LegendItem> items;
  const _Legend({required this.items});

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 16,
      children: items
          .map((i) => Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                      width: 10,
                      height: 10,
                      decoration:
                          BoxDecoration(color: i.color, shape: BoxShape.circle)),
                  const SizedBox(width: 6),
                  Text(i.label,
                      style: const TextStyle(
                          fontSize: 11.5, color: AppColors.textSecondary)),
                ],
              ))
          .toList(),
    );
  }
}
