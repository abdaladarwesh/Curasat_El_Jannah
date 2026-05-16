import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/achievement_provider.dart';
import '../providers/checklist_provider.dart';
import '../widgets/glass_card.dart';
import 'day_details_screen.dart';

class AnalyticsScreen extends StatelessWidget {
  const AnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final achievements = Provider.of<AchievementProvider>(context);
    final checklist = Provider.of<ChecklistProvider>(context);
    final textTheme = Theme.of(context).textTheme;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 100),
        child: Column(
          children: [
            const SizedBox(height: 16),
            Text(
              'الإحصائيات والنمو',
              style: textTheme.headlineLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'تتبع تقدمك في رحلتك الروحية.',
              style: textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            _WeeklyStreakCard(achievements: achievements, checklist: checklist),
            const SizedBox(height: 24),
            _CommitmentHeatmap(checklist: checklist),
            const SizedBox(height: 24),
            _PrayerLocationCard(checklist: checklist),
            const SizedBox(height: 24),
            _HistoryList(checklist: checklist),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}

class _HistoryList extends StatelessWidget {
  final ChecklistProvider checklist;

  const _HistoryList({required this.checklist});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final history = checklist.history;

    if (history.isEmpty) {
      return const SizedBox.shrink();
    }

    final sortedDates = history.keys.toList()..sort((a, b) => b.compareTo(a));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Text('سجل الأيام السابقة', style: textTheme.headlineMedium),
        ),
        const SizedBox(height: 16),
        ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 24),
          itemCount: sortedDates.length,
          separatorBuilder: (context, index) => const SizedBox(height: 12),
          itemBuilder: (context, index) {
            final date = sortedDates[index];
            final dayData = history[date];
            final progress = (dayData['progress'] as num?)?.toDouble() ?? 0.0;
            final progressPercent = (progress * 100).round();

            String formattedDate = date;
            try {
              final parsedDate = DateTime.parse(date);
              final arabicDays = [
                'الإثنين',
                'الثلاثاء',
                'الأربعاء',
                'الخميس',
                'الجمعة',
                'السبت',
                'الأحد',
              ];
              final dayName = arabicDays[parsedDate.weekday - 1];
              final dd = parsedDate.day.toString().padLeft(2, '0');
              final mm = parsedDate.month.toString().padLeft(2, '0');
              final yyyy = parsedDate.year;
              formattedDate = '$dayName $dd-$mm-$yyyy';
            } catch (_) {}

            return GestureDetector(
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) =>
                        DayDetailsScreen(date: formattedDate, dayData: dayData),
                  ),
                );
              },
              child: GlassCard(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 16,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            color: Theme.of(context)
                                .colorScheme
                                .secondaryContainer
                                .withValues(alpha: 0.3),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Center(
                            child: Text(
                              '$progressPercent%',
                              style: textTheme.labelLarge?.copyWith(
                                color: Theme.of(context).colorScheme.secondary,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Text(
                          formattedDate,
                          style: textTheme.headlineSmall?.copyWith(
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                    Icon(
                      Icons.chevron_left,
                      color: Theme.of(context).colorScheme.outline,
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}

class _WeeklyStreakCard extends StatelessWidget {
  final AchievementProvider achievements;
  final ChecklistProvider checklist;

  const _WeeklyStreakCard({
    required this.achievements,
    required this.checklist,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final days = [
      'السبت',
      'الأحد',
      'الإثنين',
      'الثلاثاء',
      'الأربعاء',
      'الخميس',
      'الجمعة',
    ];
    final activeIndex = ((DateTime.now().weekday + 1) % 7) - 1;

    return GlassCard(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: Column(
        children: [
          Text(
            'إجمالي أيام الالتزام',
            style: textTheme.headlineMedium,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          SizedBox(
            height: 140,
            child: Center(
              child: Text(
                '${checklist.history.length + 1}',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontSize: 64,
                  fontWeight: FontWeight.w600,
                  color: Theme.of(context).colorScheme.primaryContainer,
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: List.generate(days.length, (index) {
              final isActive = index == activeIndex;
              return Text(
                days[index],
                style: textTheme.labelSmall?.copyWith(
                  color: isActive
                      ? Theme.of(context).colorScheme.secondary
                      : Theme.of(context).colorScheme.onSurfaceVariant,
                  fontWeight: isActive ? FontWeight.w700 : FontWeight.w400,
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}

class _CommitmentHeatmap extends StatelessWidget {
  final ChecklistProvider checklist;

  const _CommitmentHeatmap({required this.checklist});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final today = DateTime.now();
    final List<DateTime> last28Days = List.generate(28, (index) {
      return today.subtract(Duration(days: 27 - index));
    });

    final months = [
      'يناير',
      'فبراير',
      'مارس',
      'أبريل',
      'مايو',
      'يونيو',
      'يوليو',
      'أغسطس',
      'سبتمبر',
      'أكتوبر',
      'نوفمبر',
      'ديسمبر',
    ];
    final monthName = months[today.month - 1];
    Color _getHeatmapColorByIntensity(double intensity) {
      if (intensity <= 0)
        return Theme.of(context).colorScheme.surfaceContainerLowest;
      if (intensity < 0.3) return Colors.green[200]!;
      if (intensity < 0.5) return Colors.green[400]!;
      if (intensity < 0.7) return Colors.green[600]!;
      if (intensity < 0.9) return Colors.green[800]!;
      return Colors.green[900]!;
    }

    Color _getHeatmapColor(double intensity, int index) {
      // Gold highlight for today (index 27 since we use last 28 days)
      if (index == 27) return Theme.of(context).colorScheme.secondaryContainer;
      return _getHeatmapColorByIntensity(intensity);
    }

    return GlassCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  color: Theme.of(context).colorScheme.surfaceContainerHigh,
                ),
                child: Text(monthName, style: textTheme.labelSmall),
              ),
              Text('خريطة الالتزام', style: textTheme.headlineMedium),
            ],
          ),
          const SizedBox(height: 16),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
              crossAxisSpacing: 6,
              mainAxisSpacing: 6,
            ),
            itemCount: 28,
            itemBuilder: (context, index) {
              final date = last28Days[index];
              final dateStr = date.toIso8601String().substring(0, 10);
              final dayData = checklist.history[dateStr];

              double intensity = 0.0;
              if (dayData != null) {
                intensity = (dayData['progress'] as num?)?.toDouble() ?? 0.0;
              } else if (dateStr == today.toIso8601String().substring(0, 10)) {
                intensity = checklist.dailyProgress;
              }

              return GestureDetector(
                onTap: () {
                  if (dayData != null) {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) =>
                            DayDetailsScreen(date: dateStr, dayData: dayData),
                      ),
                    );
                  }
                },
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(6),
                    color: _getHeatmapColor(intensity, index),
                    border: intensity == 0
                        ? Border.all(
                            color: Theme.of(
                              context,
                            ).colorScheme.outlineVariant.withValues(alpha: 0.3),
                          )
                        : null,
                  ),
                  child: Center(
                    child: Text(
                      '${date.day}',
                      style: textTheme.labelSmall?.copyWith(
                        color: index == 27
                            ? Theme.of(context).colorScheme.onSecondaryContainer
                            : (intensity > 0.4
                                  ? Theme.of(context).colorScheme.surface
                                  : Theme.of(
                                      context,
                                    ).colorScheme.onSurfaceVariant),
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text('أقل', style: textTheme.labelSmall),
              const SizedBox(width: 8),
              ...[0.2, 0.4, 0.6, 0.8, 1.0].map((intensity) {
                return Container(
                  width: 14,
                  height: 14,
                  margin: const EdgeInsets.symmetric(horizontal: 2),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(3),
                    color: _getHeatmapColorByIntensity(intensity),
                  ),
                );
              }),
              const SizedBox(width: 8),
              Text('أكثر', style: textTheme.labelSmall),
            ],
          ),
        ],
      ),
    );
  }
}

class _PrayerLocationCard extends StatelessWidget {
  final ChecklistProvider checklist;

  const _PrayerLocationCard({required this.checklist});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final total = checklist.mosquePrayers + checklist.homePrayers;
    final mosquePercent = total > 0
        ? ((checklist.mosquePrayers / total) * 100).round()
        : 0;
    final homePercent = total > 0 ? 100 - mosquePercent : 0;

    return GlassCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          Text(
            'موقع الصلاة',
            style: textTheme.headlineMedium,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: SizedBox(
              height: 32,
              child: Row(
                children: [
                  Expanded(
                    flex: mosquePercent,
                    child: Container(
                      alignment: Alignment.center,
                      color: Theme.of(context).colorScheme.primaryContainer,
                      child: Text(
                        '$mosquePercent%',
                        style: textTheme.labelSmall?.copyWith(
                          color: Theme.of(context).colorScheme.onPrimary,
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    flex: homePercent,
                    child: Container(
                      alignment: Alignment.center,
                      color: Theme.of(context).colorScheme.inversePrimary,
                      child: Text(
                        '$homePercent%',
                        style: textTheme.labelSmall?.copyWith(
                          color: Theme.of(context).colorScheme.primary,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Theme.of(context).colorScheme.primaryContainer,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text('المسجد', style: textTheme.labelLarge),
                ],
              ),
              Row(
                children: [
                  Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Theme.of(context).colorScheme.inversePrimary,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text('المنزل', style: textTheme.labelLarge),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}
