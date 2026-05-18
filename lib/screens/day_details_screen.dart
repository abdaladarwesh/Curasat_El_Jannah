import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:percent_indicator/circular_percent_indicator.dart';
import '../providers/checklist_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/glass_card.dart';

class DayDetailsScreen extends StatelessWidget {
  final String date;
  final Map<String, dynamic> dayData;

  const DayDetailsScreen({
    super.key,
    required this.date,
    required this.dayData,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    final double progress = (dayData['progress'] as num?)?.toDouble() ?? 0.0;
    final int progressPercent = (progress * 100).round();

    final List<dynamic> prayers = dayData['prayers'] ?? [];
    final List<dynamic> sunnahs = dayData['sunnahs'] ?? [];
    final List<dynamic> athkar = dayData['athkar'] ?? [];
    final List<dynamic> behaviors = dayData['behaviors'] ?? [];

    int salawatInMasjid = 0;
    int completedPrayers = 0;
    for (var p in prayers) {
      if (p['isCompleted'] == true) {
        completedPrayers++;
        if (p['location'] == PrayerLocation.mosque.index) {
          salawatInMasjid++;
        }
      }
    }

    int completedSunnahs = 0;
    for (var s in sunnahs) {
      if (s['isCompleted'] == true) {
        completedSunnahs++;
      }
    }

    double berWaldenValue = 0.0;
    for (var b in behaviors) {
      if (b['name'] == 'بر الوالدين') {
        berWaldenValue = (b['value'] as num?)?.toDouble() ?? 0.0;
      }
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(
          date,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.w600,
            color: Theme.of(context).colorScheme.onSurface,
          ),
        ),
        centerTitle: true,
      ),
      body: Directionality(
        textDirection: TextDirection.rtl,
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(vertical: 24),
          child: Column(
            children: [
              CircularPercentIndicator(
                radius: 100,
                lineWidth: 14,
                percent: progress.clamp(0.0, 1.0),
                center: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'إنجازك',
                      style: textTheme.labelSmall?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                    Text(
                      '$progressPercent%',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontSize: 40,
                        fontWeight: FontWeight.w600,
                        color: Theme.of(context).colorScheme.onSurface,
                      ),
                    ),
                  ],
                ),
                progressColor: Theme.of(context).colorScheme.secondary,
                backgroundColor: Theme.of(
                  context,
                ).colorScheme.primaryContainer.withValues(alpha: 0.1),
                circularStrokeCap: CircularStrokeCap.round,
                animation: true,
                animationDuration: 800,
              ),
              const SizedBox(height: 24),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Row(
                  children: [
                    _CommitmentStat(
                      icon: Icons.local_fire_department_outlined,
                      value: '$salawatInMasjid / ${prayers.length}',
                      label: 'صلوات في المسجد',
                    ),
                    _CommitmentStat(
                      icon: Icons.menu_book_outlined,
                      value: '$completedSunnahs / ${sunnahs.length}',
                      label: 'ألسنن الرواتب',
                    ),
                    _CommitmentStat(
                      icon: Icons.volunteer_activism_outlined,
                      value: '${((berWaldenValue / 1) * 100).round()} %',
                      label: 'بر الوالدين',
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              _SectionCard(
                title: 'الصلوات',
                icon: Icons.mosque_outlined,
                children: prayers
                    .map((p) => _PrayerItem(prayer: p as Map<String, dynamic>))
                    .toList(),
              ),
              _SectionCard(
                title: 'السنن الرواتب',
                icon: Icons.menu_book_outlined,
                children: sunnahs
                    .map((s) => _CheckItem(item: s as Map<String, dynamic>))
                    .toList(),
              ),
              _SectionCard(
                title: 'الأذكار',
                icon: Icons.spa_outlined,
                children: athkar
                    .map((a) => _CheckItem(item: a as Map<String, dynamic>))
                    .toList(),
              ),
              if ((dayData['additionalWorships'] as List<dynamic>? ?? [])
                  .isNotEmpty)
                _SectionCard(
                  title: 'عبادات أخرى',
                  icon: Icons.star_outline,
                  children:
                      (dayData['additionalWorships'] as List<dynamic>? ?? [])
                          .map(
                            (w) => _CheckItem(item: w as Map<String, dynamic>),
                          )
                          .toList(),
                ),
              _SectionCard(
                title: 'السلوك',
                icon: Icons.favorite_outline,
                children: behaviors
                    .map((b) => _BehaviorItem(item: b as Map<String, dynamic>))
                    .toList(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CommitmentStat extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;

  const _CommitmentStat({
    required this.icon,
    required this.value,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Expanded(
      child: GlassCard(
        margin: const EdgeInsets.symmetric(horizontal: 4),
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
        borderRadius: 20,
        child: Column(
          children: [
            Icon(
              icon,
              size: 28,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
            const SizedBox(height: 8),
            Text(
              value,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontSize: 24,
                fontWeight: FontWeight.w600,
                color: Theme.of(context).colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: textTheme.labelSmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final List<Widget> children;

  const _SectionCard({
    required this.title,
    required this.icon,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
      child: GlassCard(
        padding: const EdgeInsets.all(20),
        borderRadius: 20,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Theme.of(
                      context,
                    ).colorScheme.secondaryContainer.withValues(alpha: 0.3),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    icon,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  title,
                  style: textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            ...children,
          ],
        ),
      ),
    );
  }
}

class _PrayerItem extends StatelessWidget {
  final Map<String, dynamic> prayer;

  const _PrayerItem({required this.prayer});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final bool isCompleted = prayer['isCompleted'] == true;
    final int locationIndex = prayer['location'] ?? 0;
    String locationText = locationIndex == PrayerLocation.mosque.index
        ? 'في المسجد'
        : 'في المنزل';
    if (!isCompleted) locationText = 'لم تصلّ';

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(prayer['name'] ?? '', style: textTheme.bodyMedium),
          Row(
            children: [
              Text(
                locationText,
                style: textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(width: 8),
              Icon(
                !isCompleted
                    ? Icons.cancel
                    : (locationIndex == PrayerLocation.mosque.index
                          ? Icons.check_circle
                          : Icons.error),
                color: !isCompleted
                    ? Colors.red[400]
                    : (locationIndex == PrayerLocation.mosque.index
                          ? Colors.green[400]
                          : Colors.yellow[700]),
                size: 20,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _CheckItem extends StatelessWidget {
  final Map<String, dynamic> item;

  const _CheckItem({required this.item});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final bool isCompleted = item['isCompleted'] == true;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(item['name'] ?? '', style: textTheme.bodyMedium),
          Icon(
            isCompleted ? Icons.check_circle : Icons.cancel,
            color: isCompleted ? Colors.green[400] : Colors.red[400],
            size: 20,
          ),
        ],
      ),
    );
  }
}

class _BehaviorItem extends StatelessWidget {
  final Map<String, dynamic> item;

  const _BehaviorItem({required this.item});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final double value = (item['value'] as num?)?.toDouble() ?? 0.0;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(item['name'] ?? '', style: textTheme.bodyMedium),
          Text(
            '${(value * 100).round()}%',
            style: textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: Theme.of(context).colorScheme.secondary,
            ),
          ),
        ],
      ),
    );
  }
}
