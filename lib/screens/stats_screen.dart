import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../database/database_helper.dart';
import '../theme/app_colors.dart';
import '../theme/app_sizes.dart';
import '../widgets/glass_container.dart';
import '../widgets/section_header.dart';

class StatsScreen extends StatefulWidget {
  const StatsScreen({super.key});

  @override
  State<StatsScreen> createState() => _StatsScreenState();
}

class _StatsScreenState extends State<StatsScreen> {
  final _db = DatabaseHelper.instance;
  Map<String, int> _categoryData = {};
  Map<String, int> _statusData = {};
  Map<int, int> _monthlyData = {};
  int _bookCount = 0;
  int _loanCount = 0;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final cat = await _db.getBooksByCategoryCount();
    final st = await _db.getBooksByStatusCount();
    final month = await _db.getLoansByMonth(DateTime.now().year);
    final bc = await _db.getBookCount();
    final lc = await _db.getTotalLoanCount();
    if (!mounted) return;
    setState(() {
      _categoryData = cat;
      _statusData = st;
      _monthlyData = month;
      _bookCount = bc;
      _loanCount = lc;
      _loading = false;
    });
  }

  static final _chartColors = [
    AppColors.teal,
    AppColors.cyan,
    const Color(0xFFA78BFA),
    const Color(0xFFF472B6),
    AppColors.warning,
    AppColors.error,
    const Color(0xFF34D399),
    const Color(0xFF60A5FA),
    const Color(0xFFFB923C),
    const Color(0xFFE879F9),
  ];

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : RefreshIndicator(
                onRefresh: _loadData,
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(24, 8, 24, 100),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _header(cs),
                      const SizedBox(height: 24),
                      _statCards(cs),
                      const SizedBox(height: 32),

                      SectionHeader(
                        title: 'Kategori Buku',
                        barWidth: 16,
                        accentColor: cs.secondary,
                      ),
                      const SizedBox(height: 16),
                      _categoryPieChart(cs),
                      if (_categoryData.isNotEmpty) ...[
                        const SizedBox(height: 16),
                        _categoryLegend(),
                      ],
                      const SizedBox(height: 32),

                      SectionHeader(
                        title: 'Status Baca',
                        barWidth: 16,
                        accentColor: cs.secondary,
                      ),
                      const SizedBox(height: 16),
                      _statusBarChart(cs),
                      const SizedBox(height: 32),

                      SectionHeader(
                        title: 'Peminjaman ${DateTime.now().year}',
                        barWidth: 16,
                        accentColor: cs.secondary,
                      ),
                      const SizedBox(height: 16),
                      _monthlyBarChart(cs),
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ),
      ),
    );
  }

  Widget _header(ColorScheme cs) {
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Row(
        children: [
          IconButton(
            icon: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.glassBg,
                borderRadius: BorderRadius.circular(100),
                border: Border.all(color: AppColors.glassBorder),
              ),
              child: Icon(
                Icons.arrow_back_rounded,
                color: AppColors.textPrimary,
                size: 18,
              ),
            ),
            onPressed: () => Navigator.pop(context),
          ),
          const SizedBox(width: 12),
          Text(
            'STATISTIK',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary,
              letterSpacing: 3,
            ),
          ),
          const Spacer(),
          IconButton(
            icon: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.glassBg,
                borderRadius: BorderRadius.circular(100),
                border: Border.all(color: AppColors.glassBorder),
              ),
              child: Icon(
                Icons.refresh_rounded,
                color: AppColors.textSecondary,
                size: 18,
              ),
            ),
            onPressed: _loadData,
          ),
        ],
      ),
    );
  }

  Widget _statCards(ColorScheme cs) {
    return GlassContainer(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Expanded(child: _statCard(Icons.menu_book_rounded, 'Total Buku', '$_bookCount', cs.secondary)),
          Container(width: 1, height: 40, color: AppColors.glassBorder),
          Expanded(child: _statCard(Icons.swap_horiz_rounded, 'Total Pinjam', '$_loanCount', cs.tertiary)),
          Container(width: 1, height: 40, color: AppColors.glassBorder),
          Expanded(child: _statCard(Icons.category_rounded, 'Kategori', '${_categoryData.length}', AppColors.teal)),
        ],
      ),
    );
  }

  Widget _statCard(IconData icon, String label, String value, Color color) {
    return Column(
      children: [
        Icon(icon, color: color, size: 20),
        const SizedBox(height: 6),
        Text(
          value,
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w800,
            color: AppColors.textPrimary,
            letterSpacing: 0.5,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            fontSize: 10,
            color: AppColors.textMuted,
            letterSpacing: 0.5,
          ),
        ),
      ],
    );
  }

  Widget _categoryPieChart(ColorScheme cs) {
    if (_categoryData.isEmpty) {
      return _emptyChart('Belum ada data kategori');
    }
    return GlassContainer(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      child: SizedBox(
        height: 220,
        child: PieChart(
          PieChartData(
            sections: _categoryData.entries.toList().asMap().entries.map((e) {
              final i = e.key;
              final entry = e.value;
              return PieChartSectionData(
                value: entry.value.toDouble(),
                title: '${entry.value}',
                color: _chartColors[i % _chartColors.length],
                radius: 50,
                titleStyle: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              );
            }).toList(),
            sectionsSpace: 2,
            centerSpaceRadius: 40,
          ),
        ),
      ),
    );
  }

  Widget _categoryLegend() {
    return Wrap(
      spacing: 14,
      runSpacing: 8,
      children: _categoryData.entries.toList().asMap().entries.map((e) {
        final i = e.key;
        final entry = e.value;
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 10,
              height: 10,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: _chartColors[i % _chartColors.length],
              ),
            ),
            const SizedBox(width: 6),
            Text(
              '${entry.key} (${entry.value})',
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 12,
                letterSpacing: 0.3,
              ),
            ),
          ],
        );
      }).toList(),
    );
  }

  Widget _statusBarChart(ColorScheme cs) {
    if (_statusData.isEmpty) {
      return _emptyChart('Belum ada data status baca');
    }
    final statusOrder = ['Belum Dibaca', 'Sedang Dibaca', 'Sudah Dibaca'];
    final maxVal = _statusData.values.fold<int>(0, (a, b) => a > b ? a : b);
    return GlassContainer(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      child: Column(
        children: statusOrder.map((s) {
          final count = _statusData[s] ?? 0;
          final ratio = maxVal > 0 ? count / maxVal : 0.0;
          final color = AppColors.statusColor(s);
          return Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: Row(
              children: [
                SizedBox(
                  width: 110,
                  child: Text(
                    s,
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 13,
                      letterSpacing: 0.3,
                    ),
                  ),
                ),
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(AppSizes.radiusSm),
                    child: LinearProgressIndicator(
                      value: ratio,
                      backgroundColor: AppColors.bgSurfaceLight.withAlpha(80),
                      valueColor: AlwaysStoppedAnimation(color),
                      minHeight: 22,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                SizedBox(
                  width: 30,
                  child: Text(
                    '$count',
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _monthlyBarChart(ColorScheme cs) {
    final months = List.generate(12, (i) => i + 1);
    final maxVal = _monthlyData.values.fold<int>(0, (a, b) => a > b ? a : b);
    return GlassContainer(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      child: SizedBox(
        height: 220,
        child: BarChart(
          BarChartData(
            alignment: BarChartAlignment.spaceAround,
            maxY: (maxVal + 1).toDouble(),
            barTouchData: BarTouchData(
              touchTooltipData: BarTouchTooltipData(
                getTooltipItem: (group, _, rod, _) {
                  return BarTooltipItem(
                    '${rod.toY.toInt()} pinjaman',
                    const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  );
                },
              ),
            ),
            titlesData: FlTitlesData(
              show: true,
              bottomTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  getTitlesWidget: (v, _) {
                    final monthNames = [
                      'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
                      'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des',
                    ];
                    final idx = v.toInt() - 1;
                    if (idx < 0 || idx >= 12) return const SizedBox.shrink();
                    return Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(
                        monthNames[idx],
                        style: const TextStyle(
                          color: AppColors.textMuted,
                          fontSize: 10,
                        ),
                      ),
                    );
                  },
                ),
              ),
              leftTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  reservedSize: 28,
                  getTitlesWidget: (v, _) {
                    if (v % 1 != 0) return const SizedBox.shrink();
                    return Padding(
                      padding: const EdgeInsets.only(right: 4),
                      child: Text(
                        '${v.toInt()}',
                        style: const TextStyle(
                          color: AppColors.textMuted,
                          fontSize: 10,
                        ),
                      ),
                    );
                  },
                ),
              ),
              topTitles: const AxisTitles(
                  sideTitles: SideTitles(showTitles: false)),
              rightTitles: const AxisTitles(
                  sideTitles: SideTitles(showTitles: false)),
            ),
            gridData: FlGridData(
              show: true,
              drawVerticalLine: false,
              horizontalInterval: maxVal > 4 ? 1 : 1,
              getDrawingHorizontalLine: (v) => FlLine(
                color: AppColors.textMuted.withAlpha(30),
                strokeWidth: 1,
              ),
            ),
            borderData: FlBorderData(show: false),
            barGroups: months.map((m) {
              return BarChartGroupData(
                x: m,
                barRods: [
                  BarChartRodData(
                    toY: (_monthlyData[m] ?? 0).toDouble(),
                    color: cs.secondary,
                    width: 14,
                    borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(4)),
                  ),
                ],
              );
            }).toList(),
          ),
        ),
      ),
    );
  }

  Widget _emptyChart(String msg) {
    return GlassContainer(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 60),
      child: Center(
        child: Text(
          msg,
          style: const TextStyle(
            color: AppColors.textMuted,
            fontSize: 12,
            letterSpacing: 0.5,
          ),
        ),
      ),
    );
  }
}
