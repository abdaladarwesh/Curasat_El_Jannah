import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../providers/achievement_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/glass_card.dart';

class AchievementsScreen extends StatelessWidget {
  const AchievementsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final achievements = Provider.of<AchievementProvider>(context);
    final textTheme = Theme.of(context).textTheme;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 100),
        child: Column(
          children: [
            const SizedBox(height: 16),
            Text(
              'الإنجازات',
              style: textTheme.headlineLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'تتبع مسيرتك وإنجازاتك اليومية',
              style: textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            _StreakBanner(streak: achievements.currentStreak),
            const SizedBox(height: 28),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Align(
                alignment: Alignment.centerRight,
                child: Text(
                  'الأوسمة المكتسبة',
                  style: textTheme.headlineMedium,
                ),
              ),
            ),
            const SizedBox(height: 16),
            _BadgesGrid(
              badges: achievements.unlockedAchievements,
              isUnlocked: true,
            ),
            const SizedBox(height: 28),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Align(
                    alignment: Alignment.centerRight,
                    child: Text(
                      'في انتظار الاكتشاف',
                      style: textTheme.headlineMedium,
                    ),
                  ),
                  const Divider(height: 24),
                ],
              ),
            ),
            _BadgesGrid(
              badges: achievements.lockedAchievements,
              isUnlocked: false,
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}

class _StreakBanner extends StatelessWidget {
  final int streak;

  const _StreakBanner({required this.streak});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return GlassCard(
      padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 20),
      borderRadius: 24,
      child: Column(
        children: [
          Icon(
            Icons.local_fire_department,
            size: 40,
            color: Theme.of(context).colorScheme.secondary,
          ),
          const SizedBox(height: 8),
          Text(
            '$streak',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              fontSize: 40,
              fontWeight: FontWeight.w600,
              color: Theme.of(context).colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'أنت على مسار رائع لمدة $streak يوم!',
            style: textTheme.bodyMedium?.copyWith(
              color: Theme.of(context).colorScheme.secondary,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class _BadgesGrid extends StatelessWidget {
  final List<Achievement> badges;
  final bool isUnlocked;

  const _BadgesGrid({required this.badges, required this.isUnlocked});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Wrap(
        spacing: 12,
        runSpacing: 12,
        alignment: WrapAlignment.center,
        children: badges.map((badge) {
          return SizedBox(
            width: (MediaQuery.of(context).size.width - 72) / 2,
            child: GlassCard(
              margin: EdgeInsets.zero,
              padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 12),
              borderRadius: 20,
              child: Column(
                children: [
                  Container(
                    width: 64,
                    height: 64,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: isUnlocked
                          ? Theme.of(context).colorScheme.surfaceContainer
                          : Theme.of(
                              context,
                            ).colorScheme.surfaceContainerHighest,
                      boxShadow: isUnlocked
                          ? [
                              BoxShadow(
                                color: Theme.of(context)
                                    .colorScheme
                                    .secondaryContainer
                                    .withValues(alpha: 0.4),
                                blurRadius: 12,
                              ),
                            ]
                          : null,
                    ),
                    child: Icon(
                      badge.icon,
                      size: 28,
                      color: isUnlocked
                          ? Theme.of(context).colorScheme.secondary
                          : Theme.of(context).colorScheme.outline,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    badge.nameAr,
                    style: textTheme.labelLarge?.copyWith(
                      color: isUnlocked
                          ? Theme.of(context).colorScheme.onSurface
                          : Theme.of(context).colorScheme.outline,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    badge.nameEn,
                    style: textTheme.labelSmall?.copyWith(
                      color: isUnlocked
                          ? Theme.of(context).colorScheme.onSurfaceVariant
                          : Theme.of(context).colorScheme.outlineVariant,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}
