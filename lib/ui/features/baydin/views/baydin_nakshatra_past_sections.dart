import 'package:flutter/material.dart';

import 'package:myanmar_daily_app/domain/models/baydin_forecast.dart';
import 'package:myanmar_daily_app/domain/models/baydin_reading.dart';
import 'package:myanmar_daily_app/domain/models/myanmar_nakshatra.dart';
import 'package:myanmar_daily_app/domain/use_cases/baydin_forecast_engine.dart';
import 'package:myanmar_daily_app/ui/core/theme/app_theme.dart';

Color _pastEnergyColor(DayEnergyLevel level) {
  return switch (level) {
    DayEnergyLevel.lucky => const Color(0xFF4ADE80),
    DayEnergyLevel.balanced => const Color(0xFFFACC15),
    DayEnergyLevel.caution => const Color(0xFFF87171),
  };
}

Color _pastEnergyBg(DayEnergyLevel level) {
  return switch (level) {
    DayEnergyLevel.lucky => const Color(0xFF142818),
    DayEnergyLevel.balanced => const Color(0xFF26200D),
    DayEnergyLevel.caution => const Color(0xFF2B1416),
  };
}

/// Instant live preview banner right under the Birth Date picker showing
/// the user's calculated 3-Class Myanmar Nakhat (`နတ်/လူ/ဘီလူး`) + 27 Lunar Mansion.
class BirthNakshatraPreviewStrip extends StatelessWidget {
  const BirthNakshatraPreviewStrip({
    super.key,
    required this.profile,
  });

  final MyanmarNakshatraProfile profile;

  @override
  Widget build(BuildContext context) {
    final accent = Color(profile.birthNakhat.accentHex);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFF11161C),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: accent.withValues(alpha: 0.55)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(7),
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(Icons.nights_stay_rounded, color: accent, size: 18),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'မွေးနက္ခတ် • ${profile.birthNakhat.titleMm} (${profile.lunarNakshatra.nameMm})',
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w800,
                    color: accent,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${profile.rashiMm} • ပါဒ် (${BaydinForecastEngine.toMyanmarDigits(profile.pada)}) • ${profile.formulaProofMm}',
                  style: const TextStyle(
                    fontSize: 11,
                    height: 1.35,
                    color: AppTheme.gray200,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Comprehensive Birth Nakshatra Card combining Myanmar 3-Class Nakhat (`နတ်/လူ/ဘီလူး`),
/// Astronomical 27 Lunar Mansions (`၂၇ နက္ခတ်`), Rashi, Pada, and Today's Tara Bala.
class BirthNakshatraDetailCard extends StatelessWidget {
  const BirthNakshatraDetailCard({
    super.key,
    required this.profile,
  });

  final MyanmarNakshatraProfile profile;

  @override
  Widget build(BuildContext context) {
    final nakhat = profile.birthNakhat;
    final lunar = profile.lunarNakshatra;
    final accent = Color(nakhat.accentHex);
    final tara = profile.todayTaraBala;
    final taraColor = tara.isCaution
        ? const Color(0xFFF87171)
        : (tara.isFavorable ? const Color(0xFF4ADE80) : const Color(0xFFFACC15));

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Color.lerp(const Color(0xFF12161E), accent, 0.16)!,
            const Color(0xFF111419),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: accent.withValues(alpha: 0.7), width: 1.4),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.auto_awesome_rounded, color: accent, size: 20),
              const SizedBox(width: 8),
              const Expanded(
                child: Text(
                  'မွေးဖွားနက္ခတ် အသေးစိတ်တွက်ချက်မှု (၃ နက္ခတ် + ၂၇ နက္ခတ်)',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w900,
                    color: AppTheme.white100,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Dual highlight tiles: 3-Class Nakhat + 27 Lunar Mansion
          Row(
            children: [
              Expanded(
                child: _NakshatraInfoBox(
                  badge: 'မြန်မာ ၃ နက္ခတ်',
                  title: nakhat.titleMm,
                  subtitle: nakhat.subtitleMm,
                  accent: accent,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _NakshatraInfoBox(
                  badge:
                      'နက္ခတ် (${BaydinForecastEngine.toMyanmarDigits(lunar.number)}/၂၇)',
                  title: lunar.nameMm,
                  subtitle:
                      'ပါဒ် ${BaydinForecastEngine.toMyanmarDigits(profile.pada)} • ${lunar.rulingPlanetMm}',
                  accent: const Color(0xFFFACC15),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // Formula proof + astronomical metadata chips
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
              color: const Color(0xFF141820),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFF283140)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'တွက်နည်း: ${profile.formulaProofMm}',
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w800,
                    color: accent,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'မွေးရာသီ: ${profile.rashiMm}  •  ဂိုဏ်း: ${lunar.ganaMm}  •  သင်္ကေတ: ${lunar.symbolMm} (${lunar.sanskritName} ${profile.siderealMoonDeg}°)',
                  style: const TextStyle(
                    fontSize: 11.5,
                    height: 1.4,
                    color: AppTheme.gray200,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          _NakshatraLine(
            title: '${nakhat.titleMm} ပင်ကိုယ်စရိုက်',
            body: nakhat.traitsMm,
            color: accent,
          ),
          _NakshatraLine(
            title: '${lunar.nameMm} (${lunar.sanskritName}) ထူးခြားချက်နှင့် အကျိုးပေးလုပ်ငန်း',
            body: '${lunar.traitMm}\nအကျိုးပေးကဏ္ဍ: ${lunar.careerHintMm}',
            color: const Color(0xFFFACC15),
          ),
          _NakshatraLine(
            title: 'အိမ်ထောင်ဘက် နက္ခတ်တွဲဖက်မှု (တစ်ကိုနတ် • နှစ်မှာလူ • သုံးမူဘီလူး)',
            body: nakhat.marriageHarmonyMm,
            color: const Color(0xFF4ADE80),
          ),
          _NakshatraLine(
            title: 'နက္ခတ်အရ ဆင်ခြင်သတိပြုရန်',
            body: '${nakhat.cautionMm} ${lunar.cautionMm}',
            color: const Color(0xFFFCA5A5),
          ),

          // Today's Moon Transit & Tara Bala box
          Container(
            margin: const EdgeInsets.only(top: 6),
            padding: const EdgeInsets.all(11),
            decoration: BoxDecoration(
              color: taraColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: taraColor.withValues(alpha: 0.5)),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.track_changes_rounded, size: 18, color: taraColor),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'ယနေ့ စန္ဒြားနက္ခတ်: ${profile.todayTransitNakshatra.nameMm} → ${tara.labelMm}',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          color: taraColor,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        tara.futureHintMm,
                        style: const TextStyle(
                          fontSize: 11.5,
                          height: 1.4,
                          color: AppTheme.white100,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _NakshatraInfoBox extends StatelessWidget {
  const _NakshatraInfoBox({
    required this.badge,
    required this.title,
    required this.subtitle,
    required this.accent,
  });

  final String badge;
  final String title;
  final String subtitle;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(11),
      decoration: BoxDecoration(
        color: const Color(0xFF141820),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: accent.withValues(alpha: 0.45)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            badge,
            style: TextStyle(
              fontSize: 10.5,
              fontWeight: FontWeight.w800,
              color: accent,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            title,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w900,
              color: AppTheme.white100,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            subtitle,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 11,
              height: 1.3,
              color: AppTheme.gray200,
            ),
          ),
        ],
      ),
    );
  }
}

class _NakshatraLine extends StatelessWidget {
  const _NakshatraLine({
    required this.title,
    required this.body,
    required this.color,
  });

  final String title;
  final String body;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            body,
            style: const TextStyle(
              fontSize: 12.5,
              height: 1.45,
              color: AppTheme.white100,
            ),
          ),
        ],
      ),
    );
  }
}

/// Complete 4th Period View: Past 7-Day Retrospective ("ပြီးခဲ့တဲ့အပတ် ဘာဖြစ်ခဲ့နိုင်လဲ")
/// + Interactive Self-Check + Cause-to-Future Outlook ("ရှေ့ဆက် ဘာဖြစ်နိုင်လဲ").
class PastWeekForecastView extends StatelessWidget {
  const PastWeekForecastView({
    super.key,
    required this.reading,
    required this.forecast,
    required this.pastWeeksBack,
    required this.accuracyVote,
    required this.onShiftPastWeek,
    required this.onResetPastWeek,
    required this.onSelectAccuracyVote,
    required this.onOpenUpcomingWeek,
    required this.onAddFlowerToMarket,
  });

  final BaydinReading reading;
  final PastWeekBaydinForecast forecast;
  final int pastWeeksBack;
  final String? accuracyVote;
  final ValueChanged<int> onShiftPastWeek;
  final VoidCallback onResetPastWeek;
  final ValueChanged<String> onSelectAccuracyVote;
  final VoidCallback onOpenUpcomingWeek;
  final Future<void> Function(BaydinReading) onAddFlowerToMarket;

  @override
  Widget build(BuildContext context) {
    final nakhat = reading.nakshatraProfile.birthNakhat;
    final lunar = reading.nakshatraProfile.lunarNakshatra;
    final weekLabel = pastWeeksBack == 1
        ? 'ပြီးခဲ့သော ၇ ရက်'
        : 'လွန်ခဲ့သော ${BaydinForecastEngine.toMyanmarDigits(pastWeeksBack)} ပတ်';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // 1. Past-Week Navigation Header (step further back up to 8 weeks)
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: const Color(0xFF141821),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: const Color(0xFF38BDF8).withValues(alpha: 0.55),
            ),
          ),
          child: Row(
            children: [
              IconButton.filledTonal(
                visualDensity: VisualDensity.compact,
                tooltip: 'ပိုရှေးကျသော အတိတ်အပတ်',
                onPressed: pastWeeksBack >= 8 ? null : () => onShiftPastWeek(1),
                icon: const Icon(Icons.chevron_left_rounded),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFF1A293B),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            weekLabel,
                            style: const TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFF38BDF8),
                            ),
                          ),
                        ),
                        if (pastWeeksBack > 1) ...[
                          const SizedBox(width: 6),
                          InkWell(
                            onTap: onResetPastWeek,
                            child: const Text(
                              'ပြီးခဲ့တဲ့အပတ်ပြန်သွား',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                                color: AppTheme.neonLime600,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      forecast.rangeLabelMm,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w900,
                        color: AppTheme.white100,
                      ),
                    ),
                    Text(
                      'မြန်မာရက် • ${forecast.myanmarSpanMm}',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 11.5,
                        color: AppTheme.gray200,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              IconButton.filledTonal(
                visualDensity: VisualDensity.compact,
                tooltip: 'ပိုနီးသော အတိတ်အပတ်',
                onPressed: pastWeeksBack <= 1 ? null : () => onShiftPastWeek(-1),
                icon: const Icon(Icons.chevron_right_rounded),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // 2. Past-Week Summary Hero Card
        Container(
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF151E2B), Color(0xFF11151B)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: const Color(0xFF38BDF8).withValues(alpha: 0.7),
              width: 1.3,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(
                    Icons.history_rounded,
                    color: Color(0xFF38BDF8),
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'အတိတ် ၇ ရက် ဖြစ်ရပ်ခန့်မှန်းချက်',
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w900,
                            color: const Color(0xFF38BDF8),
                          ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1E2D40),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      'အတိတ်ကံ ${BaydinForecastEngine.toMyanmarDigits(forecast.pastScore)}%',
                      style: const TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w900,
                        color: Color(0xFF7DD3FC),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                '${reading.name} • ${nakhat.titleMm} • ${lunar.nameMm} • ${reading.mahaboteHouse.titleMm}',
                style: const TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.neonLime500,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                forecast.summaryTitleMm,
                style: const TextStyle(
                  fontSize: 15.5,
                  fontWeight: FontWeight.w900,
                  color: AppTheme.white100,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                forecast.headlineMm,
                style: const TextStyle(
                  fontSize: 12.5,
                  height: 1.5,
                  color: AppTheme.gray200,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // 3. Top 3 Concrete Probable Past-Week Events
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: const Color(0xFF15181D),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color(0xFF2A3240)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Row(
                children: [
                  Icon(
                    Icons.psychology_alt_rounded,
                    color: Color(0xFFFACC15),
                    size: 19,
                  ),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'ပြီးခဲ့တဲ့အပတ် ဘာတွေဖြစ်ခဲ့နိုင်လဲ? (ဖြစ်နိုင်ချေအများဆုံး ၃ ချက်)',
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w900,
                        color: AppTheme.white100,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              ...forecast.likelyEvents.map((ev) {
                final color = ev.isPositive
                    ? const Color(0xFF4ADE80)
                    : const Color(0xFFF87171);
                return Container(
                  margin: const EdgeInsets.only(bottom: 9),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: color.withValues(alpha: 0.4)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              ev.categoryLabelMm,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w900,
                                color: color,
                              ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: color.withValues(alpha: 0.16),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              'ဖြစ်နိုင်ချေ ${BaydinForecastEngine.toMyanmarDigits(ev.likelihoodPercent)}%',
                              style: TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w800,
                                color: color,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${ev.dateLabelMm}  •  ${ev.triggerReasonMm}',
                        style: const TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFFFDE68A),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        ev.eventPredictionMm,
                        style: const TextStyle(
                          fontSize: 12.5,
                          height: 1.45,
                          color: AppTheme.white100,
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // 4. Interactive Accuracy Self-Check ("မှန်လား? စစ်ကြည့်မည်")
        Container(
          padding: const EdgeInsets.all(13),
          decoration: BoxDecoration(
            color: const Color(0xFF141913),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFF2D3C22)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'သင့်လက်တွေ့ ပြီးခဲ့တဲ့အပတ်နဲ့ ဘယ်လောက်ကိုက်ညီလဲ?',
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w800,
                  color: AppTheme.neonLime500,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: [
                  for (final opt in const [
                    ('exact', 'တော်တော်မှန်တယ် ✓'),
                    ('partial', 'တစ်ဝက်ခန့်မှန်'),
                    ('different', 'အနည်းငယ်ကွဲ'),
                  ])
                    ChoiceChip(
                      visualDensity: VisualDensity.compact,
                      label: Text(opt.$2),
                      selected: accuracyVote == opt.$1,
                      onSelected: (_) => onSelectAccuracyVote(opt.$1),
                    ),
                ],
              ),
              if (accuracyVote != null) ...[
                const SizedBox(height: 8),
                Text(
                  accuracyVote == 'exact'
                      ? 'သင့်မွေးနက္ခတ် (${lunar.nameMm}) နှင့် တားရာဘလ စီးဆင်းမှုက တိကျနေသဖြင့် အောက်ပါ ရှေ့ဖြစ်ဟောကိန်းနှင့် ယတြာကို ဦးစားပေးလိုက်နာသင့်ပါသည်။'
                      : accuracyVote == 'partial'
                          ? 'မွေးချိန် (နာရီ/မိနစ်) ကွာဟမှုအနည်းငယ်ရှိနိုင်သော်လည်း အဓိက ရက်ရာဇာ/ပြဿဒါးနှင့် နက္ခတ်အရှိန်ကို ဆက်လက်သတိပြုနိုင်ပါသည်။'
                          : 'မွေးသက္ကရာဇ် သို့မဟုတ် ဗုဒ္ဓဟူးည (ရာဟု) ရွေးချယ်မှုကို ပြန်စစ်ကြည့်ပြီး အောက်ပါ လာမည့်ရက် ဟောကိန်းကို လမ်းညွှန်အဖြစ် အသုံးပြုနိုင်ပါသည်။',
                  style: const TextStyle(
                    fontSize: 11.5,
                    height: 1.4,
                    color: AppTheme.gray200,
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 12),

        // 5. 4-Category Past-Week Reflection
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: const Color(0xFF151813),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color(0xFF2B3524)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'ပြီးခဲ့တဲ့အပတ် ကဏ္ဍအလိုက် သုံးသပ်ချက်',
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w900,
                  color: AppTheme.neonLime600,
                ),
              ),
              const SizedBox(height: 10),
              _NakshatraLine(
                title: 'စိတ်ခံစားချက်နှင့် အိမ်တွင်းရေး',
                body: forecast.mindHomePastMm,
                color: const Color(0xFFF472B6),
              ),
              _NakshatraLine(
                title: 'အလုပ်အကိုင်နှင့် ပတ်ဝန်းကျင်',
                body: forecast.workSocialPastMm,
                color: const Color(0xFF38BDF8),
              ),
              _NakshatraLine(
                title: 'ငွေကြေးအဝင်အထွက်',
                body: forecast.financePastMm,
                color: const Color(0xFFFACC15),
              ),
              _NakshatraLine(
                title: 'ကျန်းမာရေးနှင့် အနားယူမှု',
                body: forecast.healthEnergyPastMm,
                color: const Color(0xFF4ADE80),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // 6. Day-by-Day Past 7 Days Timeline with Lunar Nakshatra + Tara Bala
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: const Color(0xFF15181C),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color(0xFF28303B)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'ပြီးခဲ့သော ၇ ရက် နေ့အလိုက် နက္ခတ်နှင့် ဖြတ်သန်းခဲ့မှု',
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w900,
                  color: AppTheme.white100,
                ),
              ),
              const SizedBox(height: 10),
              ...forecast.days.map((item) {
                final d = item.transit;
                final accent = _pastEnergyColor(d.energyLevel);
                final bg = _pastEnergyBg(d.energyLevel);
                return Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.all(11),
                  decoration: BoxDecoration(
                    color: bg,
                    borderRadius: BorderRadius.circular(13),
                    border: Border.all(color: accent.withValues(alpha: 0.4)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: accent,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 7),
                          Expanded(
                            child: Text(
                              '${d.weekdayLabelMm} • ${BaydinForecastEngine.formatGregorianDayMm(d.date)}',
                              style: const TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w800,
                                color: AppTheme.white100,
                              ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 7,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: accent.withValues(alpha: 0.16),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              '${d.energyLevel.labelMm} • ${BaydinForecastEngine.toMyanmarDigits(d.score)}/၅',
                              style: TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w800,
                                color: accent,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 3),
                      Text(
                        '${d.myanmarDateShort}  |  ${d.transitNakshatraNameMm} (${d.taraBala?.shortLabelMm ?? ''})',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: accent.withValues(alpha: 0.92),
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        item.pastEventNoteMm,
                        style: const TextStyle(
                          fontSize: 12,
                          height: 1.4,
                          color: AppTheme.gray200,
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // 7. Cause -> Future Outlook ("ရှေ့ဆက် ဘာဖြစ်နိုင်လဲ? + အညံ့ပြေ ယတြာ")
        Container(
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            color: const Color(0xFF171E10),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppTheme.neonLime600, width: 1.3),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Row(
                children: [
                  Icon(
                    Icons.trending_up_rounded,
                    color: AppTheme.neonLime600,
                    size: 20,
                  ),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'ရှေ့ဆက် ဘာဖြစ်နိုင်လဲ? (အတိတ်မှ အနာဂတ် ဟောကိန်း)',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w900,
                        color: AppTheme.neonLime600,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                forecast.nextTrendTitleMm,
                style: const TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w800,
                  color: AppTheme.white100,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                forecast.nextLikelyOutlookMm,
                style: const TextStyle(
                  fontSize: 12.5,
                  height: 1.5,
                  color: AppTheme.gray200,
                ),
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: const Color(0xFF11160C),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: AppTheme.neonLime500.withValues(alpha: 0.4),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'အကောင်းဆုံး အလှည့်အပြောင်းရက်: ${forecast.nextTurningDateMm}',
                      style: const TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.neonLime500,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      'အတိတ်အညံ့ပြေ ယတြာ: ${forecast.clearingYadayaMm}',
                      style: const TextStyle(
                        fontSize: 12,
                        height: 1.45,
                        color: AppTheme.white100,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  FilledButton.icon(
                    onPressed: onOpenUpcomingWeek,
                    icon: const Icon(Icons.date_range_rounded, size: 17),
                    label: const Text('လာမည့် ၇ ရက် အသေးစိတ်ကြည့်မည်'),
                  ),
                  OutlinedButton.icon(
                    onPressed: () => onAddFlowerToMarket(reading),
                    icon: const Icon(Icons.add_shopping_cart_rounded, size: 17),
                    label: const Text('ဘုရားပန်း ဈေးဝယ်စာရင်းထည့်'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}
