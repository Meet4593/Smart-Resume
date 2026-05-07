import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../providers/application_provider.dart';
import '../../../providers/resume_provider.dart';
import '../../../providers/auth_provider.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_theme.dart';

import '../../applications/widgets/application_card.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final applications = ref.watch(applicationProvider);
    final resumes = ref.watch(resumeProvider);
    final user = ref.watch(authProvider);
    final statusCounts = ref.watch(statusCountsProvider);

    final recentApps = applications.take(5).toList();
    final totalApps = applications.length;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // Simple pinned AppBar (no FlexibleSpaceBar overlap)
          SliverAppBar(
            backgroundColor: AppTheme.primaryColor,
            pinned: true,
            title: Text(
              'Dashboard',
              style: GoogleFonts.poppins(
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.search, color: Colors.white),
                onPressed: () => context.push('/search'),
              ),
            ],
          ),

          // Gradient hero header as a sliver item
          SliverToBoxAdapter(
            child: Container(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 28),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [AppTheme.primaryColor, AppTheme.primaryDark],
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Hello, ${user?.name ?? 'Jobseeker'}! 👋',
                    style: GoogleFonts.poppins(
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Track your career journey',
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      color: Colors.white.withValues(alpha: 0.85),
                    ),
                  ),
                ],
              ),
            ),
          ),

          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Stats row
                  Row(
                    children: [
                      Expanded(
                        child: _StatCard(
                          title: 'Total\nApplications',
                          value: '$totalApps',
                          icon: Icons.work_outline,
                          gradient: const [
                            AppTheme.primaryColor,
                            AppTheme.primaryDark
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _StatCard(
                          title: 'My\nResumes',
                          value: '${resumes.length}',
                          icon: Icons.description_outlined,
                          gradient: const [
                            AppTheme.secondaryColor,
                            AppTheme.secondaryDark
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _StatCard(
                          title: 'Selected',
                          value: '${statusCounts['Selected'] ?? 0}',
                          icon: Icons.check_circle_outline,
                          gradient: [
                            AppTheme.statusSelected,
                            AppTheme.statusSelected.withGreen(140)
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _StatCard(
                          title: 'Interviews',
                          value:
                              '${statusCounts['Interview Scheduled'] ?? 0}',
                          icon: Icons.event_outlined,
                          gradient: [
                            AppTheme.statusInterview,
                            AppTheme.statusInterview.withBlue(255)
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // Pie Chart
                  if (totalApps > 0) ...[
                    Text(
                      'Application Status Overview',
                      style: GoogleFonts.poppins(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: _StatusPieChart(
                            statusCounts: statusCounts),
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Bar Chart
                    Text(
                      'Applications by Status',
                      style: GoogleFonts.poppins(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: _StatusBarChart(
                            statusCounts: statusCounts),
                      ),
                    ),
                    const SizedBox(height: 24),
                  ] else ...[
                    _EmptyDashboard(
                      onAddResume: () => context.push('/resume/new'),
                      onAddApp: () => context.push('/application/new'),
                    ),
                  ],

                  // Recent Applications
                  if (recentApps.isNotEmpty) ...[
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Recent Applications',
                          style: GoogleFonts.poppins(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        TextButton(
                          onPressed: () => context.go('/applications'),
                          child: const Text('See All'),
                        ),
                      ],
                    ),
                    ...recentApps.map((app) => ApplicationCard(
                          application: app,
                          onTap: () =>
                              context.push('/application/edit/${app.id}'),
                          onDelete: () async {
                            await ref
                                .read(applicationProvider.notifier)
                                .deleteApplication(app.id);
                          },
                          onStatusChange: (s) async {
                            await ref
                                .read(applicationProvider.notifier)
                                .updateStatus(app.id, s);
                          },
                        )),
                    const SizedBox(height: 24),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final List<Color> gradient;

  const _StatCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.gradient,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: gradient,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: gradient[0].withOpacity(0.3),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: Colors.white.withOpacity(0.8), size: 24),
          const SizedBox(height: 12),
          Text(
            value,
            style: GoogleFonts.poppins(
              fontSize: 30,
              fontWeight: FontWeight.w700,
              color: Colors.white,
              height: 1,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: GoogleFonts.poppins(
              fontSize: 12,
              color: Colors.white.withOpacity(0.85),
              height: 1.3,
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusPieChart extends StatefulWidget {
  final Map<String, int> statusCounts;

  const _StatusPieChart({required this.statusCounts});

  @override
  State<_StatusPieChart> createState() => _StatusPieChartState();
}

class _StatusPieChartState extends State<_StatusPieChart> {
  int _touchedIndex = -1;

  @override
  Widget build(BuildContext context) {
    final sections = <PieChartSectionData>[];
    int idx = 0;
    for (final entry in widget.statusCounts.entries) {
      if (entry.value == 0) {
        idx++;
        continue;
      }
      final color = AppConstants.statusColors[entry.key]!;
      final isTouched = _touchedIndex == idx;
      sections.add(PieChartSectionData(
        value: entry.value.toDouble(),
        color: color,
        title: isTouched ? '${entry.value}' : '',
        radius: isTouched ? 80 : 65,
        titleStyle: GoogleFonts.poppins(
          fontSize: 14,
          fontWeight: FontWeight.w700,
          color: Colors.white,
        ),
        badgeWidget: !isTouched
            ? null
            : Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                    color: color,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                          color: color.withOpacity(0.5), blurRadius: 8)
                    ]),
                child: Text(
                  '${entry.value}',
                  style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 12),
                ),
              ),
        badgePositionPercentageOffset: 1.1,
      ));
      idx++;
    }

    if (sections.isEmpty) return const SizedBox.shrink();

    return Column(
      children: [
        SizedBox(
          height: 200,
          child: PieChart(
            PieChartData(
              pieTouchData: PieTouchData(
                touchCallback: (event, response) {
                  setState(() {
                    if (!event.isInterestedForInteractions ||
                        response == null ||
                        response.touchedSection == null) {
                      _touchedIndex = -1;
                    } else {
                      _touchedIndex =
                          response.touchedSection!.touchedSectionIndex;
                    }
                  });
                },
              ),
              borderData: FlBorderData(show: false),
              sectionsSpace: 3,
              centerSpaceRadius: 40,
              sections: sections,
            ),
          ),
        ),
        const SizedBox(height: 16),
        // Legend
        Wrap(
          spacing: 12,
          runSpacing: 8,
          children: widget.statusCounts.entries
              .where((e) => e.value > 0)
              .map((e) {
            final color = AppConstants.statusColors[e.key]!;
            return Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                        color: color, shape: BoxShape.circle)),
                const SizedBox(width: 4),
                Text(
                  '${e.key} (${e.value})',
                  style: GoogleFonts.poppins(fontSize: 11),
                ),
              ],
            );
          }).toList(),
        ),
      ],
    );
  }
}

class _StatusBarChart extends StatelessWidget {
  final Map<String, int> statusCounts;

  const _StatusBarChart({required this.statusCounts});

  @override
  Widget build(BuildContext context) {
    final statuses = AppConstants.applicationStatuses;
    final maxY = statusCounts.values.isEmpty
        ? 5.0
        : (statusCounts.values.reduce((a, b) => a > b ? a : b) + 2)
            .toDouble();

    final groups = statuses.asMap().entries.map((entry) {
      final idx = entry.key;
      final status = entry.value;
      final count = statusCounts[status] ?? 0;
      final color = AppConstants.statusColors[status]!;
      return BarChartGroupData(
        x: idx,
        barRods: [
          BarChartRodData(
            toY: count.toDouble(),
            color: color,
            width: 20,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(6)),
            backDrawRodData: BackgroundBarChartRodData(
              show: true,
              toY: maxY,
              color: color.withOpacity(0.08),
            ),
          ),
        ],
      );
    }).toList();

    return SizedBox(
      height: 220,
      child: BarChart(
        BarChartData(
          maxY: maxY,
          alignment: BarChartAlignment.spaceAround,
          barGroups: groups,
          gridData: FlGridData(
            show: true,
            drawVerticalLine: false,
            horizontalInterval: 1,
            getDrawingHorizontalLine: (value) => FlLine(
              color: Theme.of(context).dividerColor,
              strokeWidth: 1,
            ),
          ),
          borderData: FlBorderData(show: false),
          titlesData: FlTitlesData(
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                interval: 1,
                getTitlesWidget: (value, _) {
                  if (value % 1 == 0 && value >= 0) {
                    return Text(
                      value.toInt().toString(),
                      style: GoogleFonts.poppins(fontSize: 10),
                    );
                  }
                  return const SizedBox.shrink();
                },
                reservedSize: 28,
              ),
            ),
            rightTitles: const AxisTitles(
                sideTitles: SideTitles(showTitles: false)),
            topTitles: const AxisTitles(
                sideTitles: SideTitles(showTitles: false)),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (value, _) {
                  final labels = ['App', 'Short', 'Intv', 'Rej', 'Sel'];
                  final idx = value.toInt();
                  if (idx < 0 || idx >= labels.length) {
                    return const SizedBox.shrink();
                  }
                  return Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(
                      labels[idx],
                      style: GoogleFonts.poppins(fontSize: 10),
                    ),
                  );
                },
                reservedSize: 28,
              ),
            ),
          ),
          barTouchData: BarTouchData(
            touchTooltipData: BarTouchTooltipData(
              getTooltipItem: (group, _, rod, __) {
                return BarTooltipItem(
                  '${statuses[group.x]}\n${rod.toY.toInt()}',
                  GoogleFonts.poppins(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w600),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _EmptyDashboard extends StatelessWidget {
  final VoidCallback onAddResume;
  final VoidCallback onAddApp;

  const _EmptyDashboard(
      {required this.onAddResume, required this.onAddApp});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Icon(
              Icons.rocket_launch_outlined,
              size: 56,
              color: AppTheme.primaryColor.withOpacity(0.4),
            ),
            const SizedBox(height: 16),
            Text(
              'Start Your Career Journey',
              style: GoogleFonts.poppins(
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Create a resume and start tracking your job applications to see insights here.',
              style: GoogleFonts.poppins(
                fontSize: 13,
                color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: 44,
                    child: OutlinedButton.icon(
                      onPressed: onAddResume,
                      icon: const Icon(Icons.description_outlined, size: 16),
                      label: const Text(
                        'Resume',
                        overflow: TextOverflow.ellipsis,
                        maxLines: 1,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: SizedBox(
                    height: 44,
                    child: ElevatedButton.icon(
                      onPressed: onAddApp,
                      icon: const Icon(Icons.add, size: 16),
                      label: const Text(
                        'Application',
                        overflow: TextOverflow.ellipsis,
                        maxLines: 1,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
