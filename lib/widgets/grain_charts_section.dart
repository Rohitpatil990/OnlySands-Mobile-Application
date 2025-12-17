/// GrainChartsSection
/// Renders a line chart for avg, D50, D70
/// Used under Location Information (Sample Detail Screen)
library;

import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';

class GrainChartsSection extends StatelessWidget {
  final double avg;
  final double d50;
  final double d70;

  const GrainChartsSection({
    super.key,
    required this.avg,
    required this.d50,
    required this.d70,
  });

  // Color scheme for consistent styling
  static const Color _avgColor = Color(0xFF2196F3); // Blue
  static const Color _d50Color = Color(0xFF4CAF50); // Green
  static const Color _d70Color = Color(0xFFFFC107); // Amber

  @override
  Widget build(BuildContext context) {
    // Consider data valid if at least one metric is present (> 0).
    // This lets the chart render when some metrics are missing while
    // clearly showing available values. If all are zero, we still
    // show the 'Data Not Available' message.
    final hasValidData = (avg > 0) || (d50 > 0) || (d70 > 0);

    if (!hasValidData) {
      // When there are no measured values, still render the card and an
      // empty chart area so the UI remains consistent and the user can
      // see where the chart will appear once measurements exist.
      return Card(
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Grain Size Analysis',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.grey[800],
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Particle Size Distribution Chart',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey[600],
                ),
              ),
              const SizedBox(height: 12),
              // Show an empty chart with zeroed axes so users can see the
              // chart layout even when there is no data yet.
              Row(
                children: [
                  RotatedBox(
                    quarterTurns: 3,
                    child: Text(
                      'Grain Size (mm)',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: Colors.grey[700],
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(child: _buildLineChart()),
                ],
              ),
              const SizedBox(height: 12),
              Center(
                child: Text(
                  'No measured values yet',
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.grey[500],
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              _buildStatisticsTable(),
              const SizedBox(height: 12),
              _buildLegend(),
            ],
          ),
        ),
      );
    }

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Text(
              'Grain Size Analysis',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Colors.grey[800],
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Particle Size Distribution Chart',
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey[600],
              ),
            ),
            const SizedBox(height: 16),

            // Axis label + Chart
            Row(
              children: [
                RotatedBox(
                  quarterTurns: 3,
                  child: Text(
                    'Grain Size (mm)',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: Colors.grey[700],
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(child: _buildLineChart()),
              ],
            ),
            const SizedBox(height: 12),
            Center(
              child: Text(
                'Metric Type',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                  color: Colors.grey[600],
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Statistics Table
            _buildStatisticsTable(),
            const SizedBox(height: 12),

            // Legend
            _buildLegend(),
          ],
        ),
      ),
    );
  }

  /// Builds the line chart showing Avg, D50, D70 distribution (SIH standard)
  Widget _buildLineChart() {
    // compute a nice Y axis scale and interval
    final scale = _computeYAxis();
    final maxY = scale['maxY']!;
    final interval = scale['interval']!;

    return SizedBox(
      height: 240,
      child: LineChart(
        LineChartData(
          lineTouchData: LineTouchData(
            touchTooltipData: LineTouchTooltipData(
              getTooltipColor: (_) => Colors.grey.shade800.withOpacity(0.95),
              tooltipRoundedRadius: 8,
              tooltipMargin: 8,
              getTooltipItems: (touchedSpots) {
                return touchedSpots.map((t) {
                  final labels = [
                    'Average Grain Size',
                    'D50 Percentile',
                    'D70 Percentile'
                  ];
                  final label = labels.isNotEmpty && t.barIndex < labels.length
                      ? labels[t.barIndex]
                      : '';
                  return LineTooltipItem(
                    '$label\n${t.y.toStringAsFixed(3)} mm',
                    const TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                    ),
                  );
                }).toList();
              },
            ),
            handleBuiltInTouches: true,
          ),
          gridData: FlGridData(
            show: true,
            drawVerticalLine: true,
            horizontalInterval: interval,
            verticalInterval: 1,
            getDrawingHorizontalLine: (value) => FlLine(
              color: Colors.grey.withOpacity(0.2),
              strokeWidth: 0.8,
            ),
            getDrawingVerticalLine: (value) => FlLine(
              color: Colors.grey.withOpacity(0.1),
              strokeWidth: 0.6,
            ),
          ),
          titlesData: FlTitlesData(
            show: true,
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                interval: 1,
                getTitlesWidget: (value, meta) {
                  const titles = ['Average', 'D50', 'D70'];
                  if (value.toInt() >= 0 && value.toInt() < titles.length) {
                    return Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text(
                        titles[value.toInt()],
                        style: TextStyle(
                          color: Colors.grey.shade700,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    );
                  }
                  return const SizedBox.shrink();
                },
              ),
            ),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (value, meta) {
                  // show labels at interval points
                  final tol = interval * 0.0001;
                  if ((value % interval).abs() < tol ||
                      ((interval - (value % interval)).abs() < tol)) {
                    return Text(
                      value.toStringAsFixed(2),
                      style: TextStyle(
                        color: Colors.grey.shade700,
                        fontSize: 10,
                        fontWeight: FontWeight.w500,
                      ),
                    );
                  }
                  return const SizedBox.shrink();
                },
                reservedSize: 50,
              ),
            ),
            rightTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            topTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
          ),
          borderData: FlBorderData(
            show: true,
            border: Border(
              bottom: BorderSide(color: Colors.grey.shade400, width: 1.2),
              left: BorderSide(color: Colors.grey.shade400, width: 1.2),
              right: BorderSide.none,
              top: BorderSide.none,
            ),
          ),
          minX: 0,
          maxX: 2,
          minY: 0,
          maxY: maxY,
          lineBarsData: [
            // Single curved line connecting Avg -> D50 -> D70 (SIH standard)
            LineChartBarData(
              spots: [
                FlSpot(0, avg),
                FlSpot(1, d50),
                FlSpot(2, d70),
              ],
              isCurved: true,
              curveSmoothness: 0.35,
              color: Colors.indigo.shade600,
              barWidth: 2.8,
              isStrokeCapRound: true,
              dotData: FlDotData(
                show: true,
                getDotPainter: (spot, percent, barData, index) {
                  // color dots per metric
                  final x = spot.x;
                  Color c = _avgColor;
                  if (x == 1) c = _d50Color;
                  if (x == 2) c = _d70Color;
                  return FlDotCirclePainter(
                    radius: 5.5,
                    color: c,
                    strokeWidth: 2.5,
                    strokeColor: Colors.white,
                  );
                },
              ),
              belowBarData: BarAreaData(
                show: true,
                gradient: LinearGradient(
                  colors: [
                    Colors.indigo.shade100.withOpacity(0.15),
                    Colors.transparent
                  ],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Compute a nice Y axis interval and max value for the chart
  /// Returns a map with keys 'interval' and 'maxY'
  Map<String, double> _computeYAxis() {
    final maxRaw = _getMaxValue();
    // When there is no data, use a default scale that includes some headroom
    if (maxRaw <= 0) return {'interval': 0.5, 'maxY': 2.0};

    // target number of intervals (rows) on Y axis
    const targetTicks = 4;
    final rawInterval = maxRaw / targetTicks;

    // nice number algorithm: 1, 2, 5 times power of ten
    final exponent =
        math.pow(10, math.log(rawInterval) / math.ln10).floorToDouble();
    // compute fraction
    final frac = rawInterval / exponent;
    double niceFrac;
    if (frac <= 1) {
      niceFrac = 1;
    } else if (frac <= 2) {
      niceFrac = 2;
    } else if (frac <= 5) {
      niceFrac = 5;
    } else {
      niceFrac = 10;
    }
    final interval = niceFrac * exponent;

    // round max up to nearest interval* and ensure interval is never zero
    final maxY = (maxRaw / interval).ceilToDouble() * interval;
    final safeInterval = interval > 0 ? interval : 0.5;
    return {'interval': safeInterval, 'maxY': maxY};
  }

  /// Builds a statistics table showing values
  Widget _buildStatisticsTable() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey[200]!),
      ),
      padding: const EdgeInsets.all(12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _buildStatItem('Avg',
              avg > 0 ? '${avg.toStringAsFixed(2)} mm' : 'N/A', _avgColor),
          Container(
            height: 40,
            width: 1,
            color: Colors.grey[300],
          ),
          _buildStatItem('D50',
              d50 > 0 ? '${d50.toStringAsFixed(2)} mm' : 'N/A', _d50Color),
          Container(
            height: 40,
            width: 1,
            color: Colors.grey[300],
          ),
          _buildStatItem('D70',
              d70 > 0 ? '${d70.toStringAsFixed(2)} mm' : 'N/A', _d70Color),
        ],
      ),
    );
  }

  /// Builds a single statistics item
  Widget _buildStatItem(String label, String value, Color color) {
    return Column(
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 11,
            color: Colors.grey[600],
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ],
    );
  }

  /// Builds the legend row
  Widget _buildLegend() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _buildLegendItem('Avg', _avgColor),
        _buildLegendItem('D50', _d50Color),
        _buildLegendItem('D70', _d70Color),
      ],
    );
  }

  /// Builds a single legend item (color dot + label)
  Widget _buildLegendItem(String label, Color color) {
    return Row(
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: TextStyle(
            fontSize: 11,
            color: Colors.grey[700],
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  /// Calculates the maximum value for Y-axis scaling
  double _getMaxValue() {
    return [avg, d50, d70].reduce((a, b) => a > b ? a : b);
  }
}
