import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/formatters/amount_formatter.dart';
import '../../domain/entities/simulation_models.dart';
import '../../domain/entities/tier.dart';
import '../../domain/services/uv_optimizer.dart';

class SimulationPage extends StatefulWidget {
  const SimulationPage({super.key});

  @override
  State<SimulationPage> createState() => _SimulationPageState();
}

class _SimulationPageState extends State<SimulationPage> {
  final _formKey = GlobalKey<FormState>();
  final _optimizer = const UvOptimizer();

  final _balanceController = TextEditingController();
  final _daysController = TextEditingController();
  final _maxTransactionsController = TextEditingController();

  SimulationResult? _result;
  String? _generalError;
  bool _isCalculating = false;
  CalculationMode _mode = CalculationMode.perDayTotal;

  @override
  void dispose() {
    _balanceController.dispose();
    _daysController.dispose();
    _maxTransactionsController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final form = _formKey.currentState;
    if (form == null || !form.validate()) {
      setState(() {
        _generalError = null;
      });
      return;
    }

    final balance = _parsePositiveInt(_balanceController.text);
    final remainingDays = _parsePositiveInt(_daysController.text);
    final maxTransactionsPerDay = _parseOptionalPositiveInt(
      _maxTransactionsController.text,
    );

    if (balance == null || remainingDays == null) {
      setState(() {
        _result = null;
        _generalError =
            'Les champs saisis sont invalides. Vérifie les montants puis réessaie.';
      });
      return;
    }

    final input = SimulationInput(
      balance: balance,
      remainingDays: remainingDays,
      maxTransactionsPerDay: maxTransactionsPerDay,
      calculationMode: _mode,
      currencyLabel: 'UV',
      tiers: defaultTiers,
    );

    setState(() {
      _isCalculating = true;
      _generalError = null;
    });

    try {
      await Future<void>.delayed(const Duration(milliseconds: 120));
      final result = _optimizer.optimize(input);

      if (!mounted) {
        return;
      }

      setState(() {
        _result = result;
        _generalError = null;
        _isCalculating = false;
      });
    } catch (error) {
      if (!mounted) {
        return;
      }

      setState(() {
        _result = null;
        _generalError = 'Le calcul a échoué. Vérifie les données des paliers.';
        _isCalculating = false;
      });
    }
  }

  int? _parsePositiveInt(String raw) {
    final normalized = raw.replaceAll(' ', '').trim();
    if (normalized.isEmpty) {
      return null;
    }

    final value = int.tryParse(normalized);
    if (value == null || value <= 0) {
      return null;
    }

    return value;
  }

  int? _parseOptionalPositiveInt(String raw) {
    final normalized = raw.replaceAll(' ', '').trim();
    if (normalized.isEmpty) {
      return null;
    }

    final value = int.tryParse(normalized);
    if (value == null || value <= 0) {
      return null;
    }

    return value;
  }

  String? _validateRequiredPositiveInt(
    String? value, {
    required String emptyMessage,
    required String invalidMessage,
  }) {
    final normalized = (value ?? '').replaceAll(' ', '').trim();

    if (normalized.isEmpty) {
      return emptyMessage;
    }

    final parsed = int.tryParse(normalized);
    if (parsed == null || parsed <= 0) {
      return invalidMessage;
    }

    return null;
  }

  String? _validateOptionalPositiveInt(
    String? value, {
    required String invalidMessage,
  }) {
    final normalized = (value ?? '').replaceAll(' ', '').trim();

    if (normalized.isEmpty) {
      return null;
    }

    final parsed = int.tryParse(normalized);
    if (parsed == null || parsed <= 0) {
      return invalidMessage;
    }

    return null;
  }

  @override
  Widget build(BuildContext context) {
    final result = _result;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Planner UV')),
      body: SafeArea(
        child: GestureDetector(
          onTap: () => FocusScope.of(context).unfocus(),
          child: CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    const _HeroCard(),
                    const SizedBox(height: 16),
                    _SectionCard(
                      title: 'Simulation',
                      subtitle:
                          'Entre ton solde UV restant, le nombre de jours restants du mois, puis lance l’optimisation.',
                      child: Form(
                        key: _formKey,
                        child: Column(
                          children: [
                            _LabeledField(
                              label: 'Solde actuel en UV',
                              hintText: 'Ex: 500000',
                              controller: _balanceController,
                              keyboardType: TextInputType.number,
                              inputFormatters: [
                                FilteringTextInputFormatter.allow(
                                  RegExp(r'[0-9 ]'),
                                ),
                              ],
                              validator: (value) =>
                                  _validateRequiredPositiveInt(
                                    value,
                                    emptyMessage: 'Entre ton solde UV.',
                                    invalidMessage:
                                        'Le solde doit être un entier positif.',
                                  ),
                            ),
                            const SizedBox(height: 14),
                            _LabeledField(
                              label: 'Jours restants',
                              hintText: 'Ex: 12',
                              controller: _daysController,
                              keyboardType: TextInputType.number,
                              inputFormatters: [
                                FilteringTextInputFormatter.allow(
                                  RegExp(r'[0-9 ]'),
                                ),
                              ],
                              validator: (value) => _validateRequiredPositiveInt(
                                value,
                                emptyMessage:
                                    'Entre le nombre de jours restants.',
                                invalidMessage:
                                    'Le nombre de jours doit être supérieur à 0.',
                              ),
                            ),
                            const SizedBox(height: 14),
                            _LabeledField(
                              label: 'Transactions max par jour (optionnel)',
                              hintText: 'Ex: 3',
                              controller: _maxTransactionsController,
                              keyboardType: TextInputType.number,
                              inputFormatters: [
                                FilteringTextInputFormatter.allow(
                                  RegExp(r'[0-9 ]'),
                                ),
                              ],
                              validator: (value) => _validateOptionalPositiveInt(
                                value,
                                invalidMessage:
                                    'La limite quotidienne doit être un entier positif.',
                              ),
                            ),
                            const SizedBox(height: 14),
                            _ModeSelector(
                              value: _mode,
                              onChanged: (value) {
                                if (value == null) {
                                  return;
                                }
                                setState(() {
                                  _mode = value;
                                });
                              },
                            ),
                            if (_generalError != null) ...[
                              const SizedBox(height: 14),
                              _InlineMessage(message: _generalError!),
                            ],
                            const SizedBox(height: 18),
                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton(
                                onPressed: _isCalculating ? null : _submit,
                                child: AnimatedSwitcher(
                                  duration: const Duration(milliseconds: 180),
                                  child: _isCalculating
                                      ? const SizedBox(
                                          key: ValueKey('loading'),
                                          width: 18,
                                          height: 18,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2.2,
                                            valueColor:
                                                AlwaysStoppedAnimation<Color>(
                                                  Colors.white,
                                                ),
                                          ),
                                        )
                                      : const Text(
                                          'Optimiser',
                                          key: ValueKey('label'),
                                        ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    _SectionCard(
                      title: 'Règle métier',
                      subtitle:
                          'Le moteur suit la règle confirmée du README : commission sur le total cumulé journalier.',
                      child: const _RulesSummary(),
                    ),
                    const SizedBox(height: 16),
                    if (result == null)
                      const _EmptyResultCard()
                    else ...[
                      _ResultSummaryCard(result: result),
                      const SizedBox(height: 16),
                      _DailyPlanCard(result: result),
                    ],
                    const SizedBox(height: 16),
                    _SectionCard(
                      title: 'Aperçu des paliers',
                      subtitle:
                          'Barème officiel chargé comme configuration initiale.',
                      child: _TierPreviewList(tiers: defaultTiers),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Interface simple branchée au moteur de domaine, prête à évoluer vers historique, paramètres et gestion des paliers.',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodySmall,
                    ),
                  ]),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HeroCard extends StatelessWidget {
  const _HeroCard();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: Colors.black,
        borderRadius: BorderRadius.circular(28),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Optimiser le solde restant du mois',
            style: theme.textTheme.headlineMedium?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'Le solde saisi correspond au montant UV restant à consommer sur les jours restants du mois courant. La commission est calculée uniquement sur le total journalier cumulé.',
            style: theme.textTheme.bodyMedium?.copyWith(color: Colors.white70),
          ),
        ],
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.title,
    required this.subtitle,
    required this.child,
  });

  final String title;
  final String subtitle;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 18, 18, 18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: theme.textTheme.titleLarge),
            const SizedBox(height: 6),
            Text(subtitle, style: theme.textTheme.bodySmall),
            const SizedBox(height: 18),
            child,
          ],
        ),
      ),
    );
  }
}

class _LabeledField extends StatelessWidget {
  const _LabeledField({
    required this.label,
    required this.hintText,
    required this.controller,
    required this.validator,
    this.keyboardType,
    this.inputFormatters,
  });

  final String label;
  final String hintText;
  final TextEditingController controller;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final String? Function(String?) validator;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: Theme.of(context).textTheme.labelLarge),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          inputFormatters: inputFormatters,
          validator: validator,
          decoration: InputDecoration(hintText: hintText),
        ),
      ],
    );
  }
}

class _ModeSelector extends StatelessWidget {
  const _ModeSelector({required this.value, required this.onChanged});

  final CalculationMode value;
  final ValueChanged<CalculationMode?> onChanged;

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<CalculationMode>(
      initialValue: value,
      onChanged: onChanged,
      decoration: const InputDecoration(labelText: 'Mode de calcul'),
      items: const [
        DropdownMenuItem(
          value: CalculationMode.perDayTotal,
          child: Text('Commission sur total cumulé du jour'),
        ),
        DropdownMenuItem(
          value: CalculationMode.perTransaction,
          child: Text('Par transaction (futur)'),
        ),
      ],
    );
  }
}

class _InlineMessage extends StatelessWidget {
  const _InlineMessage({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFF2F2F2),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.black12),
      ),
      child: Text(
        message,
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
          color: Colors.black,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _RulesSummary extends StatelessWidget {
  const _RulesSummary();

  @override
  Widget build(BuildContext context) {
    return const Column(
      children: [
        _InfoRow(
          title: 'Solde du mois',
          description:
              'Le solde saisi est le budget UV restant à répartir sur les jours restants du mois.',
        ),
        SizedBox(height: 12),
        _InfoRow(
          title: 'Commission journalière',
          description:
              'La commission est déterminée par le palier du total cumulé de la journée, pas par chaque opération séparément.',
        ),
        SizedBox(height: 12),
        _InfoRow(
          title: 'Objectif',
          description:
              'Maximiser la commission totale, puis utiliser au mieux le solde disponible, puis garder un plan simple à exécuter.',
        ),
      ],
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.title, required this.description});

  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 9,
          height: 9,
          margin: const EdgeInsets.only(top: 5),
          decoration: const BoxDecoration(
            color: Colors.black,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: RichText(
            text: TextSpan(
              style: Theme.of(context).textTheme.bodyMedium,
              children: [
                TextSpan(
                  text: '$title — ',
                  style: Theme.of(
                    context,
                  ).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w700),
                ),
                TextSpan(text: description),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _EmptyResultCard extends StatelessWidget {
  const _EmptyResultCard();

  @override
  Widget build(BuildContext context) {
    return const _SectionCard(
      title: 'Résultat',
      subtitle: 'Le moteur affichera ici la meilleure stratégie trouvée.',
      child: _EmptyResultBody(),
    );
  }
}

class _EmptyResultBody extends StatelessWidget {
  const _EmptyResultBody();

  @override
  Widget build(BuildContext context) {
    return Text(
      'Aucun calcul lancé pour le moment. Remplis les champs puis appuie sur "Optimiser".',
      style: Theme.of(context).textTheme.bodyLarge,
    );
  }
}

class _ResultSummaryCard extends StatelessWidget {
  const _ResultSummaryCard({required this.result});

  final SimulationResult result;

  @override
  Widget build(BuildContext context) {
    final summary = result.optimizationSummary ?? result.explanation;

    return _SectionCard(
      title: 'Résultat optimal',
      subtitle: result.strategyLabel,
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: _MetricTile(
                  label: 'Commission totale',
                  value: AmountFormatter.formatInt(result.totalCommission),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _MetricTile(
                  label: 'Solde utilisé',
                  value: AmountFormatter.formatCurrency(
                    result.usedBalance,
                    unit: 'UV',
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _MetricTile(
                  label: 'Solde restant',
                  value: AmountFormatter.formatCurrency(
                    result.remainingBalance,
                    unit: 'UV',
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _MetricTile(
                  label: 'Jours utilisés',
                  value: AmountFormatter.formatInt(result.recommendedDayCount),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFFF5F5F5),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Text(summary, style: Theme.of(context).textTheme.bodyMedium),
          ),
        ],
      ),
    );
  }
}

class _MetricTile extends StatelessWidget {
  const _MetricTile({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFF6F6F6),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0x16000000)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: Theme.of(context).textTheme.bodyMedium),
          const SizedBox(height: 8),
          Text(value, style: Theme.of(context).textTheme.titleLarge),
        ],
      ),
    );
  }
}

class _DailyPlanCard extends StatelessWidget {
  const _DailyPlanCard({required this.result});

  final SimulationResult result;

  @override
  Widget build(BuildContext context) {
    return _SectionCard(
      title: 'Détail par jour',
      subtitle:
          '${result.recommendedDayCount} jour(s) retenu(s), ${result.recommendedTransactionCount} transaction(s) recommandée(s).',
      child: Column(
        children: [
          for (final allocation in result.dailyAllocations) ...[
            _DailyAllocationTile(allocation: allocation),
            if (allocation != result.dailyAllocations.last)
              const SizedBox(height: 12),
          ],
        ],
      ),
    );
  }
}

class _DailyAllocationTile extends StatelessWidget {
  const _DailyAllocationTile({required this.allocation});

  final DailyAllocation allocation;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tierLabel = allocation.tierLower == null
        ? 'Palier non défini'
        : AmountFormatter.formatRange(
            allocation.tierLower!,
            allocation.tierUpper,
            unit: 'UV',
          );

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFF8F8F8),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.black12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 42,
            height: 42,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: Colors.black,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Text(
              '${allocation.dayIndex}',
              style: theme.textTheme.labelLarge?.copyWith(color: Colors.white),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Montant : ${AmountFormatter.formatCurrency(allocation.totalAmountUsed, unit: 'UV')}',
                  style: theme.textTheme.titleMedium,
                ),
                const SizedBox(height: 6),
                Text(
                  'Commission : ${AmountFormatter.formatInt(allocation.totalCommission)}',
                  style: theme.textTheme.bodyMedium,
                ),
                const SizedBox(height: 4),
                Text('Palier : $tierLabel', style: theme.textTheme.bodyMedium),
                if (allocation.transactions.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Text(
                    'Transactions : ${allocation.transactions.length}',
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TierPreviewList extends StatelessWidget {
  const _TierPreviewList({required this.tiers});

  final List<Tier> tiers;

  @override
  Widget build(BuildContext context) {
    final preview = tiers.take(6).toList();

    return Column(
      children: [
        for (final tier in preview) ...[
          _TierRow(tier: tier),
          if (tier != preview.last) const SizedBox(height: 10),
        ],
        const SizedBox(height: 12),
        Align(
          alignment: Alignment.centerLeft,
          child: Text(
            '${tiers.length} paliers configurés',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ),
      ],
    );
  }
}

class _TierRow extends StatelessWidget {
  const _TierRow({required this.tier});

  final Tier tier;

  @override
  Widget build(BuildContext context) {
    final range = AmountFormatter.formatRange(
      tier.lower,
      tier.upper,
      unit: 'UV',
    );

    return Row(
      children: [
        Expanded(
          child: Text(range, style: Theme.of(context).textTheme.bodyLarge),
        ),
        Text(
          AmountFormatter.formatInt(tier.commission),
          style: Theme.of(context).textTheme.titleMedium,
        ),
      ],
    );
  }
}
