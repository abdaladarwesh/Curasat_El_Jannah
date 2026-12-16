import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../providers/checklist_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/glass_card.dart';
import 'package:hijri/hijri_calendar.dart';
import 'athkar_screen.dart';

class ChecklistScreen extends StatefulWidget {
  const ChecklistScreen({super.key});

  @override
  State<ChecklistScreen> createState() => _ChecklistScreenState();
}

class _ChecklistScreenState extends State<ChecklistScreen> {
  final GlobalKey _prayersKey = GlobalKey();
  final GlobalKey _sunnahsKey = GlobalKey();
  final GlobalKey _athkarKey = GlobalKey();
  final GlobalKey _othersKey = GlobalKey();
  final GlobalKey _behaviorKey = GlobalKey();

  void _scrollToKey(GlobalKey key) {
    final context = key.currentContext;
    if (context != null) {
      Scrollable.ensureVisible(
        context,
        duration: const Duration(milliseconds: 800),
        curve: Curves.easeInOutCubic,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final checklist = Provider.of<ChecklistProvider>(context);
    final textTheme = Theme.of(context).textTheme;
    final today = HijriCalendar.now();
    final dateText = '${today.dayWeName}، ${today.toFormat("dd MMMM yyyy")}';

    // Handle smooth scrolling to requested sections
    if (checklist.scrollToSection != null) {
      final targetSection = checklist.scrollToSection;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;

        switch (targetSection) {
          case 'prayers':
            _scrollToKey(_prayersKey);
            break;
          case 'sunnahs':
            _scrollToKey(_sunnahsKey);
            break;
          case 'athkar':
            _scrollToKey(_athkarKey);
            break;
          case 'others':
            _scrollToKey(_othersKey);
            break;
          case 'behavior':
            _scrollToKey(_behaviorKey);
            break;
        }
        checklist.clearScrollToSection();
      });
    }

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
              key: _prayersKey,
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Text(
                'الصلوات المفروضة',
                style: textTheme.labelLarge?.copyWith(
                  color: Theme.of(context).colorScheme.secondary,
                ),
                textAlign: TextAlign.right,
              ),
            ),
            AyahContainer(
              aya:
                  "﴿ اتْلُ مَا أُوحِيَ إِلَيْكَ مِنَ الْكِتَابِ وَأَقِمِ الصَّلَاةَ ۖ إِنَّ الصَّلَاةَ تَنْهَىٰ عَنِ الْفَحْشَاءِ وَالْمُنكَرِ ۗ وَلَذِكْرُ اللَّهِ أَكْبَرُ ۗ وَاللَّهُ يَعْلَمُ مَا تَصْنَعُونَ﴾" + "\n[ العنكبوت: 45]",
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
                    // checklist.setPrayerLocation(index, PrayerLocation.mosque);
                  },
                  onLocationChanged: (loc) =>
                      checklist.setPrayerLocation(index, loc),
                ),
              );
            }),
            const SizedBox(height: 16),

            Padding(
              key: _sunnahsKey,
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
            AyahContainer(
              aya:
                  "ما مِن عَبدٍ مُسلِمٍ يُصَلِّي للَّهِ كُلَّ يَومٍ ثِنتَي عَشرةَ رَكعةً تَطَوُّعًا، غيرَ فريضةٍ، إلَّا بَنى اللهُ له بَيتًا في الجَنَّةِ" + "\nأخرجه الترمذي (414)",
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
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                        ),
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
                                  ? Theme.of(
                                      context,
                                    ).colorScheme.primaryContainer
                                  : Theme.of(context).colorScheme.outline,
                              width: 2,
                            ),
                          ),
                          child: sunnah.isCompleted
                              ? Icon(
                                  Icons.check,
                                  size: 16,
                                  color: Theme.of(
                                    context,
                                  ).colorScheme.onPrimary,
                                )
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
                          color: Theme.of(
                            context,
                          ).colorScheme.outlineVariant.withValues(alpha: 0.5),
                        ),
                    ],
                  );
                }),
              ),
            ),
            const SizedBox(height: 16),
            Padding(
              key: _athkarKey,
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
                  Row(
                    children: [
                      TextButton.icon(
                        onPressed: () {
                          final sabah = checklist.athkar[0];
                          final masaa = checklist.athkar[1];
                          int? initialTab;
                          if (!sabah.isCompleted && masaa.isCompleted) {
                            initialTab = 0;
                          } else if (sabah.isCompleted && !masaa.isCompleted) {
                            initialTab = 1;
                          }

                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => AthkarScreen(initialTab: initialTab),
                            ),
                          );
                        },
                        icon: Icon(
                          Icons.menu_book_outlined,
                          size: 18,
                          color: Theme.of(context).colorScheme.secondary,
                        ),
                        label: Text(
                          'قراءة',
                          style: textTheme.labelLarge?.copyWith(
                            color: Theme.of(context).colorScheme.secondary,
                          ),
                        ),
                        style: TextButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        'الأذكار',
                        style: textTheme.labelLarge?.copyWith(
                          color: Theme.of(context).colorScheme.secondary,
                        ),
                        textAlign: TextAlign.right,
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            AyahContainer(
              aya:
                  "﴿ الَّذِينَ آمَنُوا وَتَطْمَئِنُّ قُلُوبُهُم بِذِكْرِ اللَّهِ ۗ أَلَا بِذِكْرِ اللَّهِ تَطْمَئِنُّ الْقُلُوبُ﴾" + "\n[ الرعد: 28]",
            ),
            GlassCard(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Column(
                children: List.generate(checklist.athkar.length, (index) {
                  final athkar = checklist.athkar[index];
                  return Column(
                    children: [
                      ListTile(
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                        ),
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
                                  ? Theme.of(
                                      context,
                                    ).colorScheme.primaryContainer
                                  : Theme.of(context).colorScheme.outline,
                              width: 2,
                            ),
                          ),
                          child: athkar.isCompleted
                              ? Icon(
                                  Icons.check,
                                  size: 16,
                                  color: Theme.of(
                                    context,
                                  ).colorScheme.onPrimary,
                                )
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
                          color: Theme.of(
                            context,
                          ).colorScheme.outlineVariant.withValues(alpha: 0.5),
                        ),
                    ],
                  );
                }),
              ),
            ),
            const SizedBox(height: 16),
            Padding(
              key: _othersKey,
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
            AyahContainer(
              aya:
                  "وما يَزالُ عَبدي يَتَقَرَّبُ إليَّ بالنَّوافِلِ حتَّى أُحِبَّه" + "\n[صحيح البخاري] (8/ 105)",
            ),
            GlassCard(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Column(
                children: List.generate(checklist.others.length, (index) {
                  final other = checklist.others[index];
                  return Column(
                    children: [
                      ListTile(
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                        ),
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
                                  ? Theme.of(
                                      context,
                                    ).colorScheme.primaryContainer
                                  : Theme.of(context).colorScheme.outline,
                              width: 2,
                            ),
                          ),
                          child: other.isCompleted
                              ? Icon(
                                  Icons.check,
                                  size: 16,
                                  color: Theme.of(
                                    context,
                                  ).colorScheme.onPrimary,
                                )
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
                          color: Theme.of(
                            context,
                          ).colorScheme.outlineVariant.withValues(alpha: 0.5),
                        ),
                    ],
                  );
                }),
              ),
            ),
            const SizedBox(height: 16),
            Padding(
              key: _behaviorKey,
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
            AyahContainer(
              aya:
                  "﴿ وَوَصَّيْنَا الْإِنسَانَ بِوَالِدَيْهِ حَمَلَتْهُ أُمُّهُ وَهْنًا عَلَىٰ وَهْنٍ وَفِصَالُهُ فِي عَامَيْنِ أَنِ اشْكُرْ لِي وَلِوَالِدَيْكَ إِلَيَّ الْمَصِيرُ﴾" + "\n[ لقمان: 14]",
            ),
            GlassCard(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              child: Column(
                children: List.generate(checklist.behaviors.length, (index) {
                  final behavior = checklist.behaviors[index];
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: _BehaviorSlider(
                      key: ValueKey(behavior.name),
                      name: behavior.name,
                      value: behavior.value,
                      onChanged: (value) =>
                          checklist.setBehaviorValue(index, value),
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
                      ? Icon(
                          Icons.check,
                          size: 18,
                          color: Theme.of(context).colorScheme.onPrimary,
                        )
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
                      onTap: () => onLocationChanged(PrayerLocation.mosque),
                      child: Container(
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(20),
                          color: prayer.location == PrayerLocation.mosque
                              ? Theme.of(context).colorScheme.primaryContainer
                              : Colors.transparent,
                        ),
                        child: Text(
                          'في المسجد',
                          style: textTheme.labelLarge?.copyWith(
                            color: prayer.location == PrayerLocation.mosque
                                ? Theme.of(context).colorScheme.onPrimary
                                : Theme.of(
                                    context,
                                  ).colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: GestureDetector(
                      onTap: () => onLocationChanged(PrayerLocation.home),
                      child: Container(
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(20),
                          color: prayer.location == PrayerLocation.home
                              ? Theme.of(context).colorScheme.primaryContainer
                              : Colors.transparent,
                        ),
                        child: Text(
                          'في البيت',
                          style: textTheme.labelLarge?.copyWith(
                            color: prayer.location == PrayerLocation.home
                                ? Theme.of(context).colorScheme.onPrimary
                                : Theme.of(
                                    context,
                                  ).colorScheme.onSurfaceVariant,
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

class AyahContainer extends StatelessWidget {
  final String aya;
  const AyahContainer({super.key, required this.aya});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Text(
            aya,

            style: GoogleFonts.amiri(
              height: 2,
              color: Theme.of(context).colorScheme.secondary,
              fontSize: 20,
            ),
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}

/// Keeps the drag local to this card and reports the value once, when the
/// finger lifts. Writing the provider on every drag tick rebuilt the whole
/// checklist screen and saved six preferences per frame.
class _BehaviorSlider extends StatefulWidget {
  final String name;
  final double value;
  final ValueChanged<double> onChanged;

  const _BehaviorSlider({
    super.key,
    required this.name,
    required this.value,
    required this.onChanged,
  });

  @override
  State<_BehaviorSlider> createState() => _BehaviorSliderState();
}

class _BehaviorSliderState extends State<_BehaviorSlider> {
  late double _value = widget.value;
  bool _isDragging = false;

  @override
  void didUpdateWidget(covariant _BehaviorSlider oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Take a value that changed elsewhere, but never fight the finger.
    if (!_isDragging && widget.value != oldWidget.value) {
      _value = widget.value;
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final percent = (_value * 100).round();

    return Column(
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
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(widget.name, style: textTheme.bodyLarge),
                const Text("يستحسن السؤال على هذه النسبة"),
              ],
            ),
          ],
        ),
        const SizedBox(height: 8),
        SliderTheme(
          data: SliderThemeData(
            activeTrackColor: Theme.of(context).colorScheme.primaryContainer,
            inactiveTrackColor: Theme.of(
              context,
            ).colorScheme.surfaceContainerHighest,
            thumbColor: Theme.of(context).colorScheme.primaryContainer,
            trackHeight: 4,
            thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 8),
            overlayShape: const RoundSliderOverlayShape(overlayRadius: 16),
          ),
          child: Slider(
            value: _value.clamp(0.0, 1.0),
            onChangeStart: (_) => _isDragging = true,
            onChanged: (value) => setState(() => _value = value),
            onChangeEnd: (value) {
              _isDragging = false;
              widget.onChanged(value);
            },
          ),
        ),
      ],
    );
  }
}
