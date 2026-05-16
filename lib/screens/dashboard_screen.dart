import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:percent_indicator/circular_percent_indicator.dart';
import 'package:provider/provider.dart';
import '../providers/checklist_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/glass_card.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});




  @override
  Widget build(BuildContext context) {
    final checklist = Provider.of<ChecklistProvider>(context);
    final textTheme = Theme.of(context).textTheme;

    final randomQuranicQuote = [
      '﴿ قَدْ أَفْلَحَ مَن زَكَّاهَا﴾',
      '﴿ مِّنَ الْمُؤْمِنِينَ رِجَالٌ صَدَقُوا مَا عَاهَدُوا اللَّهَ عَلَيْهِ ۖ فَمِنْهُم مَّن قَضَىٰ نَحْبَهُ وَمِنْهُم مَّن يَنتَظِرُ ۖ وَمَا بَدَّلُوا تَبْدِيلًا﴾'
    ][Random().nextInt(2)];

    final salawatInMasjid = checklist.prayers.where((p) => p.location == PrayerLocation.mosque).length;

    final progress = checklist.dailyProgress;
    final progressPercent = (progress * 100).round();

    String athkarText() {
      final sabah = checklist.athkar[0]; // اذكار الصباح
      final masaa = checklist.athkar[1]; // اذكار المساء

      if (!sabah.isCompleted && !masaa.isCompleted) {
        return "ينقصك اذكار الصباح واذكار المساء";
      }
      if (!sabah.isCompleted && masaa.isCompleted) {
        return "ينقصك اذكار الصباح";
      }
      if (sabah.isCompleted && !masaa.isCompleted) {
        return "ينقصك اذكار المساء";
      }
      return "أتممت الأذكار ";
    }

    String barAlWalidaynText() {
      final value = checklist.behaviors
          .firstWhere((b) => b.name == 'بر الوالدين')
          .value;

      if (value >= 0.8) {
        return "ممتاز! أنت بار بوالديك 🌟";
      }
      if (value >= 0.5) {
        return "لا بأس، لكن يمكنك الاهتمام أكثر بوالديك";
      }
      return "تحتاج إلى الاهتمام أكثر ببر الوالديك ⚠️";
    }



    return Directionality(
      textDirection: TextDirection.rtl,
      child: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 100),
        child: Column(
          children: [
            const SizedBox(height: 16),
            Text(
              'لوحة التحكم',
              style: textTheme.headlineLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              randomQuranicQuote,
              style: textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
                fontStyle: FontStyle.italic,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),
            CircularPercentIndicator(
              radius: 100,
              lineWidth: 14,
              percent: progress.clamp(0.0, 1.0),
              center: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'إنجازك اليوم',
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
              backgroundColor:
                  Theme.of(context).colorScheme.primaryContainer.withValues(alpha: 0.1),
              circularStrokeCap: CircularStrokeCap.round,
              animation: true,
              animationDuration: 800,
            ),
            const SizedBox(height: 24),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Align(
                alignment: Alignment.centerRight,
                child: Text(
                  'التزامك',
                  style: textTheme.labelLarge?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Row(
                children: [
                  _CommitmentStat(
                    icon: Icons.local_fire_department_outlined,
                    value: '$salawatInMasjid / ${checklist.prayers.length}',
                    label: 'صلوات في المسجد',
                  ),
                  _CommitmentStat(
                    icon: Icons.menu_book_outlined,
                    value: '${checklist.completedSunnahs} / ${checklist.sunnahs.length}',
                    label: 'ألسنن الرواتب',
                  ),
                  _CommitmentStat(
                    icon: Icons.volunteer_activism_outlined,
                    value: '${((checklist.berWalden / 1) * 100).round()} %',
                    label: 'بر الوالدين',
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            _DashboardInfoCard(
              icon: Icons.mosque_outlined,
              iconBgColor: Theme.of(context).colorScheme.surfaceContainer,
              title: 'الصلوات',
              subtitle:
                  '${checklist.completedPrayers}/${checklist.prayers.length} اكتملت اليوم',
            ),
            const SizedBox(height: 12),
            _DashboardInfoCard(
              icon: Icons.spa_outlined,
              iconBgColor:
                  Theme.of(context).colorScheme.secondaryContainer.withValues(alpha: 0.3),
              title: 'الأذكار',
              subtitle: athkarText()
            ),
            const SizedBox(height: 12),
            _DashboardInfoCard(
              icon: Icons.favorite_outline,
              iconBgColor:
                  Theme.of(context).colorScheme.secondaryContainer.withValues(alpha: 0.3),
              title: 'السلوك',
              subtitle: barAlWalidaynText(),
            ),
            const SizedBox(height: 24),
          ],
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
            Icon(icon, size: 28, color: Theme.of(context).colorScheme.onSurfaceVariant),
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

class _DashboardInfoCard extends StatelessWidget {
  final IconData icon;
  final Color iconBgColor;
  final String title;
  final String subtitle;

  const _DashboardInfoCard({
    required this.icon,
    required this.iconBgColor,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return GlassCard(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
      borderRadius: 20,
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: iconBgColor,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, color: Theme.of(context).colorScheme.onSurfaceVariant, size: 24),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: textTheme.headlineMedium?.copyWith(fontSize: 18)),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
          Icon(
            Icons.chevron_right,
            color: Theme.of(context).colorScheme.outline,
            size: 24,
          ),
        ],
      ),
    );
  }
}
