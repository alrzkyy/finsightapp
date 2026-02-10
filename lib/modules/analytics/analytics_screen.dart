import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:finsight/modules/analytics/analytics_controller.dart';
import 'package:finsight/core/repositories/analytics_repository.dart';
import 'package:finsight/core/providers/settings_provider.dart';

class AnalyticsScreen extends ConsumerWidget {
  const AnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final analyticsState = ref.watch(analyticsProvider);
    final settings = ref.watch(settingsProvider);
    final settingsNotifier = ref.read(settingsProvider.notifier);

    final theme = Theme.of(context);
    final isIndo = settings.language == 'id';

    final currencyFormat = NumberFormat.currency(
      locale: settingsNotifier.currencyLocale,
      symbol: settingsNotifier.currencySymbol,
      decimalDigits: settings.currency == 'IDR' ? 0 : 2,
    );

    if (analyticsState.isLoading && analyticsState.data == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final data = analyticsState.data;
    if (data == null) {
      return Scaffold(
        appBar: AppBar(title: Text(isIndo ? "Analitik" : "Analytics")),
        body: Center(
          child: Text(
            isIndo
                ? "Belum ada data analitik."
                : "No analytics data available yet.",
          ),
        ),
      );
    }

    final categoryBreakdown = data.categoryBreakdown;
    final sortedKeys = categoryBreakdown.keys.toList()
      ..sort((a, b) => categoryBreakdown[b]!.compareTo(categoryBreakdown[a]!));

    return Scaffold(
      appBar: AppBar(
        title: Text(
          isIndo ? "Statistik" : "Statistics",
          style: GoogleFonts.outfit(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => ref.refresh(analyticsProvider),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async => ref.refresh(analyticsProvider),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Summary Cards
              Row(
                children: [
                  Expanded(
                    child: _buildSummaryCard(
                      context,
                      isIndo ? "Pemasukan" : "Income",
                      currencyFormat.format(data.totalIncome),
                      Colors.greenAccent[700]!,
                      Icons.arrow_upward,
                    ).animate().scale(delay: 100.ms).fadeIn(),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _buildSummaryCard(
                      context,
                      isIndo ? "Pengeluaran" : "Expense",
                      currencyFormat.format(data.totalExpense),
                      Colors.redAccent,
                      Icons.arrow_downward,
                    ).animate().scale(delay: 200.ms).fadeIn(),
                  ),
                ],
              ),

              const SizedBox(height: 32),

              // Trends Chart
              _buildSectionTitle(
                context,
                isIndo ? "Tren 6 Bulan Terakhir" : "Last 6 Months Trend",
              ),
              const SizedBox(height: 16),
              Container(
                height: 250,
                padding: const EdgeInsets.fromLTRB(8, 24, 24, 8),
                decoration: BoxDecoration(
                  color: theme.cardColor,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: theme.dividerColor.withOpacity(0.05),
                  ),
                ),
                child:
                    BarChart(
                          BarChartData(
                            alignment: BarChartAlignment.spaceAround,
                            maxY: _getMaxY(data.monthlyTrends),
                            barTouchData: BarTouchData(enabled: true),
                            titlesData: FlTitlesData(
                              show: true,
                              bottomTitles: AxisTitles(
                                sideTitles: SideTitles(
                                  showTitles: true,
                                  getTitlesWidget: (value, meta) {
                                    final index = value.toInt();
                                    if (index >= 0 &&
                                        index < data.monthlyTrends.length) {
                                      return Padding(
                                        padding: const EdgeInsets.only(
                                          top: 8.0,
                                        ),
                                        child: Text(
                                          data.monthlyTrends[index].month,
                                          style: GoogleFonts.inter(
                                            fontSize: 10,
                                            color: theme.hintColor,
                                          ),
                                        ),
                                      );
                                    }
                                    return const SizedBox();
                                  },
                                ),
                              ),
                              leftTitles: const AxisTitles(
                                sideTitles: SideTitles(showTitles: false),
                              ),
                              topTitles: const AxisTitles(
                                sideTitles: SideTitles(showTitles: false),
                              ),
                              rightTitles: const AxisTitles(
                                sideTitles: SideTitles(showTitles: false),
                              ),
                            ),
                            gridData: const FlGridData(show: false),
                            borderData: FlBorderData(show: false),
                            barGroups: data.monthlyTrends.asMap().entries.map((
                              entry,
                            ) {
                              return BarChartGroupData(
                                x: entry.key,
                                barRods: [
                                  BarChartRodData(
                                    toY: entry.value.income,
                                    color: Colors.greenAccent[700],
                                    width: 8,
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  BarChartRodData(
                                    toY: entry.value.expense,
                                    color: Colors.redAccent,
                                    width: 8,
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                ],
                              );
                            }).toList(),
                          ),
                        )
                        .animate()
                        .scale(
                          begin: const Offset(0.8, 0.8),
                          duration: 600.ms,
                          curve: Curves.elasticOut,
                        )
                        .fadeIn(duration: 600.ms),
              ),

              const SizedBox(height: 32),

              // Category Breakdown
              _buildSectionTitle(
                context,
                isIndo ? "Berdasarkan Kategori" : "By Category",
              ),
              const SizedBox(height: 24),
              if (categoryBreakdown.isEmpty)
                Center(
                  child: Text(
                    isIndo ? "Belum ada pengeluaran" : "No expenses yet",
                  ),
                )
              else
                Column(
                  children: [
                    SizedBox(
                          height: 200,
                          child: PieChart(
                            PieChartData(
                              sectionsSpace: 4,
                              centerSpaceRadius: 40,
                              sections: sortedKeys.map((category) {
                                final index = sortedKeys.indexOf(category);
                                final color = Colors
                                    .primaries[index % Colors.primaries.length];
                                final value = categoryBreakdown[category]!;
                                final percentage = data.totalExpense > 0
                                    ? (value / data.totalExpense * 100)
                                    : 0.0;

                                return PieChartSectionData(
                                  color: color,
                                  value: value,
                                  title: '${percentage.toStringAsFixed(0)}%',
                                  radius: 60,
                                  titleStyle: GoogleFonts.inter(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                );
                              }).toList(),
                            ),
                          ),
                        )
                        .animate()
                        .scale(
                          begin: const Offset(0.7, 0.7),
                          delay: 400.ms,
                          duration: 800.ms,
                          curve: Curves.elasticOut,
                        )
                        .fadeIn(),
                    const SizedBox(height: 24),
                    ...sortedKeys.map((category) {
                      final index = sortedKeys.indexOf(category);
                      final color =
                          Colors.primaries[index % Colors.primaries.length];
                      final value = categoryBreakdown[category]!;

                      return Container(
                            margin: const EdgeInsets.only(bottom: 12),
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: theme.cardColor,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: theme.dividerColor.withOpacity(0.05),
                              ),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 12,
                                  height: 12,
                                  decoration: BoxDecoration(
                                    color: color,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Text(
                                  category,
                                  style: GoogleFonts.inter(
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                const Spacer(),
                                Text(
                                  currencyFormat.format(value),
                                  style: GoogleFonts.inter(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          )
                          .animate()
                          .fadeIn(delay: (600 + (index * 100)).ms)
                          .slideX(
                            begin: 0.2,
                            end: 0,
                            curve: Curves.easeOutQuad,
                          );
                    }).toList(),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }

  double _getMaxY(List<MonthlyTrend> trends) {
    double max = 1000;
    for (var t in trends) {
      if (t.income > max) max = t.income;
      if (t.expense > max) max = t.expense;
    }
    return max * 1.2;
  }

  Widget _buildSummaryCard(
    BuildContext context,
    String title,
    String value,
    Color color,
    IconData icon,
  ) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: theme.dividerColor.withOpacity(0.05)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(height: 12),
          Text(
            title,
            style: GoogleFonts.inter(fontSize: 12, color: theme.hintColor),
          ),
          const SizedBox(height: 4),
          FittedBox(
            child: Text(
              value,
              style: GoogleFonts.inter(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(BuildContext context, String title) {
    return Text(
      title,
      style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.bold),
    );
  }
}
