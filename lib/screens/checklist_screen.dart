import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../providers/checklist_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/glass_card.dart';
import 'package:hijri/hijri_calendar.dart';

class ChecklistScreen extends StatelessWidget {
  const ChecklistScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final checklist = Provider.of<ChecklistProvider>(context);
    final textTheme = Theme.of(context).textTheme;
    final today = HijriCalendar.now();
    final dateText = '${today.dayWeName}، ${today.toFormat("dd MMMM yyyy")}';

    return Directionality(
      textDirection: TextDirection.rtl,
      child: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 100),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 16),
            Text(
              'جدول العبادات اليومي',
              style: textTheme.headlineLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              dateText,
              style: textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Text(
                'الصلوات المفروضة',
                style: textTheme.labelLarge?.copyWith(
                  color: Theme.of(context).colorScheme.secondary,
                ),
                textAlign: TextAlign.right,
              ),
            ),
            const SizedBox(height: 12),
            ...List.generate(checklist.prayers.length, (index) {
              final prayer = checklist.prayers[index];
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _PrayerCard(
                  prayer: prayer,
                  onToggle: () {
                    checklist.togglePrayer(index);
                    checklist.setPrayerLocation(index, PrayerLocation.mosque);
                  },
                  onLocationChanged: (loc) =>
                      checklist.setPrayerLocation(index, loc),
                ),
              );
            }),
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  GestureDetector(
                    onTap: () => checklist.markAllSunnahs(
                      checklist.sunnahs.any((s) => !s.isCompleted),
                    ),
                    child: Text(
                      checklist.sunnahs.every((s) => s.isCompleted)
                          ? 'إلغاء الكل'
                          : 'تحديد الكل',
                      style: textTheme.labelSmall?.copyWith(
                        color: Theme.of(context).colorScheme.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  Text(
                    'السنن الرواتب',
                    style: textTheme.labelLarge?.copyWith(
                      color: Theme.of(context).colorScheme.secondary,
                    ),
                    textAlign: TextAlign.right,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            GlassCard(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Column(
                children: List.generate(checklist.sunnahs.length, (index) {
                  final sunnah = checklist.sunnahs[index];
                  return Column(
                    children: [
                      ListTile(
                        contentPadding:
                            const EdgeInsets.symmetric(horizontal: 16),
                        onTap: () => checklist.toggleSunnah(index),
                        trailing: Container(
                          width: 24,
                          height: 24,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: sunnah.isCompleted
                                ? Theme.of(context).colorScheme.primaryContainer
                                : Colors.transparent,
                            border: Border.all(
                              color: sunnah.isCompleted
                                  ? Theme.of(context).colorScheme.primaryContainer
                                  : Theme.of(context).colorScheme.outline,
                              width: 2,
                            ),
                          ),
                          child: sunnah.isCompleted
                              ?  Icon(Icons.check,
                                  size: 16, color: Theme.of(context).colorScheme.onPrimary)
                              : null,
                        ),
                        title: Text(
                          sunnah.name,
                          style: textTheme.bodyLarge?.copyWith(
                            color: sunnah.isCompleted
                                ? Theme.of(context).colorScheme.onSurfaceVariant
                                : Theme.of(context).colorScheme.onSurface,
                            decoration: sunnah.isCompleted
                                ? TextDecoration.lineThrough
                                : null,
                          ),
                          textAlign: TextAlign.right,
                        ),
                      ),
                      if (index < checklist.sunnahs.length - 1)
                        Divider(
                          height: 1,
                          indent: 16,
                          endIndent: 16,
                          color: Theme.of(context).colorScheme.outlineVariant
                              .withValues(alpha: 0.5),
                        ),
                    ],
                  );
                }),
              ),
            ),
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  GestureDetector(
                    onTap: () => checklist.markAllAthkar(
                      checklist.athkar.any((s) => !s.isCompleted),
                    ),
                    child: Text(
                      checklist.athkar.every((s) => s.isCompleted)
                          ? 'إلغاء الكل'
                          : 'تحديد الكل',
                      style: textTheme.labelSmall?.copyWith(
                        color: Theme.of(context).colorScheme.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  Text(
                    'الأذكار',
                    style: textTheme.labelLarge?.copyWith(
                      color: Theme.of(context).colorScheme.secondary,
                    ),
                    textAlign: TextAlign.right,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            GlassCard(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Column(
                children: List.generate(checklist.athkar.length, (index) {
                  final athkar = checklist.athkar[index];
                  return Column(
                    children: [
                      ListTile(
                        contentPadding:
                            const EdgeInsets.symmetric(horizontal: 16),
                        onTap: () => checklist.toggleAthkar(index),
                        trailing: Container(
                          width: 24,
                          height: 24,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: athkar.isCompleted
                                ? Theme.of(context).colorScheme.primaryContainer
                                : Colors.transparent,
                            border: Border.all(
                              color: athkar.isCompleted
                                  ? Theme.of(context).colorScheme.primaryContainer
                                  : Theme.of(context).colorScheme.outline,
                              width: 2,
                            ),
                          ),
                          child: athkar.isCompleted
                              ?  Icon(Icons.check,
                                  size: 16, color: Theme.of(context).colorScheme.onPrimary)
                              : null,
                        ),
                        title: Text(
                          athkar.name,
                          style: textTheme.bodyLarge?.copyWith(
                            color: athkar.isCompleted
                                ? Theme.of(context).colorScheme.onSurfaceVariant
                                : Theme.of(context).colorScheme.onSurface,
                            decoration: athkar.isCompleted
                                ? TextDecoration.lineThrough
                                : null,
                          ),
                          textAlign: TextAlign.right,
                        ),
                      ),
                      if (index < checklist.athkar.length - 1)
                        Divider(
                          height: 1,
                          indent: 16,
                          endIndent: 16,
                          color: Theme.of(context).colorScheme.outlineVariant
                              .withValues(alpha: 0.5),
                        ),
                    ],
                  );
                }),
              ),
            ),
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  GestureDetector(
                    onTap: () => checklist.markAllOthers(
                      checklist.others.any((o) => !o.isCompleted),
                    ),
                    child: Text(
                      checklist.others.every((o) => o.isCompleted)
                          ? 'إلغاء الكل'
                          : 'تحديد الكل',
                      style: textTheme.labelSmall?.copyWith(
                        color: Theme.of(context).colorScheme.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  Text(
                    'نوافل وعبادات أخرى',
                    style: textTheme.labelLarge?.copyWith(
                      color: Theme.of(context).colorScheme.secondary,
                    ),
                    textAlign: TextAlign.right,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            GlassCard(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Column(
                children: List.generate(checklist.others.length, (index) {
                  final other = checklist.others[index];
                  return Column(
                    children: [
                      ListTile(
                        contentPadding:
                            const EdgeInsets.symmetric(horizontal: 16),
                        onTap: () => checklist.toggleOther(index),
                        trailing: Container(
                          width: 24,
                          height: 24,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: other.isCompleted
                                ? Theme.of(context).colorScheme.primaryContainer
                                : Colors.transparent,
                            border: Border.all(
                              color: other.isCompleted
                                  ? Theme.of(context).colorScheme.primaryContainer
                                  : Theme.of(context).colorScheme.outline,
                              width: 2,
                            ),
                          ),
                          child: other.isCompleted
                              ?  Icon(Icons.check,
                                  size: 16, color: Theme.of(context).colorScheme.onPrimary)
                              : null,
                        ),
                        title: Text(
                          other.name,
                          style: textTheme.bodyLarge?.copyWith(
                            color: other.isCompleted
                                ? Theme.of(context).colorScheme.onSurfaceVariant
                                : Theme.of(context).colorScheme.onSurface,
                            decoration: other.isCompleted
                                ? TextDecoration.lineThrough
                                : null,
                          ),
                          textAlign: TextAlign.right,
                        ),
                      ),
                      if (index < checklist.others.length - 1)
                        Divider(
                          height: 1,
                          indent: 16,
                          endIndent: 16,
                          color: Theme.of(context).colorScheme.outlineVariant
                              .withValues(alpha: 0.5),
                        ),
                    ],
                  );
                }),
              ),
            ),
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Text(
                'السلوك والأخلاق',
                style: textTheme.labelLarge?.copyWith(
                  color: Theme.of(context).colorScheme.secondary,
                ),
                textAlign: TextAlign.right,
              ),
            ),
            const SizedBox(height: 12),
            GlassCard(
              padding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              child: Column(
                children: List.generate(checklist.behaviors.length, (index) {
                  final behavior = checklist.behaviors[index];
                  final percent = (behavior.value * 100).round();
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              '٪$percent',
                              style: textTheme.labelLarge?.copyWith(
                                color: Theme.of(context).colorScheme.secondary,
                              ),
                            ),
                            Text(behavior.name, style: textTheme.bodyLarge),
                          ],
                        ),
                        const SizedBox(height: 8),
                        SliderTheme(
                          data: SliderThemeData(
                            activeTrackColor: Theme.of(context).colorScheme.primaryContainer,
                            inactiveTrackColor:
                                Theme.of(context).colorScheme.surfaceContainerHighest,
                            thumbColor: Theme.of(context).colorScheme.primaryContainer,
                            trackHeight: 4,
                            thumbShape: const RoundSliderThumbShape(
                              enabledThumbRadius: 8,
                            ),
                            overlayShape: const RoundSliderOverlayShape(
                              overlayRadius: 16,
                            ),
                          ),
                          child: Slider(
                            value: behavior.value,
                            onChanged: (v) =>
                                checklist.setBehaviorValue(index, v),
                          ),
                        ),
                      ],
                    ),
                  );
                }),
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}

class _PrayerCard extends StatelessWidget {
  final PrayerEntry prayer;
  final VoidCallback onToggle;
  final ValueChanged<PrayerLocation> onLocationChanged;

  const _PrayerCard({
    required this.prayer,
    required this.onToggle,
    required this.onLocationChanged,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return GlassCard(
      padding: const EdgeInsets.all(16),
      borderRadius: 20,
      child: Column(
        children: [
          Row(
            children: [
              if (prayer.streak > 0)
                Row(
                  children: [
                    Icon(
                      Icons.local_fire_department,
                      size: 16,
                      color: Theme.of(context).colorScheme.secondary,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '${prayer.streak} يوم',
                      style: textTheme.labelSmall?.copyWith(
                        color: Theme.of(context).colorScheme.secondary,
                      ),
                    ),
                  ],
                ),
              const Spacer(),
              Text(
                prayer.name,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                  color: Theme.of(context).colorScheme.onSurface,
                ),
              ),
              const SizedBox(width: 12),
              GestureDetector(
                onTap: onToggle,
                child: Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: prayer.isCompleted
                        ? Theme.of(context).colorScheme.primaryContainer
                        : Colors.transparent,
                    border: Border.all(
                      color: prayer.isCompleted
                          ? Theme.of(context).colorScheme.primaryContainer
                          : Theme.of(context).colorScheme.outline,
                      width: 2,
                    ),
                  ),
                  child: prayer.isCompleted
                      ?  Icon(Icons.check,
                          size: 18, color: Theme.of(context).colorScheme.onPrimary)
                      : null,
                ),
              ),
            ],
          ),
          if (prayer.isCompleted) ...[
            const SizedBox(height: 12),
            Container(
              height: 40,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                color: Theme.of(context).colorScheme.surfaceContainerHigh,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () =>
                          onLocationChanged(PrayerLocation.mosque),
                      child: Container(
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(20),
                          color:
                              prayer.location == PrayerLocation.mosque
                                  ? Theme.of(context).colorScheme.primaryContainer
                                  : Colors.transparent,
                        ),
                        child: Text(
                          'في المسجد',
                          style: textTheme.labelLarge?.copyWith(
                            color:
                                prayer.location == PrayerLocation.mosque
                                    ? Theme.of(context).colorScheme.onPrimary
                                    : Theme.of(context).colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: GestureDetector(
                      onTap: () =>
                          onLocationChanged(PrayerLocation.home),
                      child: Container(
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(20),
                          color:
                              prayer.location == PrayerLocation.home
                                  ? Theme.of(context).colorScheme.primaryContainer
                                  : Colors.transparent,
                        ),
                        child: Text(
                          'في البيت',
                          style: textTheme.labelLarge?.copyWith(
                            color:
                                prayer.location == PrayerLocation.home
                                    ? Theme.of(context).colorScheme.onPrimary
                                    : Theme.of(context).colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
