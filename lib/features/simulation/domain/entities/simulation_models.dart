enum CalculationMode { perDayTotal, perTransaction }

class Tier {
  const Tier({
    required this.lower,
    required this.upper,
    required this.commission,
  });

  final int lower;
  final int? upper;
  final int commission;

  bool get isUnlimited => upper == null;

  bool contains(int amount) {
    if (amount < lower) {
      return false;
    }

    final max = upper;
    if (max == null) {
      return true;
    }

    return amount <= max;
  }

  int get effectiveUpper => upper ?? (1 << 62);

  Tier copyWith({
    int? lower,
    int? upper,
    int? commission,
    bool clearUpper = false,
  }) {
    return Tier(
      lower: lower ?? this.lower,
      upper: clearUpper ? null : (upper ?? this.upper),
      commission: commission ?? this.commission,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'lower': lower,
      'upper': upper,
      'commission': commission,
    };
  }

  factory Tier.fromJson(Map<String, dynamic> json) {
    return Tier(
      lower: json['lower'] as int? ?? 0,
      upper: json['upper'] as int?,
      commission: json['commission'] as int? ?? 0,
    );
  }

  @override
  String toString() {
    return 'Tier(lower: $lower, upper: $upper, commission: $commission)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is Tier &&
            runtimeType == other.runtimeType &&
            lower == other.lower &&
            upper == other.upper &&
            commission == other.commission;
  }

  @override
  int get hashCode => Object.hash(lower, upper, commission);
}

const List<Tier> defaultTiers = <Tier>[
  Tier(lower: 1, upper: 9_995, commission: 50),
  Tier(lower: 10_000, upper: 99_995, commission: 225),
  Tier(lower: 100_000, upper: 174_995, commission: 650),
  Tier(lower: 175_000, upper: 249_995, commission: 1_075),
  Tier(lower: 250_000, upper: 599_995, commission: 1_450),
  Tier(lower: 600_000, upper: 999_995, commission: 2_250),
  Tier(lower: 1_000_000, upper: 1_499_995, commission: 3_300),
  Tier(lower: 1_500_000, upper: 1_999_995, commission: 3_820),
  Tier(lower: 2_000_000, upper: 2_999_995, commission: 4_340),
  Tier(lower: 3_000_000, upper: 3_999_995, commission: 5_200),
  Tier(lower: 4_000_000, upper: 4_999_995, commission: 6_060),
  Tier(lower: 5_000_000, upper: 5_999_995, commission: 6_920),
  Tier(lower: 6_000_000, upper: 6_999_995, commission: 7_780),
  Tier(lower: 7_000_000, upper: 7_999_995, commission: 8_640),
  Tier(lower: 8_000_000, upper: 8_999_995, commission: 9_500),
  Tier(lower: 9_000_000, upper: 9_999_995, commission: 10_350),
  Tier(lower: 10_000_000, upper: 12_499_995, commission: 11_500),
  Tier(lower: 12_500_000, upper: 14_999_995, commission: 14_250),
  Tier(lower: 15_000_000, upper: 17_499_995, commission: 17_000),
  Tier(lower: 17_500_000, upper: 19_999_995, commission: 19_750),
  Tier(lower: 20_000_000, upper: null, commission: 22_500),
];

class SimulationInput {
  const SimulationInput({
    required this.balance,
    required this.remainingDays,
    required this.tiers,
    this.maxTransactionsPerDay,
    this.calculationMode = CalculationMode.perDayTotal,
    this.currencyLabel = 'FCFA',
  });

  final int balance;
  final int remainingDays;
  final int? maxTransactionsPerDay;
  final CalculationMode calculationMode;
  final String currencyLabel;
  final List<Tier> tiers;

  bool get hasDailyTransactionLimit =>
      maxTransactionsPerDay != null && maxTransactionsPerDay! > 0;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'balance': balance,
      'remainingDays': remainingDays,
      'maxTransactionsPerDay': maxTransactionsPerDay,
      'calculationMode': calculationMode.name,
      'currencyLabel': currencyLabel,
      'tiers': tiers.map((tier) => tier.toJson()).toList(),
    };
  }

  factory SimulationInput.fromJson(Map<String, dynamic> json) {
    final rawTiers = json['tiers'] as List<dynamic>? ?? const <dynamic>[];

    return SimulationInput(
      balance: json['balance'] as int? ?? 0,
      remainingDays: json['remainingDays'] as int? ?? 0,
      maxTransactionsPerDay: json['maxTransactionsPerDay'] as int?,
      calculationMode: CalculationMode.values.firstWhere(
        (mode) => mode.name == json['calculationMode'],
        orElse: () => CalculationMode.perDayTotal,
      ),
      currencyLabel: json['currencyLabel'] as String? ?? 'FCFA',
      tiers: rawTiers
          .map((item) => Tier.fromJson(item as Map<String, dynamic>))
          .toList(),
    );
  }

  SimulationInput copyWith({
    int? balance,
    int? remainingDays,
    int? maxTransactionsPerDay,
    bool clearMaxTransactionsPerDay = false,
    CalculationMode? calculationMode,
    String? currencyLabel,
    List<Tier>? tiers,
  }) {
    return SimulationInput(
      balance: balance ?? this.balance,
      remainingDays: remainingDays ?? this.remainingDays,
      maxTransactionsPerDay: clearMaxTransactionsPerDay
          ? null
          : (maxTransactionsPerDay ?? this.maxTransactionsPerDay),
      calculationMode: calculationMode ?? this.calculationMode,
      currencyLabel: currencyLabel ?? this.currencyLabel,
      tiers: tiers ?? this.tiers,
    );
  }

  @override
  String toString() {
    return 'SimulationInput('
        'balance: $balance, '
        'remainingDays: $remainingDays, '
        'maxTransactionsPerDay: $maxTransactionsPerDay, '
        'calculationMode: $calculationMode, '
        'currencyLabel: $currencyLabel, '
        'tiers: $tiers'
        ')';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is SimulationInput &&
            runtimeType == other.runtimeType &&
            balance == other.balance &&
            remainingDays == other.remainingDays &&
            maxTransactionsPerDay == other.maxTransactionsPerDay &&
            calculationMode == other.calculationMode &&
            currencyLabel == other.currencyLabel &&
            _listEquals(tiers, other.tiers);
  }

  @override
  int get hashCode => Object.hash(
    balance,
    remainingDays,
    maxTransactionsPerDay,
    calculationMode,
    currencyLabel,
    Object.hashAll(tiers),
  );
}

class TransactionPlan {
  const TransactionPlan({
    required this.amount,
    required this.commission,
    required this.dayIndex,
    this.tierIndex,
    this.reason,
  });

  final int amount;
  final int commission;
  final int dayIndex;
  final int? tierIndex;
  final String? reason;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'amount': amount,
      'commission': commission,
      'dayIndex': dayIndex,
      'tierIndex': tierIndex,
      'reason': reason,
    };
  }

  factory TransactionPlan.fromJson(Map<String, dynamic> json) {
    return TransactionPlan(
      amount: json['amount'] as int? ?? 0,
      commission: json['commission'] as int? ?? 0,
      dayIndex: json['dayIndex'] as int? ?? 0,
      tierIndex: json['tierIndex'] as int?,
      reason: json['reason'] as String?,
    );
  }

  TransactionPlan copyWith({
    int? amount,
    int? commission,
    int? dayIndex,
    int? tierIndex,
    bool clearTierIndex = false,
    String? reason,
    bool clearReason = false,
  }) {
    return TransactionPlan(
      amount: amount ?? this.amount,
      commission: commission ?? this.commission,
      dayIndex: dayIndex ?? this.dayIndex,
      tierIndex: clearTierIndex ? null : (tierIndex ?? this.tierIndex),
      reason: clearReason ? null : (reason ?? this.reason),
    );
  }

  @override
  String toString() {
    return 'TransactionPlan('
        'amount: $amount, '
        'commission: $commission, '
        'dayIndex: $dayIndex, '
        'tierIndex: $tierIndex, '
        'reason: $reason'
        ')';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is TransactionPlan &&
            runtimeType == other.runtimeType &&
            amount == other.amount &&
            commission == other.commission &&
            dayIndex == other.dayIndex &&
            tierIndex == other.tierIndex &&
            reason == other.reason;
  }

  @override
  int get hashCode =>
      Object.hash(amount, commission, dayIndex, tierIndex, reason);
}

class DailyAllocation {
  const DailyAllocation({
    required this.dayIndex,
    required this.totalAmountUsed,
    required this.totalCommission,
    required this.transactions,
    this.tierIndex,
    this.tierLower,
    this.tierUpper,
    this.unusedCapacityNote,
  });

  final int dayIndex;
  final int totalAmountUsed;
  final int totalCommission;
  final List<TransactionPlan> transactions;
  final int? tierIndex;
  final int? tierLower;
  final int? tierUpper;
  final String? unusedCapacityNote;

  bool get usesUnlimitedTier => tierUpper == null && tierLower != null;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'dayIndex': dayIndex,
      'totalAmountUsed': totalAmountUsed,
      'totalCommission': totalCommission,
      'transactions': transactions.map((item) => item.toJson()).toList(),
      'tierIndex': tierIndex,
      'tierLower': tierLower,
      'tierUpper': tierUpper,
      'unusedCapacityNote': unusedCapacityNote,
    };
  }

  factory DailyAllocation.fromJson(Map<String, dynamic> json) {
    final rawTransactions =
        json['transactions'] as List<dynamic>? ?? const <dynamic>[];

    return DailyAllocation(
      dayIndex: json['dayIndex'] as int? ?? 0,
      totalAmountUsed: json['totalAmountUsed'] as int? ?? 0,
      totalCommission: json['totalCommission'] as int? ?? 0,
      transactions: rawTransactions
          .map((item) => TransactionPlan.fromJson(item as Map<String, dynamic>))
          .toList(),
      tierIndex: json['tierIndex'] as int?,
      tierLower: json['tierLower'] as int?,
      tierUpper: json['tierUpper'] as int?,
      unusedCapacityNote: json['unusedCapacityNote'] as String?,
    );
  }

  DailyAllocation copyWith({
    int? dayIndex,
    int? totalAmountUsed,
    int? totalCommission,
    List<TransactionPlan>? transactions,
    int? tierIndex,
    bool clearTierIndex = false,
    int? tierLower,
    bool clearTierLower = false,
    int? tierUpper,
    bool clearTierUpper = false,
    String? unusedCapacityNote,
    bool clearUnusedCapacityNote = false,
  }) {
    return DailyAllocation(
      dayIndex: dayIndex ?? this.dayIndex,
      totalAmountUsed: totalAmountUsed ?? this.totalAmountUsed,
      totalCommission: totalCommission ?? this.totalCommission,
      transactions: transactions ?? this.transactions,
      tierIndex: clearTierIndex ? null : (tierIndex ?? this.tierIndex),
      tierLower: clearTierLower ? null : (tierLower ?? this.tierLower),
      tierUpper: clearTierUpper ? null : (tierUpper ?? this.tierUpper),
      unusedCapacityNote: clearUnusedCapacityNote
          ? null
          : (unusedCapacityNote ?? this.unusedCapacityNote),
    );
  }

  @override
  String toString() {
    return 'DailyAllocation('
        'dayIndex: $dayIndex, '
        'totalAmountUsed: $totalAmountUsed, '
        'totalCommission: $totalCommission, '
        'transactions: $transactions, '
        'tierIndex: $tierIndex, '
        'tierLower: $tierLower, '
        'tierUpper: $tierUpper, '
        'unusedCapacityNote: $unusedCapacityNote'
        ')';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is DailyAllocation &&
            runtimeType == other.runtimeType &&
            dayIndex == other.dayIndex &&
            totalAmountUsed == other.totalAmountUsed &&
            totalCommission == other.totalCommission &&
            tierIndex == other.tierIndex &&
            tierLower == other.tierLower &&
            tierUpper == other.tierUpper &&
            unusedCapacityNote == other.unusedCapacityNote &&
            _listEquals(transactions, other.transactions);
  }

  @override
  int get hashCode => Object.hash(
    dayIndex,
    totalAmountUsed,
    totalCommission,
    tierIndex,
    tierLower,
    tierUpper,
    unusedCapacityNote,
    Object.hashAll(transactions),
  );
}

class SimulationResult {
  const SimulationResult({
    required this.totalCommission,
    required this.usedBalance,
    required this.remainingBalance,
    required this.dailyAllocations,
    required this.strategyLabel,
    required this.explanation,
    this.optimizationSummary,
  });

  final int totalCommission;
  final int usedBalance;
  final int remainingBalance;
  final List<DailyAllocation> dailyAllocations;
  final String strategyLabel;
  final String explanation;
  final String? optimizationSummary;

  int get recommendedTransactionCount => dailyAllocations.fold<int>(
    0,
    (sum, item) => sum + item.transactions.length,
  );

  int get recommendedDayCount => dailyAllocations.length;

  bool get hasPlan => dailyAllocations.isNotEmpty;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'totalCommission': totalCommission,
      'usedBalance': usedBalance,
      'remainingBalance': remainingBalance,
      'dailyAllocations': dailyAllocations
          .map((item) => item.toJson())
          .toList(),
      'strategyLabel': strategyLabel,
      'explanation': explanation,
      'optimizationSummary': optimizationSummary,
    };
  }

  factory SimulationResult.fromJson(Map<String, dynamic> json) {
    final rawAllocations =
        json['dailyAllocations'] as List<dynamic>? ?? const <dynamic>[];

    return SimulationResult(
      totalCommission: json['totalCommission'] as int? ?? 0,
      usedBalance: json['usedBalance'] as int? ?? 0,
      remainingBalance: json['remainingBalance'] as int? ?? 0,
      dailyAllocations: rawAllocations
          .map((item) => DailyAllocation.fromJson(item as Map<String, dynamic>))
          .toList(),
      strategyLabel: json['strategyLabel'] as String? ?? '',
      explanation: json['explanation'] as String? ?? '',
      optimizationSummary: json['optimizationSummary'] as String?,
    );
  }

  SimulationResult copyWith({
    int? totalCommission,
    int? usedBalance,
    int? remainingBalance,
    List<DailyAllocation>? dailyAllocations,
    String? strategyLabel,
    String? explanation,
    String? optimizationSummary,
    bool clearOptimizationSummary = false,
  }) {
    return SimulationResult(
      totalCommission: totalCommission ?? this.totalCommission,
      usedBalance: usedBalance ?? this.usedBalance,
      remainingBalance: remainingBalance ?? this.remainingBalance,
      dailyAllocations: dailyAllocations ?? this.dailyAllocations,
      strategyLabel: strategyLabel ?? this.strategyLabel,
      explanation: explanation ?? this.explanation,
      optimizationSummary: clearOptimizationSummary
          ? null
          : (optimizationSummary ?? this.optimizationSummary),
    );
  }

  @override
  String toString() {
    return 'SimulationResult('
        'totalCommission: $totalCommission, '
        'usedBalance: $usedBalance, '
        'remainingBalance: $remainingBalance, '
        'dailyAllocations: $dailyAllocations, '
        'strategyLabel: $strategyLabel, '
        'explanation: $explanation, '
        'optimizationSummary: $optimizationSummary'
        ')';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is SimulationResult &&
            runtimeType == other.runtimeType &&
            totalCommission == other.totalCommission &&
            usedBalance == other.usedBalance &&
            remainingBalance == other.remainingBalance &&
            strategyLabel == other.strategyLabel &&
            explanation == other.explanation &&
            optimizationSummary == other.optimizationSummary &&
            _listEquals(dailyAllocations, other.dailyAllocations);
  }

  @override
  int get hashCode => Object.hash(
    totalCommission,
    usedBalance,
    remainingBalance,
    strategyLabel,
    explanation,
    optimizationSummary,
    Object.hashAll(dailyAllocations),
  );
}

bool _listEquals<T>(List<T> a, List<T> b) {
  if (identical(a, b)) {
    return true;
  }

  if (a.length != b.length) {
    return false;
  }

  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) {
      return false;
    }
  }

  return true;
}
