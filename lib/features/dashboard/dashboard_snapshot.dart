import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../core/widgets/reminder_card.dart';
import '../../core/widgets/spending_bar_chart.dart';
import '../../domain/country/currency.dart';
import '../../domain/enums.dart';

class DueItem {
  const DueItem({
    required this.kind,
    required this.progress,
    required this.status,
    this.remainingM,
    this.remainingDays,
  });

  final ReminderKind kind;
  final double progress;
  final DueStatus status;
  final int? remainingM;
  final int? remainingDays;
}

sealed class ActivityItem {
  const ActivityItem({required this.date, required this.amountMinor});

  final DateTime date;
  final int amountMinor;
}

class FuelActivity extends ActivityItem {
  const FuelActivity({
    required super.date,
    required super.amountMinor,
    required this.fuelType,
    required this.quantityMilli,
  });

  final FuelType fuelType;
  final int quantityMilli;
}

class ExpenseActivity extends ActivityItem {
  const ExpenseActivity({
    required super.date,
    required super.amountMinor,
    required this.category,
  });

  final ExpenseCategory category;
}

class FuelPrice {
  const FuelPrice({
    required this.fuelType,
    required this.priceMilli,
    required this.date,
  });

  final FuelType fuelType;
  final int priceMilli;
  final DateTime date;
}

/// Everything the dashboard shows for one vehicle.
class DashboardSnapshot {
  const DashboardSnapshot({
    required this.monthSpendMinor,
    required this.lastMonthSpendMinor,
    required this.costPerKmMinor,
    required this.kmPerLitre,
    required this.dueNext,
    required this.months,
    required this.recent,
    required this.isSample,
    this.fuelPrice,
  });

  final int monthSpendMinor;
  final int lastMonthSpendMinor;
  final double costPerKmMinor;
  final double kmPerLitre;
  final List<DueItem> dueNext;
  final List<MonthSpend> months;
  final List<ActivityItem> recent;
  final FuelPrice? fuelPrice;

  /// True until Week 3 replaces sample numbers with real calculations.
  final bool isSample;

  bool get isEmpty => recent.isEmpty && monthSpendMinor == 0;

  double get changeRatio => lastMonthSpendMinor == 0
      ? 0
      : (monthSpendMinor - lastMonthSpendMinor) / lastMonthSpendMinor;

  /// Plausible sample numbers in Pakistani rupees, scaled roughly into other
  /// currencies. Shown with a "Sample data" badge.
  factory DashboardSnapshot.sample({
    required DateTime now,
    required CurrencyInfo currency,
  }) {
    final rate = _samplePerRupee[currency.code] ?? 1;
    int money(int rupees) => currency.toMinor(rupees * rate);
    DateTime daysAgo(int days) => now.subtract(Duration(days: days));
    DateTime monthsAgo(int months) => DateTime(now.year, now.month - months);

    const fuelByMonth = [12100, 13400, 11800, 14200, 13050, 15200];
    const otherByMonth = [3200, 1100, 6500, 2000, 4030, 3250];

    return DashboardSnapshot(
      monthSpendMinor: money(18450),
      lastMonthSpendMinor: money(17080),
      costPerKmMinor: money(1420) / 100,
      kmPerLitre: 13.8,
      dueNext: const [
        DueItem(
          kind: ReminderKind.oilChange,
          progress: 0.94,
          status: DueStatus.dueSoon,
          remainingM: 320 * 1000,
        ),
        DueItem(
          kind: ReminderKind.tokenTax,
          progress: 0.7,
          status: DueStatus.ok,
          remainingDays: 12,
        ),
        DueItem(
          kind: ReminderKind.insurance,
          progress: 1,
          status: DueStatus.overdue,
        ),
      ],
      months: [
        for (var i = 0; i < 6; i++)
          MonthSpend(
            month: monthsAgo(5 - i),
            fuelMinor: money(fuelByMonth[i]),
            otherMinor: money(otherByMonth[i]),
          ),
      ],
      recent: [
        FuelActivity(
          date: daysAgo(1),
          amountMinor: money(8320),
          fuelType: FuelType.petrol,
          quantityMilli: 30500,
        ),
        ExpenseActivity(
          date: daysAgo(3),
          amountMinor: money(200),
          category: ExpenseCategory.parking,
        ),
        ExpenseActivity(
          date: daysAgo(6),
          amountMinor: money(4500),
          category: ExpenseCategory.service,
        ),
        FuelActivity(
          date: daysAgo(9),
          amountMinor: money(7650),
          fuelType: FuelType.petrol,
          quantityMilli: 28100,
        ),
        ExpenseActivity(
          date: daysAgo(12),
          amountMinor: money(450),
          category: ExpenseCategory.toll,
        ),
      ],
      fuelPrice: FuelPrice(
        fuelType: FuelType.petrol,
        priceMilli: (272.89 * rate * 1000).round(),
        date: daysAgo(4),
      ),
      isSample: true,
    );
  }

  static const _samplePerRupee = {
    'PKR': 1.0,
    'AED': 0.0132,
    'SAR': 0.0135,
    'QAR': 0.0131,
    'KWD': 0.0011,
    'OMR': 0.00138,
    'BHD': 0.00135,
    'GBP': 0.0028,
    'EUR': 0.0033,
    'USD': 0.0036,
    'CAD': 0.0049,
    'AUD': 0.0055,
  };
}

/// Week 1 serves sample numbers; Week 3 builds the real queries behind this.
final dashboardSnapshotProvider = Provider<DashboardSnapshot>((ref) {
  final formatters = ref.watch(formattersProvider);
  return DashboardSnapshot.sample(
    now: ref.watch(clockProvider)(),
    currency: formatters.currency,
  );
});
