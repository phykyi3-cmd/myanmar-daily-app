import 'package:flutter/material.dart';

import 'package:myanmar_daily_app/domain/models/commodity_price.dart';
import 'package:myanmar_daily_app/domain/use_cases/myanmar_calculators.dart';
import 'package:myanmar_daily_app/ui/core/theme/app_theme.dart';
import 'package:myanmar_daily_app/ui/core/utils/formatters.dart';
import '../view_models/finance_calc_view_model.dart';

/// Clean 3-feature hub inside 'စာရင်း/တွက်စက် -> တွက်စက်':
/// 1. Gold Calculator (`ရွှေတွက်စက်`)
/// 2. Long-Term Interest & Installment Calculator (`ရေရှည်အတိုး`)
/// 3. Live Foreign Exchange Calculator (`ငွေလဲနှုန်း`)
class CalculatorHubSection extends StatefulWidget {
  const CalculatorHubSection({super.key, required this.viewModel});

  final FinanceCalcViewModel viewModel;

  @override
  State<CalculatorHubSection> createState() => _CalculatorHubSectionState();
}

class _CalculatorHubSectionState extends State<CalculatorHubSection> {
  late final TextEditingController _goldPriceCtrl;
  final _kyatCtrl = TextEditingController(text: '0');
  final _paeCtrl = TextEditingController(text: '4');
  final _ywayCtrl = TextEditingController(text: '0');
  final _wastagePaeCtrl = TextEditingController(text: '1');
  final _makingFeeCtrl = TextEditingController(text: '35000');

  late final TextEditingController _principalCtrl;
  late final TextEditingController _downCtrl;
  final _rateCtrl = TextEditingController(text: '2');
  final _monthsCtrl = TextEditingController(text: '12');

  final _fxAmountCtrl = TextEditingController(text: '100');
  late final TextEditingController _fxRateCtrl;
  bool _toMmk = true;
  DateTime? _lastAppliedSyncTime;

  static const Map<String, String> _currencyLabelsMm = {
    'USD': 'USD ဒေါ်လာ',
    'THB': 'THB ထိုင်းဘတ်',
    'MYR': 'MYR မလေးရှား',
    'SGD': 'SGD စင်ကာပူ',
    'KRW': 'KRW ကိုရီးယား',
    'JPY': 'JPY ဂျပန်ယန်း',
    'CNY': 'CNY တရုတ်ယွမ်',
    'EUR': 'EUR ယူရို',
  };

  static const List<int> _quickFxAmounts = [1, 10, 50, 100, 500, 1000];

  String _formatRateText(double rate) {
    if (rate >= 100 && rate == rate.roundToDouble()) {
      return rate.round().toString();
    }
    if (rate < 10) return rate.toStringAsFixed(2);
    return rate.toStringAsFixed(1);
  }

  String _formatCurrencyChipLabel(String code, double ratePerUnit) {
    final label = _currencyLabelsMm[code] ?? code;
    if (code == 'KRW') {
      return '$label (1,000₩ ≈ ${formatMmk((ratePerUnit * 1000).round())})';
    }
    if (code == 'JPY') {
      return '$label (100¥ ≈ ${formatMmk((ratePerUnit * 100).round())})';
    }
    if (ratePerUnit >= 200) {
      return '$label (${formatMmk(ratePerUnit.round())})';
    }
    return '$label (${ratePerUnit.toStringAsFixed(1)} ကျပ်)';
  }

  @override
  void initState() {
    super.initState();
    final vm = widget.viewModel;
    _goldPriceCtrl = TextEditingController(
      text: vm.activeGoldPricePerKyatMmk.toString(),
    );
    final phonePrice =
        ((280 * vm.marketSnapshot.usdMarketMmk) / 10000).round() * 10000;
    _principalCtrl = TextEditingController(text: phonePrice.toString());
    _downCtrl =
        TextEditingController(text: (phonePrice * 0.25).round().toString());
    _fxRateCtrl = TextEditingController(
      text: _formatRateText(vm.activeCurrencyRateMmk),
    );
    _lastAppliedSyncTime = vm.marketSnapshot.lastSyncedAt;
  }

  void _syncControllersIfSnapshotUpdated(FinanceCalcViewModel vm) {
    if (_lastAppliedSyncTime == vm.marketSnapshot.lastSyncedAt) return;
    _lastAppliedSyncTime = vm.marketSnapshot.lastSyncedAt;
    _goldPriceCtrl.text = vm.activeGoldPricePerKyatMmk.toString();
    _fxRateCtrl.text = _formatRateText(vm.activeCurrencyRateMmk);
    if (!vm.hasUserEditedInstallment) {
      final phonePrice =
          ((280 * vm.marketSnapshot.usdMarketMmk) / 10000).round() * 10000;
      _principalCtrl.text = phonePrice.toString();
      _downCtrl.text = (phonePrice * 0.25).round().toString();
    }
  }

  void _triggerGoldCalculation(FinanceCalcViewModel vm) {
    vm.computeGold(
      kyat: int.tryParse(normalizeAsciiDigits(_kyatCtrl.text)) ?? 0,
      pae: int.tryParse(normalizeAsciiDigits(_paeCtrl.text)) ?? 0,
      yway: double.tryParse(normalizeAsciiDigits(_ywayCtrl.text)) ?? 0,
      pricePerKyat:
          double.tryParse(normalizeAsciiDigits(_goldPriceCtrl.text)) ?? 0,
      wastagePae:
          double.tryParse(normalizeAsciiDigits(_wastagePaeCtrl.text)) ?? 0,
      makingFeeMmk:
          double.tryParse(normalizeAsciiDigits(_makingFeeCtrl.text)) ?? 0,
    );
  }

  void _triggerInstallmentCalculation(FinanceCalcViewModel vm) {
    vm.computeInstallment(
      principal:
          double.tryParse(normalizeAsciiDigits(_principalCtrl.text)) ?? 0,
      downPayment: double.tryParse(normalizeAsciiDigits(_downCtrl.text)) ?? 0,
      monthlyFlatInterestPercent:
          double.tryParse(normalizeAsciiDigits(_rateCtrl.text)) ?? 0,
      months: int.tryParse(normalizeAsciiDigits(_monthsCtrl.text)) ?? 1,
    );
  }

  void _triggerCurrencyCalculation(FinanceCalcViewModel vm) {
    vm.computeCurrency(
      amount: double.tryParse(normalizeAsciiDigits(_fxAmountCtrl.text)) ?? 0,
      rateMmkPerUnit:
          double.tryParse(normalizeAsciiDigits(_fxRateCtrl.text)) ?? 0,
      toMmk: _toMmk,
    );
  }

  Future<void> _showEditMarketRatesDialog(FinanceCalcViewModel vm) async {
    final usdCtrl = TextEditingController(
      text: vm.marketSnapshot.usdMarketMmk.toString(),
    );
    final goldCtrl = TextEditingController(
      text: vm.marketSnapshot.myanmarGold16PaeMmk.toString(),
    );

    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('ရွှေဈေးနှင့် ဒေါ်လာပေါက်ဈေး ချိန်ညှိရန်'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'ပြင်ပဒေါ်လာ: ${formatMmk(vm.marketSnapshot.usdCashMarketMmk)} • USDT P2P: ${formatMmk(vm.marketSnapshot.usdP2pMidMmk)}',
              style: const TextStyle(fontSize: 12, color: AppTheme.neonLime500),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: usdCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: '1 USD ပြင်ပပေါက်ဈေး (ကျပ်)',
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: goldCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'အခေါက်ရွှေ (၁၆ ပဲရည်) ၁ ကျပ်သား (ကျပ်)',
              ),
            ),
          ],
        ),
        actions: [
          if (vm.marketSnapshot.activeRateTier == MarketRateTier.custom ||
              vm.marketSnapshot.activeGoldTier == GoldRateTier.custom)
            TextButton(
              onPressed: () async {
                if (vm.marketSnapshot.activeRateTier == MarketRateTier.custom) {
                  await vm.resetToLiveMarketRate();
                }
                if (vm.marketSnapshot.activeGoldTier == GoldRateTier.custom) {
                  await vm.resetToLiveGoldPrice();
                }
                if (context.mounted) Navigator.of(context).pop();
              },
              child: const Text('Live ပြန်ချိတ်မည်'),
            ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('မလုပ်တော့'),
          ),
          FilledButton(
            onPressed: () async {
              final nextUsd = int.tryParse(normalizeAsciiDigits(usdCtrl.text));
              final nextGold =
                  int.tryParse(normalizeAsciiDigits(goldCtrl.text));
              if (nextUsd != null &&
                  nextUsd > 500 &&
                  nextUsd != vm.marketSnapshot.usdMarketMmk) {
                await vm.updateUsdMarketRate(nextUsd);
              }
              if (nextGold != null &&
                  nextGold > 100000 &&
                  nextGold != vm.marketSnapshot.myanmarGold16PaeMmk) {
                await vm.updateMyanmarGold16PaePrice(nextGold);
              }
              if (context.mounted) Navigator.of(context).pop();
            },
            child: const Text('နှုန်းချိန်မည်'),
          ),
        ],
      ),
    );

    usdCtrl.dispose();
    goldCtrl.dispose();
  }

  @override
  void dispose() {
    _goldPriceCtrl.dispose();
    _kyatCtrl.dispose();
    _paeCtrl.dispose();
    _ywayCtrl.dispose();
    _wastagePaeCtrl.dispose();
    _makingFeeCtrl.dispose();
    _principalCtrl.dispose();
    _downCtrl.dispose();
    _rateCtrl.dispose();
    _monthsCtrl.dispose();
    _fxAmountCtrl.dispose();
    _fxRateCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final vm = widget.viewModel;
    _syncControllersIfSnapshotUpdated(vm);
    final activeTab = vm.activeCalculatorTab;

    return Column(
      children: [
        // 3 Dedicated Calculator Feature Switcher Bar
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 2, 16, 8),
          child: Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: const Color(0xFF14171D),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFF283024)),
            ),
            child: Row(
              children: [
                _CalcFeaturePill(
                  icon: Icons.workspace_premium_rounded,
                  label: 'ရွှေတွက်စက်',
                  selected: activeTab == CalculatorSubTab.gold,
                  activeColor: const Color(0xFFFACC15),
                  onTap: () => vm.setActiveCalculatorTab(CalculatorSubTab.gold),
                ),
                _CalcFeaturePill(
                  icon: Icons.trending_up_rounded,
                  label: 'ရေရှည်အတိုး',
                  selected: activeTab == CalculatorSubTab.installment,
                  activeColor: const Color(0xFF38BDF8),
                  onTap: () =>
                      vm.setActiveCalculatorTab(CalculatorSubTab.installment),
                ),
                _CalcFeaturePill(
                  icon: Icons.currency_exchange_rounded,
                  label: 'ငွေလဲနှုန်း',
                  selected: activeTab == CalculatorSubTab.currency,
                  activeColor: AppTheme.neonLime600,
                  onTap: () =>
                      vm.setActiveCalculatorTab(CalculatorSubTab.currency),
                ),
              ],
            ),
          ),
        ),
        Expanded(
          child: switch (activeTab) {
            CalculatorSubTab.gold => _buildGoldFeatureView(context, vm),
            CalculatorSubTab.installment =>
              _buildInstallmentFeatureView(context, vm),
            CalculatorSubTab.currency => _buildCurrencyFeatureView(context, vm),
          },
        ),
      ],
    );
  }

  // ===========================================================================
  // FEATURE 1: MYANMAR GOLD CALCULATOR (ရွှေတွက်ချက်မှု)
  // ===========================================================================
  Widget _buildGoldFeatureView(BuildContext context, FinanceCalcViewModel vm) {
    final snap = vm.marketSnapshot;
    final goldResult = vm.goldResult;
    final gramsPerKyat =
        snap.activeGoldTier == GoldRateTier.ygeaReference ? 16.3293 : 16.606;
    final weightGrams =
        goldResult != null ? goldResult.totalKyatWeight * gramsPerKyat : 0.0;

    final formulaText = switch (snap.activeGoldTier) {
      GoldRateTier.openMarket =>
        'ကမ္ဘာ့ရွှေ XAU \$${snap.worldGoldUsdPerOz.toStringAsFixed(1)}/oz × USDT P2P ${formatMmk(snap.usdP2pMidMmk)} (၁ ကျပ်သား = 16.606g) • ပြင်ပရွှေပေါက်ဈေး',
      GoldRateTier.ygeaReference =>
        'ကမ္ဘာ့ရွှေ XAU \$${snap.worldGoldUsdPerOz.toStringAsFixed(1)}/oz × ဘဏ်ရည်ညွှန်းဒေါ်လာ (၁ ကျပ်သား = 16.3293g) • YGEA ရည်ညွှန်းဈေး',
      GoldRateTier.custom =>
        'မိမိကိုယ်တိုင် သတ်မှတ်ထားသော ၁၆ ပဲရည် (${formatMmk(snap.myanmarGold16PaeMmk)}) နှုန်းဖြင့် တွက်ချက်နေသည်',
    };

    return ListView(
      key: const ValueKey('calc-feature-gold'),
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
      children: [
        // Live Gold Summary Strip
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: const Color(0xFF1A170D),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: const Color(0xFFFACC15).withValues(alpha: 0.75),
              width: 1.3,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  _LiveStatusBadge(snapshot: snap),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'ကမ္ဘာ့ရွှေ XAU \$${snap.worldGoldUsdPerOz.toStringAsFixed(0)}/oz',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFFFDE68A),
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  IconButton(
                    visualDensity: VisualDensity.compact,
                    tooltip: 'ရွှေဈေး တိုက်ရိုက်ပြန်ဆွဲမည်',
                    onPressed: vm.isSyncingOnline ? null : vm.syncOnlineRates,
                    icon: vm.isSyncingOnline
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(
                            Icons.sync_rounded,
                            size: 20,
                            color: Color(0xFFFACC15),
                          ),
                  ),
                  TextButton(
                    style: TextButton.styleFrom(
                      visualDensity: VisualDensity.compact,
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      foregroundColor: const Color(0xFFFACC15),
                    ),
                    onPressed: () => _showEditMarketRatesDialog(vm),
                    child: const Text('ဈေးချိန်'),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: _MiniRateBox(
                      label: '၁၆ ပဲရည် (၁ ကျပ်သား)',
                      value: formatMmk(snap.myanmarGold16PaeMmk),
                      accentColor: const Color(0xFFFACC15),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _MiniRateBox(
                      label: '၁၅ ပဲရည် (၁ ကျပ်သား)',
                      value: formatMmk(snap.myanmarGold15PaeMmk),
                      accentColor: const Color(0xFFFDE68A),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // Gold Calculator Card
        Card(
          color: const Color(0xFF16181C),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: BorderSide(
              color: const Color(0xFFFACC15).withValues(alpha: 0.45),
              width: 1.3,
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'ရွှေဈေးတွက်စက် (ကျပ် / ပဲ / ရွေး)',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: const Color(0xFFFACC15),
                      ),
                ),
                const SizedBox(height: 8),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: ChoiceChip(
                          visualDensity: VisualDensity.compact,
                          label: Text(
                            'ပြင်ပရွှေပေါက်ဈေး (${formatMmk(snap.goldOpenMarket16PaeMmk)})',
                            style: const TextStyle(fontSize: 11.5),
                          ),
                          selected:
                              snap.activeGoldTier == GoldRateTier.openMarket,
                          onSelected: (_) =>
                              vm.setGoldRateTier(GoldRateTier.openMarket),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: ChoiceChip(
                          visualDensity: VisualDensity.compact,
                          label: Text(
                            'YGEA ရည်ညွှန်း (${formatMmk(snap.goldYgeaRef16PaeMmk)})',
                            style: const TextStyle(fontSize: 11.5),
                          ),
                          selected:
                              snap.activeGoldTier == GoldRateTier.ygeaReference,
                          onSelected: (_) =>
                              vm.setGoldRateTier(GoldRateTier.ygeaReference),
                        ),
                      ),
                      ActionChip(
                        visualDensity: VisualDensity.compact,
                        avatar: const Icon(Icons.tune_rounded, size: 15),
                        label: Text(
                          snap.activeGoldTier == GoldRateTier.custom
                              ? 'မိမိရွှေဈေး (${formatMmk(snap.myanmarGold16PaeMmk)})'
                              : 'ရွှေဈေးပြင်ရန်',
                          style: const TextStyle(fontSize: 11.5),
                        ),
                        onPressed: () => _showEditMarketRatesDialog(vm),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1F1B0E),
                    borderRadius: BorderRadius.circular(11),
                    border: Border.all(
                      color: const Color(0xFFFACC15).withValues(alpha: 0.35),
                    ),
                  ),
                  child: Text(
                    formulaText,
                    style: const TextStyle(
                      fontSize: 11.5,
                      height: 1.4,
                      color: Color(0xFFFDE68A),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    ChoiceChip(
                      label: Text(
                        '၁၆ ပဲရည် အခေါက်ရွှေ (${formatMmk(snap.myanmarGold16PaeMmk)})',
                      ),
                      selected: !vm.use15PaeGold,
                      onSelected: (_) {
                        vm.setGoldQuality(use15Pae: false);
                        _goldPriceCtrl.text =
                            snap.myanmarGold16PaeMmk.toString();
                        _triggerGoldCalculation(vm);
                      },
                    ),
                    ChoiceChip(
                      label: Text(
                        '၁၅ ပဲရည် အထည်ရွှေ (${formatMmk(snap.myanmarGold15PaeMmk)})',
                      ),
                      selected: vm.use15PaeGold,
                      onSelected: (_) {
                        vm.setGoldQuality(use15Pae: true);
                        _goldPriceCtrl.text =
                            snap.myanmarGold15PaeMmk.toString();
                        _triggerGoldCalculation(vm);
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _goldPriceCtrl,
                  keyboardType: TextInputType.number,
                  onChanged: (_) => _triggerGoldCalculation(vm),
                  decoration: const InputDecoration(
                    labelText: '၁ ကျပ်သား ပေါက်ဈေး (ကျပ်)',
                  ),
                ),
                const SizedBox(height: 10),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      for (final preset in const [
                        ('၁ မူးသား (၂ ပဲ)', 0, 2),
                        ('၁ မတ်သား (၄ ပဲ)', 0, 4),
                        ('၅ မူးသား (၈ ပဲ)', 0, 8),
                        ('၁ ကျပ်သား', 1, 0),
                      ])
                        Padding(
                          padding: const EdgeInsets.only(right: 6),
                          child: ActionChip(
                            visualDensity: VisualDensity.compact,
                            backgroundColor: const Color(0xFF231F10),
                            side: BorderSide(
                              color: const Color(0xFFFACC15)
                                  .withValues(alpha: 0.45),
                            ),
                            label: Text(
                              preset.$1,
                              style: const TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFFFACC15),
                              ),
                            ),
                            onPressed: () {
                              _kyatCtrl.text = preset.$2.toString();
                              _paeCtrl.text = preset.$3.toString();
                              _ywayCtrl.text = '0';
                              _triggerGoldCalculation(vm);
                            },
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _kyatCtrl,
                        keyboardType: TextInputType.number,
                        onChanged: (_) => _triggerGoldCalculation(vm),
                        decoration: const InputDecoration(labelText: 'ကျပ်'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: _paeCtrl,
                        keyboardType: TextInputType.number,
                        onChanged: (_) => _triggerGoldCalculation(vm),
                        decoration: const InputDecoration(labelText: 'ပဲ'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: _ywayCtrl,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        onChanged: (_) => _triggerGoldCalculation(vm),
                        decoration: const InputDecoration(labelText: 'ရွေး'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _wastagePaeCtrl,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        onChanged: (_) => _triggerGoldCalculation(vm),
                        decoration: const InputDecoration(
                          labelText: 'အလျော့တွက် (ပဲ)',
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: _makingFeeCtrl,
                        keyboardType: TextInputType.number,
                        onChanged: (_) => _triggerGoldCalculation(vm),
                        decoration: const InputDecoration(
                          labelText: 'လက်ခ (ကျပ်)',
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                FilledButton.icon(
                  onPressed: () => _triggerGoldCalculation(vm),
                  icon: const Icon(Icons.calculate_outlined),
                  label: const Text('ရွှေတန်ဖိုး တွက်မည်'),
                ),
                if (goldResult != null) ...[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1A170D),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: const Color(0xFFFACC15),
                        width: 1.3,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _ResultBreakdownRow(
                          label: 'အလေးချိန် စုစုပေါင်း',
                          value:
                              '${goldResult.totalKyatWeight.toStringAsFixed(3)} ကျပ်သား (~${weightGrams.toStringAsFixed(2)} g)',
                        ),
                        _ResultBreakdownRow(
                          label: 'ရွှေသားတန်ဖိုး',
                          value: formatMmk(goldResult.goldValueMmk),
                        ),
                        _ResultBreakdownRow(
                          label: 'အလျော့တွက်တန်ဖိုး',
                          value: formatMmk(goldResult.wastageValueMmk),
                        ),
                        _ResultBreakdownRow(
                          label: 'လက်ခ',
                          value: formatMmk(goldResult.makingFeeMmk),
                        ),
                        const Divider(height: 16),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'စုစုပေါင်း ကျသင့်ငွေ',
                              style: TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 14,
                                color: AppTheme.white100,
                              ),
                            ),
                            Text(
                              formatMmk(goldResult.totalMmk),
                              style: const TextStyle(
                                fontWeight: FontWeight.w900,
                                fontSize: 16.5,
                                color: Color(0xFFFACC15),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }

  // ===========================================================================
  // FEATURE 2: LONG-TERM INTEREST & INSTALLMENT CALCULATOR (ရေရှည်အတိုး / အရစ်ကျ)
  // ===========================================================================
  Widget _buildInstallmentFeatureView(
    BuildContext context,
    FinanceCalcViewModel vm,
  ) {
    final snap = vm.marketSnapshot;
    final result = vm.installmentResult;
    final reducing = vm.installmentReducingBalance;

    final phonePrice =
        ((280 * snap.usdMarketMmk) / 10000).round() * 10000;
    final motorbikePrice =
        ((780 * snap.usdMarketMmk) / 50000).round() * 50000;
    final solarPrice =
        ((520 * snap.usdMarketMmk) / 50000).round() * 50000;
    final carLoanPreset = 25000000;
    final homeLoanPreset = 60000000;

    return ListView(
      key: const ValueKey('calc-feature-installment'),
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
      children: [
        // Mode Banner (Flat vs Reducing-Balance Long-Term Interest)
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: const Color(0xFF121923),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: const Color(0xFF38BDF8).withValues(alpha: 0.7),
              width: 1.3,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'ရေရှည်အတိုးနှင့် အရစ်ကျ တွက်ချက်မှု',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w900,
                  color: Color(0xFF38BDF8),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                reducing
                    ? 'ဘဏ်/အိမ်ရာချေးငွေ လျော့နည်းအတိုး (Reducing Balance EMI) — လစဉ်အရင်းလျော့သွားသည်နှင့်အမျှ အတိုးလျော့ကျသည်။'
                    : 'ဆိုင်အရစ်ကျ ပုံသေအတိုး (Flat Rate) — လစဉ် မူလချေးငွေအပေါ် ပုံသေအတိုးနှုန်းဖြင့် တွက်ချက်သည်။',
                style: const TextStyle(
                  fontSize: 11.5,
                  height: 1.4,
                  color: AppTheme.gray200,
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: SegmentedButton<bool>(
                  showSelectedIcon: false,
                  segments: const [
                    ButtonSegment(
                      value: false,
                      label: Text('ပုံသေအတိုး (အရစ်ကျ)'),
                    ),
                    ButtonSegment(
                      value: true,
                      label: Text('လျော့နည်းအတိုး (ဘဏ် EMI)'),
                    ),
                  ],
                  selected: {reducing},
                  onSelectionChanged: (set) {
                    vm.setInstallmentReducingBalance(set.first);
                    _triggerInstallmentCalculation(vm);
                  },
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // Main Installment / Long-Term Interest Card
        Card(
          color: const Color(0xFF16181C),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: const BorderSide(color: Color(0xFF2A3A52), width: 1.3),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'အမြန်ရွေးရန် ပုံစံများ (ကာလတို / ရေရှည်)',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.gray200,
                  ),
                ),
                const SizedBox(height: 8),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ActionChip(
                          label: Text('📱 ဖုန်း (${formatMmk(phonePrice)})'),
                          onPressed: () {
                            _principalCtrl.text = phonePrice.toString();
                            _downCtrl.text =
                                (phonePrice * 0.25).round().toString();
                            _rateCtrl.text = '2';
                            _monthsCtrl.text = '6';
                            _triggerInstallmentCalculation(vm);
                          },
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ActionChip(
                          label:
                              Text('🛵 ဆိုင်ကယ် (${formatMmk(motorbikePrice)})'),
                          onPressed: () {
                            _principalCtrl.text = motorbikePrice.toString();
                            _downCtrl.text =
                                (motorbikePrice * 0.3).round().toString();
                            _rateCtrl.text = '2.5';
                            _monthsCtrl.text = '12';
                            _triggerInstallmentCalculation(vm);
                          },
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ActionChip(
                          label: Text('☀️ ဆိုလာ (${formatMmk(solarPrice)})'),
                          onPressed: () {
                            _principalCtrl.text = solarPrice.toString();
                            _downCtrl.text =
                                (solarPrice * 0.2).round().toString();
                            _rateCtrl.text = '1.8';
                            _monthsCtrl.text = '12';
                            _triggerInstallmentCalculation(vm);
                          },
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ActionChip(
                          label: const Text('🚗 ကား/လုပ်ငန်း (၃ နှစ်)'),
                          onPressed: () {
                            _principalCtrl.text = carLoanPreset.toString();
                            _downCtrl.text = '5000000';
                            _rateCtrl.text = '1.2';
                            _monthsCtrl.text = '36';
                            vm.setInstallmentReducingBalance(true);
                            _triggerInstallmentCalculation(vm);
                          },
                        ),
                      ),
                      ActionChip(
                        label: const Text('🏠 အိမ်ရာ (၅ နှစ်)'),
                        onPressed: () {
                          _principalCtrl.text = homeLoanPreset.toString();
                          _downCtrl.text = '15000000';
                          _rateCtrl.text = '1.0';
                          _monthsCtrl.text = '60';
                          vm.setInstallmentReducingBalance(true);
                          _triggerInstallmentCalculation(vm);
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _principalCtrl,
                        keyboardType: TextInputType.number,
                        onChanged: (_) => _triggerInstallmentCalculation(vm),
                        decoration: const InputDecoration(
                          labelText: 'ပစ္စည်း / ချေးငွေတန်ဖိုး',
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: _downCtrl,
                        keyboardType: TextInputType.number,
                        onChanged: (_) => _triggerInstallmentCalculation(vm),
                        decoration: const InputDecoration(labelText: 'စရန်ငွေ'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _rateCtrl,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        onChanged: (_) => _triggerInstallmentCalculation(vm),
                        decoration: const InputDecoration(
                          labelText: 'လစဉ်အတိုး (%)',
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: _monthsCtrl,
                        keyboardType: TextInputType.number,
                        onChanged: (_) => _triggerInstallmentCalculation(vm),
                        decoration: const InputDecoration(
                          labelText: 'လအရေအတွက်',
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                // Quick Long-Term Duration Presets
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      for (final term in const [
                        ('၆ လ', 6),
                        ('၁ နှစ် (၁၂ လ)', 12),
                        ('၂ နှစ် (၂၄ လ)', 24),
                        ('၃ နှစ် (၃၆ လ)', 36),
                        ('၅ နှစ် (၆၀ လ)', 60),
                      ])
                        Padding(
                          padding: const EdgeInsets.only(right: 6),
                          child: ActionChip(
                            visualDensity: VisualDensity.compact,
                            backgroundColor: const Color(0xFF131D29),
                            side: BorderSide(
                              color: const Color(0xFF38BDF8)
                                  .withValues(alpha: 0.45),
                            ),
                            label: Text(
                              term.$1,
                              style: const TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF7DD3FC),
                              ),
                            ),
                            onPressed: () {
                              _monthsCtrl.text = term.$2.toString();
                              _triggerInstallmentCalculation(vm);
                            },
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                FilledButton.icon(
                  onPressed: () => _triggerInstallmentCalculation(vm),
                  icon: const Icon(Icons.payments_outlined),
                  label: const Text('လစဉ်သွင်းငွေ တွက်မည်'),
                ),
                if (result != null) ...[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: const Color(0xFF131B26),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: const Color(0xFF38BDF8),
                        width: 1.3,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'တစ်လသွင်းငွေ',
                              style: TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 13.5,
                                color: AppTheme.white100,
                              ),
                            ),
                            Text(
                              formatMmk(result.monthlyPayment),
                              style: const TextStyle(
                                fontWeight: FontWeight.w900,
                                fontSize: 17,
                                color: AppTheme.neonLime600,
                              ),
                            ),
                          ],
                        ),
                        const Divider(height: 14),
                        _ResultBreakdownRow(
                          label: 'စရန်ငွေ',
                          value: formatMmk(result.downPayment),
                        ),
                        _ResultBreakdownRow(
                          label: 'ကျန်ရှိ အရင်းငွေ (${result.months} လ)',
                          value: formatMmk(result.financedAmount),
                        ),
                        _ResultBreakdownRow(
                          label: 'စုစုပေါင်းအတိုး',
                          value: formatMmk(result.totalInterest),
                          valueColor: const Color(0xFFFACC15),
                        ),
                        _ResultBreakdownRow(
                          label: 'အရစ်ကျ စုစုပေါင်းသွင်းငွေ (အရင်း+အတိုး)',
                          value: formatMmk(result.totalPayable),
                        ),
                        const Divider(height: 14),
                        _ResultBreakdownRow(
                          label: 'စရန်အပါ စုစုပေါင်းကုန်ကျငွေ',
                          value: formatMmk(result.totalWithDownPayment),
                          isBold: true,
                          valueColor: const Color(0xFF38BDF8),
                        ),
                      ],
                    ),
                  ),
                  if (result.yearlyBreakdown.length > 1) ...[
                    const SizedBox(height: 12),
                    _YearlyAmortizationCard(rows: result.yearlyBreakdown),
                  ],
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }

  // ===========================================================================
  // FEATURE 3: LIVE FOREIGN EXCHANGE CALCULATOR (နိုင်ငံခြားငွေလဲလှယ်နှုန်း)
  // ===========================================================================
  Widget _buildCurrencyFeatureView(
    BuildContext context,
    FinanceCalcViewModel vm,
  ) {
    final snap = vm.marketSnapshot;

    return ListView(
      key: const ValueKey('calc-feature-currency'),
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
      children: [
        // Clean Non-Truncating Live FX Header
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: const Color(0xFF171E10),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppTheme.neonLime600, width: 1.3),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  _LiveStatusBadge(snapshot: snap),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      snap.activeRateTier.labelMm,
                      style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.neonLime500,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  IconButton(
                    visualDensity: VisualDensity.compact,
                    tooltip: 'တိုက်ရိုက်ပေါက်ဈေး အသစ်ဆွဲမည်',
                    onPressed: vm.isSyncingOnline ? null : vm.syncOnlineRates,
                    icon: vm.isSyncingOnline
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(
                            Icons.sync_rounded,
                            size: 20,
                            color: AppTheme.neonLime500,
                          ),
                  ),
                  TextButton(
                    style: TextButton.styleFrom(
                      visualDensity: VisualDensity.compact,
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                    ),
                    onPressed: () => _showEditMarketRatesDialog(vm),
                    child: const Text('နှုန်းချိန်'),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                'KBZPay/P2P တိုက်ရိုက်: ဝယ် ${formatMmk(snap.usdP2pSellMmk)} • ရောင်း ${formatMmk(snap.usdP2pBuyMmk)}  |  ပြင်ပ 1 USD = ${formatMmk(snap.usdCashMarketMmk)}',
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

        // Multi-Currency Converter Card
        Card(
          color: const Color(0xFF16181C),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: const BorderSide(color: Color(0xFF4B6419), width: 1.3),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'နိုင်ငံခြားငွေလဲနှုန်း တွက်စက် (Online Live FX)',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: AppTheme.neonLime600,
                      ),
                ),
                const SizedBox(height: 8),
                // Live Market Tier Selector
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: ChoiceChip(
                          visualDensity: VisualDensity.compact,
                          label: Text(
                            'ပြင်ပပေါက်ဈေး (${formatMmk(snap.usdCashMarketMmk)})',
                            style: const TextStyle(fontSize: 11.5),
                          ),
                          selected:
                              snap.activeRateTier == MarketRateTier.cashMarket,
                          onSelected: (_) =>
                              vm.setMarketRateTier(MarketRateTier.cashMarket),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: ChoiceChip(
                          visualDensity: VisualDensity.compact,
                          label: Text(
                            'USDT P2P (${formatMmk(snap.usdP2pMidMmk)})',
                            style: const TextStyle(fontSize: 11.5),
                          ),
                          selected:
                              snap.activeRateTier == MarketRateTier.usdtP2p,
                          onSelected: (_) =>
                              vm.setMarketRateTier(MarketRateTier.usdtP2p),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: ChoiceChip(
                          visualDensity: VisualDensity.compact,
                          label: Text(
                            'ဘဏ်/ငွေလွှဲ (${formatMmk(snap.usdRemitMmk)})',
                            style: const TextStyle(fontSize: 11.5),
                          ),
                          selected:
                              snap.activeRateTier == MarketRateTier.bankRemit,
                          onSelected: (_) =>
                              vm.setMarketRateTier(MarketRateTier.bankRemit),
                        ),
                      ),
                      ActionChip(
                        visualDensity: VisualDensity.compact,
                        avatar: const Icon(Icons.tune_rounded, size: 15),
                        label: Text(
                          snap.activeRateTier == MarketRateTier.custom
                              ? 'မိမိနှုန်း (${formatMmk(snap.usdMarketMmk)})'
                              : 'နှုန်းချိန်ရန်',
                          style: const TextStyle(fontSize: 11.5),
                        ),
                        onPressed: () => _showEditMarketRatesDialog(vm),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: snap.foreignRatesMmk.entries.map((entry) {
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(
                            _formatCurrencyChipLabel(entry.key, entry.value),
                          ),
                          selected: vm.selectedCurrencyCode == entry.key,
                          onSelected: (_) {
                            vm.setSelectedCurrencyCode(entry.key);
                            _fxRateCtrl.text = _formatRateText(entry.value);
                            _triggerCurrencyCalculation(vm);
                          },
                        ),
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _fxAmountCtrl,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        onChanged: (_) => _triggerCurrencyCalculation(vm),
                        decoration: InputDecoration(
                          labelText: _toMmk
                              ? 'ပမာဏ (${vm.selectedCurrencyCode})'
                              : 'ပမာဏ (ကျပ် MMK)',
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: _fxRateCtrl,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        onChanged: (_) => _triggerCurrencyCalculation(vm),
                        decoration: InputDecoration(
                          labelText:
                              '1 ${vm.selectedCurrencyCode} ပေါက်ဈေး (ကျပ်)',
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: _quickFxAmounts.map((amt) {
                      final rawVal = _toMmk ? amt : amt * 1000;
                      final label = _toMmk
                          ? '$amt ${vm.selectedCurrencyCode}'
                          : formatMmk(rawVal);
                      return Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: ActionChip(
                          visualDensity: VisualDensity.compact,
                          backgroundColor: const Color(0xFF1D221B),
                          side: const BorderSide(color: Color(0xFF334124)),
                          label: Text(
                            label,
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: AppTheme.neonLime500,
                            ),
                          ),
                          onPressed: () {
                            _fxAmountCtrl.text = rawVal.toString();
                            _triggerCurrencyCalculation(vm);
                          },
                        ),
                      );
                    }).toList(),
                  ),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                    _toMmk
                        ? '${vm.selectedCurrencyCode} နိုင်ငံခြားငွေ → မြန်မာကျပ် (MMK)'
                        : 'မြန်မာကျပ် (MMK) → ${vm.selectedCurrencyCode} နိုင်ငံခြားငွေ',
                  ),
                  value: _toMmk,
                  onChanged: (v) {
                    setState(() => _toMmk = v);
                    _triggerCurrencyCalculation(vm);
                  },
                ),
                FilledButton.icon(
                  onPressed: () => _triggerCurrencyCalculation(vm),
                  icon: const Icon(Icons.currency_exchange_rounded),
                  label: const Text('ပြောင်းလဲတွက်မည်'),
                ),
                if (vm.currencyConverted > 0) ...[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: const Color(0xFF171E10),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: AppTheme.neonLime600,
                        width: 1.3,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _toMmk
                              ? 'ကျသင့်ငွေ: ${formatMmk(vm.currencyConverted.round())}'
                              : 'ရရှိမည့်ပမာဏ: ${vm.currencyConverted.toStringAsFixed(2)} ${vm.selectedCurrencyCode}',
                          style: const TextStyle(
                            fontWeight: FontWeight.w900,
                            fontSize: 17,
                            color: AppTheme.neonLime600,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          '1 ${vm.selectedCurrencyCode} = ${_fxRateCtrl.text} ကျပ် (${snap.activeRateTier.labelMm})',
                          style: const TextStyle(
                            fontSize: 11.5,
                            color: AppTheme.gray300,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),

        // Clean All-8-Currencies Quick Reference Table
        Card(
          color: const Color(0xFF14171D),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
            side: const BorderSide(color: Color(0xFF283024)),
          ),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'ယနေ့ နိုင်ငံခြားငွေ ပေါက်ဈေးဇယား (နှိပ်၍ ရွေးနိုင်သည်)',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.white100,
                  ),
                ),
                const SizedBox(height: 8),
                ...snap.foreignRatesMmk.entries.map((entry) {
                  final isSelected = vm.selectedCurrencyCode == entry.key;
                  final unitDisplay = entry.key == 'KRW'
                      ? '1,000 KRW'
                      : entry.key == 'JPY'
                          ? '100 JPY'
                          : '1 ${entry.key}';
                  final rateValue = entry.key == 'KRW'
                      ? formatMmk((entry.value * 1000).round())
                      : entry.key == 'JPY'
                          ? formatMmk((entry.value * 100).round())
                          : entry.value >= 200
                              ? formatMmk(entry.value.round())
                              : '${entry.value.toStringAsFixed(1)} ကျပ်';
                  return InkWell(
                    borderRadius: BorderRadius.circular(10),
                    onTap: () {
                      vm.setSelectedCurrencyCode(entry.key);
                      _fxRateCtrl.text = _formatRateText(entry.value);
                      _triggerCurrencyCalculation(vm);
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 8,
                      ),
                      margin: const EdgeInsets.only(bottom: 4),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? const Color(0xFF1F2A12)
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(10),
                        border: isSelected
                            ? Border.all(
                                color: AppTheme.neonLime600.withValues(
                                  alpha: 0.6,
                                ),
                              )
                            : null,
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              '${_currencyLabelsMm[entry.key] ?? entry.key} ($unitDisplay)',
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: isSelected
                                    ? FontWeight.w800
                                    : FontWeight.w600,
                                color: isSelected
                                    ? AppTheme.neonLime500
                                    : AppTheme.white100,
                              ),
                            ),
                          ),
                          Text(
                            rateValue,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w800,
                              color: isSelected
                                  ? AppTheme.neonLime600
                                  : AppTheme.gray200,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _CalcFeaturePill extends StatelessWidget {
  const _CalcFeaturePill({
    required this.icon,
    required this.label,
    required this.selected,
    required this.activeColor,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final Color activeColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 4),
          decoration: BoxDecoration(
            color: selected ? activeColor : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 15,
                color: selected ? AppTheme.obsidian1000 : AppTheme.gray200,
              ),
              const SizedBox(width: 4),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: selected ? AppTheme.obsidian1000 : AppTheme.gray200,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LiveStatusBadge extends StatelessWidget {
  const _LiveStatusBadge({required this.snapshot});

  final MarketPriceSnapshot snapshot;

  @override
  Widget build(BuildContext context) {
    final isLive = snapshot.isOnlineLive;
    final accent = isLive ? const Color(0xFF4ADE80) : const Color(0xFFFACC15);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: isLive ? const Color(0xFF183016) : const Color(0xFF2B2410),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: accent),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 7,
            height: 7,
            decoration: BoxDecoration(shape: BoxShape.circle, color: accent),
          ),
          const SizedBox(width: 5),
          Text(
            isLive
                ? 'LIVE ${formatTimeShort((snapshot.feedUpdatedAtUtc ?? snapshot.lastSyncedAt).toLocal())}'
                : 'OFFLINE',
            style: TextStyle(
              fontSize: 10.5,
              fontWeight: FontWeight.w800,
              color: accent,
            ),
          ),
        ],
      ),
    );
  }
}

class _MiniRateBox extends StatelessWidget {
  const _MiniRateBox({
    required this.label,
    required this.value,
    required this.accentColor,
  });

  final String label;
  final String value;
  final Color accentColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFF131109),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: accentColor.withValues(alpha: 0.35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 11, color: AppTheme.gray200),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w900,
              color: accentColor,
            ),
          ),
        ],
      ),
    );
  }
}

class _ResultBreakdownRow extends StatelessWidget {
  const _ResultBreakdownRow({
    required this.label,
    required this.value,
    this.isBold = false,
    this.valueColor,
  });

  final String label;
  final String value;
  final bool isBold;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2.5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: isBold ? FontWeight.w800 : FontWeight.w500,
                color: isBold ? AppTheme.white100 : AppTheme.gray200,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: isBold ? 13.5 : 12.5,
              fontWeight: isBold ? FontWeight.w900 : FontWeight.w700,
              color: valueColor ?? AppTheme.white100,
            ),
          ),
        ],
      ),
    );
  }
}

class _YearlyAmortizationCard extends StatelessWidget {
  const _YearlyAmortizationCard({required this.rows});

  final List<InstallmentYearSummary> rows;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF10151E),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFF28374D)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'နှစ်အလိုက် ပေးသွင်းမှု အကျဉ်းချုပ်',
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w800,
              color: Color(0xFF7DD3FC),
            ),
          ),
          const SizedBox(height: 8),
          for (final row in rows)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                children: [
                  SizedBox(
                    width: 72,
                    child: Text(
                      '${row.yearIndex} နှစ်မြောက်',
                      style: const TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.white100,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      'အရင်း ${formatMmk(row.principalPaidMmk)} • အတိုး ${formatMmk(row.interestPaidMmk)}',
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppTheme.gray200,
                      ),
                    ),
                  ),
                  Text(
                    'ကျန် ${formatMmk(row.remainingBalanceMmk)}',
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.neonLime500,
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
