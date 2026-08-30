import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:growth_standards/growth_standards.dart';

// Croissance Pédiatrique OMS

// =============================================================================
// MODÈLES DE CALCUL
// =============================================================================

enum Measurement {
  weight,
  height,
}

enum SexChoice {
  male,
  female,
}

class GrowthResult {
  const GrowthResult({
    required this.measurement,
    required this.value,
    required this.zScore,
    required this.percentile,
    required this.interpretation,
  });

  final Measurement measurement;
  final double value;
  final double zScore;
  final double percentile;
  final String interpretation;
}

class GrowthCalculator {
  GrowthCalculator({
    required SexChoice sex,
    required DateTime dateOfBirth,
    required DateTime observationDate,
    required double weightKg,
    required double heightCm,
  })  : _sex = sex == SexChoice.male ? Sex.male : Sex.female,
        _dateOfBirth = Date.fromDateTime(dateOfBirth),
        _observationDate = Date.fromDateTime(observationDate),
        _weightKg = weightKg,
        _heightCm = heightCm;

  final Sex _sex;
  final Date _dateOfBirth;
  final Date _observationDate;
  final double _weightKg;
  final double _heightCm;

  SexChoice get sex =>
      _sex == Sex.male ? SexChoice.male : SexChoice.female;

  Age get _age => Age(_dateOfBirth, observedDate: _observationDate);

  int get ageInTotalDays => _age.ageInTotalDaysByNow;

  bool get _isStandard => ageInTotalDays <= 1856;

  int get ageInMonths {
    final y = _age.ageInTotalYearsByNow;
    final m = _age.ageInTotalMonthsByNow;
    return m > 0 ? m : y * 12;
  }

  String get ageLabel {
    final diff = _age.yearsMonthsWeeksDaysOfAgeByNow;
    final parts = <String>[];
    if (diff.years > 0) parts.add('${diff.years} an${diff.years > 1 ? 's' : ''}');
    if (diff.months > 0) parts.add('${diff.months} mois');
    if (parts.isEmpty) {
      if (diff.days > 0) parts.add('${diff.days} jour${diff.days > 1 ? 's' : ''}');
      if (parts.isEmpty) parts.add('0 jour');
    }
    return parts.join(' ');
  }

  double get bmi => _heightCm > 0 ? _weightKg / ((_heightCm / 100) * (_heightCm / 100)) : 0;

  GrowthResult weightForAge() {
    if (_isStandard) {
      final r = WHOGrowthStandardsWeightForAge(
        sex: _sex,
        age: _age,
        weight: Mass$Kilogram(_weightKg),
      );
      return _build(r, Measurement.weight);
    } else {
      final r = WHOGrowthReferenceWeightForAge(
        sex: _sex,
        age: _age,
        weight: Mass$Kilogram(_weightKg),
      );
      return _build(r, Measurement.weight);
    }
  }

  GrowthResult heightForAge() {
    final measure = ageInTotalDays <= 730
        ? LengthHeightMeasurementPosition.recumbent
        : LengthHeightMeasurementPosition.standing;
    if (_isStandard) {
      final r = WHOGrowthStandardsLengthForAge(
        sex: _sex,
        age: _age,
        lengthHeight: Length$Centimeter(_heightCm),
        measure: measure,
      );
      return _build(r, Measurement.height);
    } else {
      final r = WHOGrowthReferenceHeightForAge(
        sex: _sex,
        age: _age,
        lengthHeight: Length$Centimeter(_heightCm),
      );
      return _build(r, Measurement.height);
    }
  }

  GrowthResult _build(Result r, Measurement measurement) {
    final z = r.zScore().toDouble();
    final p = r.percentile().toDouble();
    final value = r.measurementResultInDefaultUnit.toDouble();
    return GrowthResult(
      measurement: measurement,
      value: value,
      zScore: z,
      percentile: p,
      interpretation: interpret(measurement, z),
    );
  }

  String interpret(Measurement measurement, double z) {
    switch (measurement) {
      case Measurement.weight:
        if (z < -3) return 'Émaciation sévère (sous-poids marqué)';
        if (z < -2) return 'Émaciation modérée (sous-poids)';
        if (z > 2) return 'Surpoids / Obésité';
        return 'Poids normal';
      case Measurement.height:
        if (z < -3) return 'Retard de croissance sévère (taille très basse)';
        if (z < -2) return 'Retard de croissance modéré (taille basse)';
        if (z > 2) return 'Grande taille';
        return 'Taille normale';
    }
  }

  static List<(double, List<double>)> percentileCurves({
    required SexChoice sex,
    required Measurement measurement,
    required int daysStart,
    required int daysEnd,
    double step = 1.0,
  }) {
    final s = sex == SexChoice.male ? Sex.male : Sex.female;
    final stdDays = daysEnd <= 1856;
    final data = switch (measurement) {
      Measurement.weight =>
        stdDays
            ? WHOGrowthStandardsWeightForAgeData().data[s]!
            : WHOGrowthReferenceWeightForAgeData().data[s]!,
      Measurement.height =>
        stdDays
            ? WHOGrowthStandardsLengthForAgeData().data[s]!
            : WHOGrowthReferenceHeightForAgeData().data[s]!,
    };

    const percentiles = [3, 15, 50, 85, 97];
    final points = <(double, List<double>)>[];
    final sorted = data.keys.toList()..sort();

    double toX(int key) => stdDays ? key.toDouble() : key.toDouble() * 30.4375;

    for (final key in sorted) {
      final x = toX(key);
      if (x < daysStart || x > daysEnd) continue;
      final lms = data[key]!.lms;
      final ys = <double>[];
      for (final p in percentiles) {
        final z = qnorm(p / 100.0).toDouble();
        ys.add(lms.standardDeviation(z).toDouble());
      }
      points.add((x, ys));
    }
    return points;
  }
}

// =============================================================================
// COMPOSANTS U.I. (input_field)
// =============================================================================

class InputField extends StatelessWidget {
  const InputField({
    super.key,
    required this.label,
    required this.controller,
    required this.suffix,
    required this.icon,
    this.validator,
  });

  final String label;
  final TextEditingController controller;
  final String suffix;
  final IconData icon;
  final String? Function(String?)? validator;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        suffixText: suffix,
        prefixIcon: Icon(icon),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }
}

// =============================================================================
// ÉCRAN D'ACCUEIL / FORMULAIRE
// =============================================================================

class PediatrieHomeScreen extends StatefulWidget {
  const PediatrieHomeScreen({super.key});

  @override
  State<PediatrieHomeScreen> createState() => _PediatrieHomeScreenState();
}

class _PediatrieHomeScreenState extends State<PediatrieHomeScreen> {
  final _formKey = GlobalKey<FormState>();

  SexChoice _sex = SexChoice.male;
  DateTime _dateOfBirth = DateTime(2020, 1, 1, 12);
  final _observationDate = DateTime.now();
  final _weightController = TextEditingController();
  final _heightController = TextEditingController();

  @override
  void dispose() {
    _weightController.dispose();
    _heightController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _dateOfBirth.isAfter(now) ? now : _dateOfBirth,
      firstDate: DateTime(now.year - 19, now.month, now.day),
      lastDate: now,
    );
    if (picked != null) {
      setState(() => _dateOfBirth = picked);
    }
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    final weight = double.tryParse(_weightController.text.replaceAll(',', '.'));
    final height = double.tryParse(_heightController.text.replaceAll(',', '.'));
    if (weight == null || height == null) return;

    final calculator = GrowthCalculator(
      sex: _sex,
      dateOfBirth: _dateOfBirth,
      observationDate: _observationDate,
      weightKg: weight,
      heightCm: height,
    );

    if (calculator.ageInTotalDays > 19 * 365) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('L\'âge doit être inférieur à 19 ans.')),
      );
      return;
    }

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ChartScreen(calculator: calculator),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Croissance Pédiatrique')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Sexe', style: TextStyle(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 4),
                      SegmentedButton<SexChoice>(
                        segments: const [
                          ButtonSegment(
                            value: SexChoice.male,
                            label: Text('Garçon'),
                            icon: Icon(Icons.male),
                          ),
                          ButtonSegment(
                            value: SexChoice.female,
                            label: Text('Fille'),
                            icon: Icon(Icons.female),
                          ),
                        ],
                        selected: {_sex},
                        onSelectionChanged: (s) => setState(() => _sex = s.first),
                      ),
                      const SizedBox(height: 16),
                      ListTile(
                        leading: const Icon(Icons.cake),
                        title: const Text('Date de naissance'),
                        subtitle: Text(
                          '${_dateOfBirth.day}/${_dateOfBirth.month}/${_dateOfBirth.year}',
                        ),
                        trailing: const Icon(Icons.edit_calendar),
                        onTap: _pickDate,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                          side: const BorderSide(color: Colors.grey),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              InputField(
                label: 'Poids',
                controller: _weightController,
                suffix: 'kg',
                icon: Icons.monitor_weight,
                validator: (v) {
                  final val = double.tryParse((v ?? '').replaceAll(',', '.'));
                  if (val == null || val <= 0) return 'Poids invalide';
                  return null;
                },
              ),
              const SizedBox(height: 16),
              InputField(
                label: 'Taille',
                controller: _heightController,
                suffix: 'cm',
                icon: Icons.height,
                validator: (v) {
                  final val = double.tryParse((v ?? '').replaceAll(',', '.'));
                  if (val == null || val <= 0) return 'Taille invalide';
                  return null;
                },
              ),
              const SizedBox(height: 24),
              FilledButton.icon(
                onPressed: _submit,
                icon: const Icon(Icons.analytics),
                label: const Padding(
                  padding: EdgeInsets.symmetric(vertical: 12),
                  child: Text('Analyser la croissance'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// =============================================================================
// ÉCRAN D'AFFICHAGE DU GRAPHIQUE
// =============================================================================

class ChartScreen extends StatefulWidget {
  const ChartScreen({super.key, required this.calculator});

  final GrowthCalculator calculator;

  @override
  State<ChartScreen> createState() => _ChartScreenState();
}

class _ChartScreenState extends State<ChartScreen> {
  Measurement _measurement = Measurement.weight;

  GrowthCalculator get _calc => widget.calculator;

  @override
  Widget build(BuildContext context) {
    final weight = _calc.weightForAge();
    final height = _calc.heightForAge();

    return Scaffold(
      appBar: AppBar(title: const Text('Résultats')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: SegmentedButton<Measurement>(
              segments: const [
                ButtonSegment(
                  value: Measurement.weight,
                  label: Text('Poids'),
                  icon: Icon(Icons.monitor_weight),
                ),
                ButtonSegment(
                  value: Measurement.height,
                  label: Text('Taille'),
                  icon: Icon(Icons.height),
                ),
              ],
              selected: {_measurement},
              onSelectionChanged: (s) => setState(() => _measurement = s.first),
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(8, 0, 8, 16),
              child: Column(
                children: [
                  _buildSummaryCard(weight, height),
                  const SizedBox(height: 16),
                  _buildChart(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryCard(GrowthResult weight, GrowthResult height) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Âge : ${_calc.ageLabel}',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const Divider(),
            _resultRow('Poids', weight),
            const SizedBox(height: 8),
            _resultRow('Taille', height),
            const SizedBox(height: 8),
            _resultRow('IMC', null, value: _calc.bmi),
            const SizedBox(height: 8),
            const Text(
              'Interprétation selon les références OMS (0-19 ans).',
              style: TextStyle(fontStyle: FontStyle.italic, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }

  Widget _resultRow(String label, GrowthResult? result, {double? value}) {
    final z = result?.zScore;
    final p = result?.percentile;
    final displayValue = value ?? (result == null ? 0.0 : result.value);
    final unit = result?.measurement == Measurement.height ? 'cm' : 'kg';

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
        ),
        const SizedBox(width: 8),
        Expanded(
          flex: 2,
          child: Text.rich(
            TextSpan(
              text: '${displayValue.toStringAsFixed(1)} $unit\n',
              children: [
                if (z != null)
                  TextSpan(
                    text: 'Z: ${z.toStringAsFixed(2)}  ·  P: ${p!.toStringAsFixed(1)}%',
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                  ),
              ],
            ),
            textAlign: TextAlign.right,
          ),
        ),
      ],
    );
  }

  Widget _buildChart() {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _measurement == Measurement.weight
                  ? 'Courbes de poids (kg)'
                  : 'Courbes de taille (cm)',
              style: Theme.of(context).textTheme.titleSmall,
            ),
            Text(
              'Centiles 3 - 15 - 50 - 85 - 97 (OMS)',
              style: TextStyle(fontSize: 11, color: Colors.grey[600]),
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 420,
              child: _GrowthChart(
                calculator: _calc,
                measurement: _measurement,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GrowthChart extends StatelessWidget {
  const _GrowthChart({required this.calculator, required this.measurement});

  final GrowthCalculator calculator;
  final Measurement measurement;

  @override
  Widget build(BuildContext context) {
    final isStandard = calculator.ageInTotalDays <= 1856;
    final daysEnd = isStandard ? 1856 : 19 * 365;

    final ageDays = calculator.ageInTotalDays.toDouble();
    final (minX, maxX) = _xRange(ageDays, daysEnd.toDouble());

    final curves = GrowthCalculator.percentileCurves(
      sex: calculator.sex,
      measurement: measurement,
      daysStart: minX.floor(),
      daysEnd: maxX.ceil(),
    );

    if (curves.isEmpty) {
      return const Center(child: Text('Pas de données pour cet âge'));
    }

    final sexDisplay = calculator.sex == SexChoice.male ? 'Garçon' : 'Fille';
    final isWeight = measurement == Measurement.weight;

    final result = isWeight ? calculator.weightForAge() : calculator.heightForAge();
    final pointY = result.value;

    final limits = _yLimits(curves, isWeight);
    final minY = limits.$1;
    final maxY = limits.$2;

    const labels = [3, 15, 50, 85, 97];
    const labelColors = [
      Color(0xFFD32F2F),
      Color(0xFFF57C00),
      Color(0xFF2E7D32),
      Color(0xFFF57C00),
      Color(0xFFD32F2F),
    ];

    final lineSpots = <List<FlSpot>>[];
    for (var i = 0; i < labels.length; i++) {
      final spots = <FlSpot>[];
      for (final c in curves) {
        spots.add(FlSpot(c.$1, c.$2[i]));
      }
      lineSpots.add(spots);
    }

    return Column(
      children: [
        Text(
          '$sexDisplay — ${isWeight ? 'Poids/Age' : 'Taille/Age'}',
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
        ),
        const SizedBox(height: 8),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(top: 16),
            child: LineChart(
              LineChartData(
                minX: minX,
                maxX: maxX,
                minY: minY,
                maxY: maxY,
                gridData: const FlGridData(show: true),
                titlesData: FlTitlesData(
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 28,
                      getTitlesWidget: (v, meta) {
                        if (!_isTickV(minX, maxX, v)) {
                          return const SizedBox.shrink();
                        }
                        final label = _xLabel(v);
                        return SideTitleWidget(
                          meta: meta,
                          child: Text(
                            label,
                            style: const TextStyle(fontSize: 9),
                          ),
                        );
                      },
                    ),
                  ),
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 36,
                      getTitlesWidget: (v, meta) {
                        return SideTitleWidget(
                          meta: meta,
                          child: Text(
                            v.toStringAsFixed(0),
                            style: const TextStyle(fontSize: 9),
                          ),
                        );
                      },
                    ),
                  ),
                  topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                ),
                borderData: FlBorderData(
                  show: true,
                  border: Border.all(color: Colors.grey.shade300),
                ),
                lineBarsData: [
                  for (var i = 0; i < lineSpots.length; i++)
                    LineChartBarData(
                      spots: lineSpots[i],
                      isCurved: true,
                      curveSmoothness: 0.3,
                      color: labelColors[i],
                      barWidth: i == 2 ? 2.5 : 1.6,
                      dotData: const FlDotData(show: false),
                    ),
                ],
                lineTouchData: const LineTouchData(enabled: false),
                extraLinesData: ExtraLinesData(
                  horizontalLines: [
                    HorizontalLine(
                      y: pointY,
                      color: Colors.blueAccent.withValues(alpha: 0.4),
                      strokeWidth: 1.5,
                      dashArray: [4, 4],
                    ),
                  ],
                  verticalLines: [
                    VerticalLine(
                      x: ageDays,
                      color: Colors.blueAccent.withValues(alpha: 0.4),
                      strokeWidth: 1.5,
                      dashArray: [4, 4],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: [
            for (var i = 0; i < labels.length; i++)
              _legend(labelColors[i], 'P${labels[i]}'),
            _legend(Colors.blueAccent, 'Enfant (Z ${result.zScore.toStringAsFixed(1)})'),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          result.interpretation,
          textAlign: TextAlign.center,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 40),
      ],
    );
  }

  (double, double) _yLimits(
    List<(double, List<double>)> curves,
    bool isWeight,
  ) {
    double mn = double.infinity;
    double mx = double.negativeInfinity;
    for (final c in curves) {
      for (final y in c.$2) {
        if (y < mn) mn = y;
        if (y > mx) mx = y;
      }
    }
    final pad = (mx - mn) * 0.1;
    mn = (mn - pad).clamp(0, double.infinity);
    mx = mx + pad;
    return (mn, mx);
  }

  (double, double) _xRange(double ageDays, double daysEnd) {
    const daysInMonth = 30.4375;
    const daysInYear = 365.25;
    double halfWidth;
    if (ageDays <= 730) {
      halfWidth = 8 * daysInMonth;
    } else if (ageDays <= 5 * daysInYear) {
      halfWidth = 1 * daysInYear;
    } else {
      halfWidth = 2 * daysInYear;
    }
    double min = ageDays - halfWidth;
    if (min < 0) min = 0;
    double max = ageDays + halfWidth;
    if (max > daysEnd) max = daysEnd;
    if (max - min < daysInMonth) {
      min = ageDays - daysInMonth;
      max = ageDays + daysInMonth;
      if (min < 0) {
        min = 0;
        max = 2 * daysInMonth;
      }
    }
    return (min, max);
  }

  bool _isTickV(double minX, double maxX, double v) {
    const daysInMonth = 30.4375;
    const daysInYear = 365.25;
    final range = maxX - minX;
    int stepMonths;
    if (range <= 1 * daysInYear) {
      stepMonths = 1;
    } else if (range <= 2 * daysInYear) {
      stepMonths = 3;
    } else if (range <= 5 * daysInYear) {
      stepMonths = 6;
    } else if (range <= 12 * daysInYear) {
      stepMonths = 12;
    } else {
      stepMonths = 24;
    }

    final months = v / daysInMonth;
    final tolerance = daysInMonth * 0.42;
    final base = (minX / daysInMonth).floor();
    final startMonth = base - (base % stepMonths);
    for (var m = startMonth; m <= months; m += stepMonths) {
      final tickX = m * daysInMonth;
      if ((v - tickX).abs() <= tolerance) return true;
    }
    return false;
  }

  String _xLabel(double v) {
    const daysInMonth = 30.4375;
    final months = (v / daysInMonth).round();
    if (months == 0) return 'N';
    if (months >= 24 && months % 12 == 0) return '${months ~/ 12}a';
    if (months % 12 == 0) return '${months ~/ 12}a';
    if (months < 12) return '${months}m';
    return '${months ~/ 12}a ${months % 12}m';
  }

  Widget _legend(Color color, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 12,
          height: 3,
          color: color,
        ),
        const SizedBox(width: 4),
        Text(label, style: const TextStyle(fontSize: 10)),
      ],
    );
  }
}
