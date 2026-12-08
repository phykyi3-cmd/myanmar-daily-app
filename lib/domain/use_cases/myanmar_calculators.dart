import 'dart:math' as math;

/// Result of a Myanmar Kyat-Pae-Yway gold price calculation.
class GoldCalculationResult {
  const GoldCalculationResult({
    required this.totalKyatWeight,
    required this.wastageKyatWeight,
    required this.goldValueMmk,
    required this.wastageValueMmk,
    required this.makingFeeMmk,
    required this.totalMmk,
  });

  final double totalKyatWeight;
  final double wastageKyatWeight;
  final int goldValueMmk;
  final int wastageValueMmk;
  final int makingFeeMmk;
  final int totalMmk;
}

/// Annual summary row for long-term installment & loan schedules.
class InstallmentYearSummary {
  const InstallmentYearSummary({
    required this.yearIndex,
    required this.monthsCount,
    required this.principalPaidMmk,
    required this.interestPaidMmk,
    required this.remainingBalanceMmk,
  });

  final int yearIndex;
  final int monthsCount;
  final int principalPaidMmk;
  final int interestPaidMmk;
  final int remainingBalanceMmk;
}

/// Result of a flat-rate or reducing-balance (bank EMI) installment loan calculation.
class InstallmentResult {
  const InstallmentResult({
    required this.financedAmount,
    required this.monthlyPayment,
    required this.totalInterest,
    required this.totalPayable,
    this.downPayment = 0,
    int? totalWithDownPayment,
    this.months = 1,
    this.isReducingBalance = false,
    this.yearlyBreakdown = const [],
  }) : totalWithDownPayment =
            totalWithDownPayment ?? (downPayment + totalPayable);

  final int downPayment;
  final int financedAmount;
  final int monthlyPayment;
  final int totalInterest;
  /// Total installment payments (financed principal + total interest), excluding down payment.
  final int totalPayable;
  /// Grand total cash outlay including down payment (`downPayment + totalPayable`).
  final int totalWithDownPayment;
  final int months;
  final bool isReducingBalance;
  final List<InstallmentYearSummary> yearlyBreakdown;
}

/// Pure offline domain calculators for everyday Myanmar financial math.
class MyanmarCalculators {
  const MyanmarCalculators._();

  static const int paePerKyat = 16;
  static const int ywayPerPae = 8;
  static const int ywayPerKyat = paePerKyat * ywayPerPae; // 128

  /// Converts Myanmar gold weight ([kyat], [pae], [yway]) into total Kyattha.
  static double toKyatWeight({
    required int kyat,
    required int pae,
    required double yway,
  }) {
    final safeKyat = kyat < 0 ? 0 : kyat;
    final safePae = pae < 0 ? 0 : pae;
    final safeYway = yway < 0 ? 0.0 : yway;
    return safeKyat + (safePae / paePerKyat) + (safeYway / ywayPerKyat);
  }

  /// Calculates Myanmar gold price including wastage (အလျော့တွက်) and making fee (လက်ခ).
  static GoldCalculationResult calculateGoldPrice({
    required int kyat,
    required int pae,
    required double yway,
    required double pricePerKyat,
    double wastagePae = 0,
    double wastageYway = 0,
    double makingFeeMmk = 0,
  }) {
    final safePrice = pricePerKyat < 0 ? 0.0 : pricePerKyat;
    final baseWeight = toKyatWeight(kyat: kyat, pae: pae, yway: yway);
    final wastageWeight = toKyatWeight(
      kyat: 0,
      pae: wastagePae < 0 ? 0 : wastagePae.floor(),
      yway: ((wastagePae < 0 ? 0 : (wastagePae - wastagePae.floor()) * ywayPerPae)) +
          (wastageYway < 0 ? 0 : wastageYway),
    );

    final goldValue = (baseWeight * safePrice).round();
    final wastageValue = (wastageWeight * safePrice).round();
    final safeMakingFee = makingFeeMmk < 0 ? 0 : makingFeeMmk.round();

    return GoldCalculationResult(
      totalKyatWeight: baseWeight,
      wastageKyatWeight: wastageWeight,
      goldValueMmk: goldValue,
      wastageValueMmk: wastageValue,
      makingFeeMmk: safeMakingFee,
      totalMmk: goldValue + wastageValue + safeMakingFee,
    );
  }

  /// Calculates flat monthly interest (retail) OR reducing-balance EMI (bank/long-term)
  /// installments, including down payment totals and annual amortization summaries.
  static InstallmentResult calculateInstallment({
    required double principal,
    required double downPayment,
    required double monthlyFlatInterestPercent,
    required int months,
    bool reducingBalance = false,
  }) {
    final safePrincipal = principal < 0 ? 0.0 : principal;
    final safeDown = downPayment < 0
        ? 0.0
        : (downPayment > safePrincipal ? safePrincipal : downPayment);
    final financed = safePrincipal - safeDown;
    final safeMonths = months <= 0 ? 1 : months.clamp(1, 360);
    final safeRate =
        monthlyFlatInterestPercent < 0 ? 0.0 : monthlyFlatInterestPercent;
    final monthlyRate = safeRate / 100.0;

    final double monthly;
    final double totalInterest;
    final double totalPayable;
    final yearlyRows = <InstallmentYearSummary>[];

    if (reducingBalance && monthlyRate > 0 && financed > 0) {
      final factor = math.pow(1.0 + monthlyRate, safeMonths).toDouble();
      monthly = financed * (monthlyRate * factor) / (factor - 1.0);
      totalPayable = monthly * safeMonths;
      totalInterest = totalPayable - financed;

      var remaining = financed;
      var yearIndex = 1;
      var monthsInYear = 0;
      var yearPrincipal = 0.0;
      var yearInterest = 0.0;

      for (var m = 1; m <= safeMonths; m++) {
        final interestThisMonth = remaining * monthlyRate;
        final principalThisMonth =
            math.min(remaining, math.max(0.0, monthly - interestThisMonth));
        remaining = math.max(0.0, remaining - principalThisMonth);
        yearPrincipal += principalThisMonth;
        yearInterest += interestThisMonth;
        monthsInYear++;

        if (monthsInYear == 12 || m == safeMonths) {
          yearlyRows.add(
            InstallmentYearSummary(
              yearIndex: yearIndex,
              monthsCount: monthsInYear,
              principalPaidMmk: yearPrincipal.round(),
              interestPaidMmk: yearInterest.round(),
              remainingBalanceMmk: remaining.round(),
            ),
          );
          yearIndex++;
          monthsInYear = 0;
          yearPrincipal = 0.0;
          yearInterest = 0.0;
        }
      }
    } else {
      totalInterest = financed * monthlyRate * safeMonths;
      totalPayable = financed + totalInterest;
      monthly = totalPayable / safeMonths;

      final monthlyPrincipal = financed / safeMonths;
      final monthlyInterest = financed * monthlyRate;
      var remaining = financed;
      var yearIndex = 1;
      var monthsInYear = 0;
      var yearPrincipal = 0.0;
      var yearInterest = 0.0;

      for (var m = 1; m <= safeMonths; m++) {
        remaining = math.max(0.0, remaining - monthlyPrincipal);
        yearPrincipal += monthlyPrincipal;
        yearInterest += monthlyInterest;
        monthsInYear++;

        if (monthsInYear == 12 || m == safeMonths) {
          yearlyRows.add(
            InstallmentYearSummary(
              yearIndex: yearIndex,
              monthsCount: monthsInYear,
              principalPaidMmk: yearPrincipal.round(),
              interestPaidMmk: yearInterest.round(),
              remainingBalanceMmk: m == safeMonths ? 0 : remaining.round(),
            ),
          );
          yearIndex++;
          monthsInYear = 0;
          yearPrincipal = 0.0;
          yearInterest = 0.0;
        }
      }
    }

    final downInt = safeDown.round();
    final payableInt = totalPayable.round();
    return InstallmentResult(
      downPayment: downInt,
      financedAmount: financed.round(),
      monthlyPayment: monthly.round(),
      totalInterest: totalInterest.round(),
      totalPayable: payableInt,
      totalWithDownPayment: downInt + payableInt,
      months: safeMonths,
      isReducingBalance: reducingBalance,
      yearlyBreakdown: yearlyRows,
    );
  }

  /// Converts between MMK and a foreign currency using [rateMmkPerUnit].
  static double convertCurrency({
    required double amount,
    required double rateMmkPerUnit,
    required bool toMmk,
  }) {
    if (amount <= 0 || rateMmkPerUnit <= 0) return 0;
    return toMmk ? amount * rateMmkPerUnit : amount / rateMmkPerUnit;
  }
}
