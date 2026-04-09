import '../entities/simulation_models.dart';

class UvOptimizer {
  const UvOptimizer();

  SimulationResult optimize(SimulationInput input) {
    _validateInput(input);

    if (input.calculationMode != CalculationMode.perDayTotal) {
      throw UnsupportedError(
        'Only CalculationMode.perDayTotal is supported for now.',
      );
    }

    final tiers = _normalizeTiers(input.tiers);

    if (input.balance <= 0 || input.remainingDays <= 0) {
      return const SimulationResult(
        totalCommission: 0,
        usedBalance: 0,
        remainingBalance: 0,
        dailyAllocations: <DailyAllocation>[],
        strategyLabel: 'Aucune allocation',
        explanation:
            'Aucune allocation possible avec un solde nul ou aucun jour restant.',
      );
    }

    final candidates = _buildCandidates(
      balance: input.balance,
      tiers: tiers,
      maxTransactionsPerDay: input.maxTransactionsPerDay,
    );

    if (candidates.isEmpty) {
      return SimulationResult(
        totalCommission: 0,
        usedBalance: 0,
        remainingBalance: input.balance,
        dailyAllocations: const <DailyAllocation>[],
        strategyLabel: 'Aucun palier atteignable',
        explanation:
            'Le solde disponible ne permet d’atteindre aucun palier journalier valide.',
      );
    }

    final maxDays = input.remainingDays;
    final dp = List<Map<int, _PlanState>>.generate(
      maxDays + 1,
      (_) => <int, _PlanState>{},
    );
    final parent = List<Map<int, _ParentChoice>>.generate(
      maxDays + 1,
      (_) => <int, _ParentChoice>{},
    );

    dp[0][input.balance] = const _PlanState(
      totalCommission: 0,
      usedBalance: 0,
      usedDays: 0,
      allocations: <_CandidateDay>[],
    );

    for (var day = 1; day <= maxDays; day++) {
      for (final entry in dp[day - 1].entries) {
        final remainingBalance = entry.key;
        final currentState = entry.value;

        _putState(
          bucket: dp[day],
          remainingBalance: remainingBalance,
          candidateState: currentState,
          parentBucket: parent[day],
          choice: const _ParentChoice.skip(),
        );

        for (var i = 0; i < candidates.length; i++) {
          final candidate = candidates[i];
          if (candidate.amount > remainingBalance) {
            continue;
          }

          final nextRemaining = remainingBalance - candidate.amount;
          final nextState = _PlanState(
            totalCommission:
                currentState.totalCommission + candidate.commission,
            usedBalance: currentState.usedBalance + candidate.amount,
            usedDays: currentState.usedDays + 1,
            allocations: <_CandidateDay>[
              ...currentState.allocations,
              candidate,
            ],
          );

          _putState(
            bucket: dp[day],
            remainingBalance: nextRemaining,
            candidateState: nextState,
            parentBucket: parent[day],
            choice: _ParentChoice(
              previousRemainingBalance: remainingBalance,
              candidateIndex: i,
            ),
          );
        }
      }
    }

    _PlanState? bestState;
    var bestRemaining = input.balance;
    var bestDay = 0;

    for (var day = 0; day <= maxDays; day++) {
      for (final entry in dp[day].entries) {
        final remaining = entry.key;
        final state = entry.value;

        if (bestState == null || state.isBetterThan(bestState)) {
          bestState = state;
          bestRemaining = remaining;
          bestDay = day;
          continue;
        }

        if (bestState != null &&
            state.totalCommission == bestState.totalCommission &&
            state.usedBalance == bestState.usedBalance &&
            state.usedDays == bestState.usedDays &&
            remaining < bestRemaining) {
          bestState = state;
          bestRemaining = remaining;
          bestDay = day;
        }
      }
    }

    if (bestState == null || bestState.totalCommission == 0) {
      return SimulationResult(
        totalCommission: 0,
        usedBalance: 0,
        remainingBalance: input.balance,
        dailyAllocations: const <DailyAllocation>[],
        strategyLabel: 'Aucune stratégie rentable',
        explanation:
            'Aucune stratégie journalière rentable n’a été trouvée pour ce solde sur la période restante.',
      );
    }

    final selectedCandidates = _reconstructPlan(
      day: bestDay,
      remainingBalance: bestRemaining,
      parent: parent,
      candidates: candidates,
    );

    final expandedCandidates = _expandWithinTierBounds(
      selectedCandidates,
      totalBalance: input.balance,
    );

    final dailyAllocations = <DailyAllocation>[
      for (var i = 0; i < expandedCandidates.length; i++)
        DailyAllocation(
          dayIndex: i + 1,
          totalAmountUsed: expandedCandidates[i].amount,
          totalCommission: expandedCandidates[i].commission,
          transactions: <TransactionPlan>[
            TransactionPlan(
              amount: expandedCandidates[i].amount,
              commission: expandedCandidates[i].commission,
              dayIndex: i + 1,
              tierIndex: expandedCandidates[i].tierIndex,
              reason: 'Allocation journalière optimale',
            ),
          ],
          tierIndex: expandedCandidates[i].tierIndex,
          tierLower: expandedCandidates[i].lower,
          tierUpper: expandedCandidates[i].upper,
        ),
    ];

    final usedBalance = dailyAllocations.fold<int>(
      0,
      (sum, item) => sum + item.totalAmountUsed,
    );
    final totalCommission = dailyAllocations.fold<int>(
      0,
      (sum, item) => sum + item.totalCommission,
    );
    final remainingBalance = input.balance - usedBalance;

    return SimulationResult(
      totalCommission: totalCommission,
      usedBalance: usedBalance,
      remainingBalance: remainingBalance,
      dailyAllocations: dailyAllocations,
      strategyLabel: _buildStrategyLabel(dailyAllocations),
      explanation: _buildExplanation(
        input: input,
        allocations: dailyAllocations,
        totalCommission: totalCommission,
        usedBalance: usedBalance,
        remainingBalance: remainingBalance,
      ),
      optimizationSummary: _buildOptimizationSummary(
        allocations: dailyAllocations,
        totalCommission: totalCommission,
        usedBalance: usedBalance,
        remainingBalance: remainingBalance,
      ),
    );
  }

  void _validateInput(SimulationInput input) {
    if (input.balance < 0) {
      throw ArgumentError.value(
        input.balance,
        'balance',
        'Must be greater than or equal to 0.',
      );
    }

    if (input.remainingDays < 0) {
      throw ArgumentError.value(
        input.remainingDays,
        'remainingDays',
        'Must be greater than or equal to 0.',
      );
    }

    final maxTransactionsPerDay = input.maxTransactionsPerDay;
    if (maxTransactionsPerDay != null && maxTransactionsPerDay < 0) {
      throw ArgumentError.value(
        maxTransactionsPerDay,
        'maxTransactionsPerDay',
        'Must be greater than or equal to 0 when provided.',
      );
    }
  }

  List<Tier> _normalizeTiers(List<Tier> tiers) {
    if (tiers.isEmpty) {
      throw ArgumentError('At least one tier is required.');
    }

    final sorted = List<Tier>.from(tiers)
      ..sort((a, b) => a.lower.compareTo(b.lower));

    int? previousUpper;
    for (final tier in sorted) {
      if (tier.lower <= 0) {
        throw ArgumentError('Tier lower bound must be greater than 0.');
      }

      if (tier.upper != null && tier.upper! < tier.lower) {
        throw ArgumentError('Tier upper bound must be >= lower bound.');
      }

      if (tier.commission < 0) {
        throw ArgumentError('Tier commission must be >= 0.');
      }

      if (previousUpper != null && tier.lower <= previousUpper) {
        throw ArgumentError('Tier ranges must not overlap.');
      }

      previousUpper = tier.upper ?? (1 << 62);
    }

    return sorted;
  }

  List<_CandidateDay> _buildCandidates({
    required int balance,
    required List<Tier> tiers,
    required int? maxTransactionsPerDay,
  }) {
    if (maxTransactionsPerDay != null && maxTransactionsPerDay <= 0) {
      return const <_CandidateDay>[];
    }

    final rawCandidates = <_CandidateDay>[];

    for (var i = 0; i < tiers.length; i++) {
      final tier = tiers[i];
      if (tier.lower > balance) {
        continue;
      }

      rawCandidates.add(
        _CandidateDay(
          amount: tier.lower,
          commission: tier.commission,
          tierIndex: i,
          lower: tier.lower,
          upper: tier.upper,
        ),
      );
    }

    return _removeDominatedCandidates(rawCandidates);
  }

  List<_CandidateDay> _removeDominatedCandidates(
    List<_CandidateDay> candidates,
  ) {
    final result = <_CandidateDay>[];

    for (final candidate in candidates) {
      var dominated = false;

      for (final other in candidates) {
        if (identical(candidate, other)) {
          continue;
        }

        final noWorseSpend = other.amount <= candidate.amount;
        final noWorseCommission = other.commission >= candidate.commission;
        final strictlyBetter =
            other.amount < candidate.amount ||
            other.commission > candidate.commission;

        if (noWorseSpend && noWorseCommission && strictlyBetter) {
          dominated = true;
          break;
        }
      }

      if (!dominated) {
        result.add(candidate);
      }
    }

    result.sort((a, b) {
      final byAmount = a.amount.compareTo(b.amount);
      if (byAmount != 0) {
        return byAmount;
      }
      return a.tierIndex.compareTo(b.tierIndex);
    });

    return result;
  }

  void _putState({
    required Map<int, _PlanState> bucket,
    required int remainingBalance,
    required _PlanState candidateState,
    required Map<int, _ParentChoice> parentBucket,
    required _ParentChoice choice,
  }) {
    final current = bucket[remainingBalance];
    if (current == null || candidateState.isBetterThan(current)) {
      bucket[remainingBalance] = candidateState;
      parentBucket[remainingBalance] = choice;
    }
  }

  List<_CandidateDay> _reconstructPlan({
    required int day,
    required int remainingBalance,
    required List<Map<int, _ParentChoice>> parent,
    required List<_CandidateDay> candidates,
  }) {
    final reversed = <_CandidateDay>[];
    var currentDay = day;
    var currentRemaining = remainingBalance;

    while (currentDay > 0) {
      final choice = parent[currentDay][currentRemaining];
      if (choice == null) {
        break;
      }

      if (!choice.isSkip && choice.candidateIndex != null) {
        reversed.add(candidates[choice.candidateIndex!]);
        currentRemaining = choice.previousRemainingBalance!;
      }

      currentDay--;
    }

    return reversed.reversed.toList();
  }

  List<_CandidateDay> _expandWithinTierBounds(
    List<_CandidateDay> basePlan, {
    required int totalBalance,
  }) {
    final expanded = basePlan
        .map(
          (candidate) => _CandidateDay(
            amount: candidate.amount,
            commission: candidate.commission,
            tierIndex: candidate.tierIndex,
            lower: candidate.lower,
            upper: candidate.upper,
          ),
        )
        .toList();

    var leftover =
        totalBalance - expanded.fold<int>(0, (sum, item) => sum + item.amount);

    expanded.sort((a, b) {
      final roomA = (a.upper ?? totalBalance) - a.amount;
      final roomB = (b.upper ?? totalBalance) - b.amount;
      return roomB.compareTo(roomA);
    });

    for (var i = 0; i < expanded.length && leftover > 0; i++) {
      final current = expanded[i];
      final upperBound = current.upper ?? totalBalance;
      final room = upperBound - current.amount;

      if (room <= 0) {
        continue;
      }

      final add = leftover < room ? leftover : room;
      expanded[i] = _CandidateDay(
        amount: current.amount + add,
        commission: current.commission,
        tierIndex: current.tierIndex,
        lower: current.lower,
        upper: current.upper,
      );
      leftover -= add;
    }

    expanded.sort((a, b) {
      final byAmount = b.amount.compareTo(a.amount);
      if (byAmount != 0) {
        return byAmount;
      }
      return a.tierIndex.compareTo(b.tierIndex);
    });

    return expanded;
  }

  String _buildStrategyLabel(List<DailyAllocation> allocations) {
    if (allocations.isEmpty) {
      return 'Aucune allocation';
    }

    if (allocations.length == 1) {
      return 'Stratégie concentrée sur 1 jour';
    }

    return 'Stratégie répartie sur ${allocations.length} jours';
  }

  String _buildExplanation({
    required SimulationInput input,
    required List<DailyAllocation> allocations,
    required int totalCommission,
    required int usedBalance,
    required int remainingBalance,
  }) {
    if (allocations.isEmpty) {
      return 'Aucune allocation recommandée.';
    }

    final buffer = StringBuffer();
    buffer.write(
      'Plan mensuel optimisé sur ${input.remainingDays} jour(s) restant(s). ',
    );
    buffer.write(
      '${allocations.length} jour(s) utilisé(s), '
      '$usedBalance ${input.currencyLabel} alloués, '
      '$totalCommission de commission estimée',
    );

    if (remainingBalance > 0) {
      buffer.write(
        ', avec $remainingBalance ${input.currencyLabel} non utilisés',
      );
    }

    buffer.write('. Répartition retenue : ');

    for (var i = 0; i < allocations.length; i++) {
      final allocation = allocations[i];
      if (i > 0) {
        buffer.write(' | ');
      }
      buffer.write(
        'J${allocation.dayIndex}: ${allocation.totalAmountUsed} → ${allocation.totalCommission}',
      );
    }

    return buffer.toString();
  }

  String _buildOptimizationSummary({
    required List<DailyAllocation> allocations,
    required int totalCommission,
    required int usedBalance,
    required int remainingBalance,
  }) {
    final transactionCount = allocations.fold<int>(
      0,
      (sum, item) => sum + item.transactions.length,
    );

    return 'Commission maximale retenue: $totalCommission. '
        'Solde utilisé: $usedBalance. '
        'Solde restant: $remainingBalance. '
        'Jours retenus: ${allocations.length}. '
        'Transactions recommandées: $transactionCount.';
  }
}

class _CandidateDay {
  const _CandidateDay({
    required this.amount,
    required this.commission,
    required this.tierIndex,
    required this.lower,
    required this.upper,
  });

  final int amount;
  final int commission;
  final int tierIndex;
  final int lower;
  final int? upper;
}

class _PlanState {
  const _PlanState({
    required this.totalCommission,
    required this.usedBalance,
    required this.usedDays,
    required this.allocations,
  });

  final int totalCommission;
  final int usedBalance;
  final int usedDays;
  final List<_CandidateDay> allocations;

  bool isBetterThan(_PlanState other) {
    if (totalCommission != other.totalCommission) {
      return totalCommission > other.totalCommission;
    }
    if (usedBalance != other.usedBalance) {
      return usedBalance > other.usedBalance;
    }
    return usedDays < other.usedDays;
  }
}

class _ParentChoice {
  const _ParentChoice({
    required this.previousRemainingBalance,
    required this.candidateIndex,
  }) : isSkip = false;

  const _ParentChoice.skip()
    : previousRemainingBalance = null,
      candidateIndex = null,
      isSkip = true;

  final int? previousRemainingBalance;
  final int? candidateIndex;
  final bool isSkip;
}
