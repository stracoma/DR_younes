import 'dart:math' as math;
import 'package:flutter/material.dart';

// Calculatrice Grossesse

// ==========================================
// MODÈLE & CALCULS CLINIQUES
// ==========================================
class PregnancyCalculator {
  static const int daysPerWeek = 7;
  static const int pregnancyDurationDays = 280; // 40 SA

  static DateTime addDays(DateTime date, int days) =>
      DateTime(date.year, date.month, date.day + days);

  static int daysBetween(DateTime a, DateTime b) {
    final na = DateTime.utc(a.year, a.month, a.day);
    final nb = DateTime.utc(b.year, b.month, b.day);
    return na.difference(nb).inDays;
  }

  static DateTime dueDate(DateTime ddr) => addDays(ddr, pregnancyDurationDays);

  static int ageInDays(DateTime date, DateTime ddr) =>
      math.max(0, daysBetween(date, ddr));

  static String formatAge(int totalDays) {
    final weeks = totalDays ~/ daysPerWeek;
    final days = totalDays % daysPerWeek;
    if (days == 0) return '$weeks SA';
    return '$weeks SA + $days j';
  }

  static String formatFetalAgeMonths(int ageInDays) {
    final fetalDays = math.max(0, ageInDays - 2 * daysPerWeek);
    const daysPerMonth = 30;
    final months = fetalDays ~/ daysPerMonth;
    final days = fetalDays % daysPerMonth;

    final monthLabel = months == 1 ? '1 mois' : '$months mois';
    final dayLabel = days == 0 ? '' : (days == 1 ? '1 jour' : '$days jours');

    if (months == 0) return dayLabel.isEmpty ? '0 jour' : dayLabel;
    if (days == 0) return monthLabel;
    return '$monthLabel et $dayLabel';
  }

  static String formatDate(DateTime date) {
    const months = [
      'janvier', 'février', 'mars', 'avril', 'mai', 'juin', 'juillet',
      'août', 'septembre', 'octobre', 'novembre', 'décembre',
    ];
    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }

  static String formatDateShort(DateTime date) {
    const months = [
      'janv.', 'févr.', 'mars', 'avr.', 'mai', 'juin', 'juil.',
      'août', 'sept.', 'oct.', 'nov.', 'déc.',
    ];
    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }
}

// ==========================================
// CALENDRIER HÉGIRIEN (hégire) — calendrier
// islamique civil / tabulaire (Koweït).
// Conversion réversible vers le grégorien.
// À ±1 jour près selon l'observation de la lune.
// ==========================================
class HijriCalendar {
  static const List<String> monthNames = [
    'Mouharram',
    'Safar',
    "Rabi' al-Awwal",
    "Rabi' ath-Thani",
    'Joumada al-Oula',
    'Joumada ath-Thania',
    'Rajab',
    'Chaabane',
    'Ramadan',
    'Chawwal',
    "Dhou al-Qi'da",
    'Dhou al-Hijja',
  ];

  static int daysBeforeMonth(int month) => (29.5 * (month - 1)).ceil();

  static bool isLeapYear(int year) => ((11 * year + 14) % 30) < 11;

  static bool isValid(int year, int month, int day) {
    if (year < 1 || month < 1 || month > 12 || day < 1) return false;
    return day <= daysInMonth(year, month);
  }

  static int daysInMonth(int year, int month) {
    if (month == 12) return isLeapYear(year) ? 30 : 29;
    return month.isOdd ? 30 : 29;
  }

  static int toJdn(int year, int month, int day) {
    return day +
        daysBeforeMonth(month) +
        (year - 1) * 354 +
        (3 + 11 * year) ~/ 30 +
        1948440 -
        1;
  }

  static DateTime jdnToDate(int jdn) {
    final a = jdn + 32044;
    final b = (4 * a + 3) ~/ 146097;
    final c = a - (146097 * b) ~/ 4;
    final d = (4 * c + 3) ~/ 1461;
    final e = c - (1461 * d) ~/ 4;
    final m = (5 * e + 2) ~/ 153;
    final day = e - (153 * m + 2) ~/ 5 + 1;
    final month = m + 3 - 12 * (m ~/ 10);
    final year = 100 * b + d - 4800 + (m ~/ 10);
    return DateTime(year, month, day);
  }

  static int dateToJdn(DateTime date) {
    final a = (14 - date.month) ~/ 12;
    final y = date.year + 4800 - a;
    final m = date.month + 12 * a - 3;
    return date.day +
        (153 * m + 2) ~/ 5 +
        365 * y +
        y ~/ 4 -
        y ~/ 100 +
        y ~/ 400 -
        32045;
  }

  static ({int year, int month, int day}) toHijri(DateTime date) {
    final jdn = dateToJdn(date);
    var year = (30 * (jdn - 1948440) + 10646) ~/ 10631;
    var month = 12;
    for (var mi = 1; mi <= 12; mi++) {
      if (jdn < toJdn(year, mi, 1)) {
        month = mi - 1;
        break;
      }
    }
    if (jdn < toJdn(year, 1, 1)) {
      year -= 1;
      month = 12;
    }
    final day = (jdn - toJdn(year, month, 1)) + 1;
    return (year: year, month: month, day: day);
  }

  static DateTime? toGregorian(int year, int month, int day) {
    if (!isValid(year, month, day)) return null;
    return jdnToDate(toJdn(year, month, day));
  }
}

// ==========================================
// ÉCRAN PRINCIPAL (ACCUEIL GROSSESSE)
// ==========================================
class PregnancyHomeScreen extends StatelessWidget {
  const PregnancyHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Calculatrice Grossesse'),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.pregnant_woman,
              size: 72,
              color: theme.colorScheme.primary,
            ),
            const SizedBox(height: 24),
            Text(
              'Choisissez une méthode :',
              style: theme.textTheme.titleLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            _OptionCard(
              icon: Icons.calendar_today,
              title: 'DDR connue',
              subtitle:
                  'Âge gestationnel (SA), âge fœtal,\ndate présumée d\'accouchement (DPA)',
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const DdrScreen()),
              ),
            ),
            const SizedBox(height: 16),
            _OptionCard(
              icon: Icons.history,
              title: 'Âge à une date passée',
              subtitle:
                  'Déduction de la DDR et calcul de l\'âge actuel à partir d\'une échographie ancienne',
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const AgePastScreen()),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ==========================================
// ÉCRAN : DDR CONNUE
// ==========================================
class DdrScreen extends StatefulWidget {
  const DdrScreen({super.key});

  @override
  State<DdrScreen> createState() => _DdrScreenState();
}

class _DdrScreenState extends State<DdrScreen> {
  DateTime? _ddr;
  DateTime _pastDate = DateTime.now();
  bool _usePastDate = false;
  bool _useHijri = false;
  ({int year, int month, int day})? _hijri;

  void _onHijriPicked(DateTime gregorian, int hYear, int hMonth, int hDay) {
    setState(() {
      _ddr = gregorian;
      _hijri = (year: hYear, month: hMonth, day: hDay);
    });
  }

  void _onToggleCalendar(bool useHijri) {
    setState(() {
      _useHijri = useHijri;
      if (useHijri && _ddr != null) {
        _hijri = HijriCalendar.toHijri(_ddr!);
      } else if (!useHijri) {
        _hijri = null;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    final ageDays = _ddr != null
        ? PregnancyCalculator.ageInDays(today, _ddr!)
        : 0;
    final dueDate = _ddr != null ? PregnancyCalculator.dueDate(_ddr!) : null;
    final pastAgeDays = _ddr != null
        ? PregnancyCalculator.ageInDays(_pastDate, _ddr!)
        : 0;

    final valid = _ddr != null;

    return Scaffold(
      appBar: AppBar(title: const Text('DDR connue')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Date des dernières règles (DDR)',
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            SegmentedButton<bool>(
              segments: const [
                ButtonSegment(
                  value: false,
                  label: Text('Grégorien'),
                  icon: Icon(Icons.calendar_today),
                ),
                ButtonSegment(
                  value: true,
                  label: Text('Hégirien'),
                  icon: Icon(Icons.calendar_month),
                ),
              ],
              selected: {_useHijri},
              onSelectionChanged: (selection) =>
                  _onToggleCalendar(selection.first),
            ),
            const SizedBox(height: 8),
            if (_useHijri)
              HijriDateField(
                label: 'Sélectionner la DDR (date hégirienne)',
                value: _hijri,
                onChanged: _onHijriPicked,
              )
            else
              DateField(
                label: 'Sélectionner la DDR',
                value: _ddr,
                onChanged: (d) => setState(() => _ddr = d),
                lastDate: today,
              ),
            const SizedBox(height: 4),
            Text(
              'Résultats affichés en grégorien.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.outline,
              ),
            ),
            const SizedBox(height: 24),
            SwitchListTile(
              title: const Text('Âge de grossesse à une date précise'),
              subtitle: const Text(
                'Indiquer une date pour connaître l\'âge de grossesse à cette date',
              ),
              value: _usePastDate,
              onChanged: (v) => setState(() => _usePastDate = v),
              contentPadding: EdgeInsets.zero,
            ),
            if (_usePastDate) ...[
              const SizedBox(height: 8),
              DateField(
                label: 'Sélectionner la date',
                value: _pastDate,
                onChanged: (d) => setState(() => _pastDate = d),
                lastDate: DateTime(2100),
              ),
            ],
            const SizedBox(height: 24),
            if (!valid)
              Column(
                children: [
                  Text(
                    'Sélectionnez la DDR pour calculer.',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.outline,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  const Divider(),
                  Text(
                    'Dates importantes du calendrier hégirien',
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  _IslamicDatesList(),
                ],
              )
            else ...[
              ResultCard(
                icon: Icons.event_busy,
                title: 'Âge de grossesse aujourd\'hui',
                value: PregnancyCalculator.formatAge(ageDays),
                detail: PregnancyCalculator.formatDate(today),
              ),
              ResultCard(
                icon: Icons.child_friendly,
                title: 'Âge du fœtus',
                value: PregnancyCalculator.formatFetalAgeMonths(ageDays),
                detail:
                    'Âge de grossesse moins 2 semaines (en mois, 30 j/mois)',
              ),
              ResultCard(
                icon: Icons.celebration,
                title: 'Date d\'accouchement',
                value: PregnancyCalculator.formatDate(dueDate!),
                detail: 'DDR + 280 jours (40 SA)',
              ),
              if (_usePastDate)
                ResultCard(
                  icon: Icons.history,
                  title: 'Âge de grossesse à une date précise',
                  value: PregnancyCalculator.formatAge(pastAgeDays),
                  detail:
                      'à la date du ${PregnancyCalculator.formatDate(_pastDate)}',
                ),
            ],
            SizedBox(height: 35 + MediaQuery.of(context).padding.bottom),
          ],
        ),
      ),
    );
  }
}

// ==========================================
// ÉCRAN : ÂGE À UNE DATE PASSÉE
// ==========================================
class AgePastScreen extends StatefulWidget {
  const AgePastScreen({super.key});

  @override
  State<AgePastScreen> createState() => _AgePastScreenState();
}

class _AgePastScreenState extends State<AgePastScreen> {
  DateTime? _pastDate;
  int _weeks = 10;
  int _days = 0;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    final ageAtPastInDays = _weeks * 7 + _days;
    final ddr = _pastDate != null
        ? PregnancyCalculator.addDays(_pastDate!, -ageAtPastInDays)
        : null;
    final currentAgeDays = ddr != null
        ? PregnancyCalculator.ageInDays(today, ddr)
        : 0;
    final dueDate = ddr != null ? PregnancyCalculator.dueDate(ddr) : null;
    final valid = _pastDate != null;

    return Scaffold(
      appBar: AppBar(title: const Text('Âge à une date passée')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Date de l\'examen / Échographie',
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            DateField(
              label: 'Sélectionner la date passée',
              value: _pastDate,
              onChanged: (d) => setState(() => _pastDate = d),
              lastDate: today,
            ),
            const SizedBox(height: 24),
            Text(
              'Âge gestationnel lors de cet examen',
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: _StepperField(
                    label: 'Semaines (SA)',
                    value: _weeks,
                    onChanged: (v) => setState(() => _weeks = v),
                    min: 0,
                    max: 45,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _StepperField(
                    label: 'Jours',
                    value: _days,
                    onChanged: (v) => setState(() => _days = v),
                    min: 0,
                    max: 6,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            if (!valid)
              Text(
                'Sélectionnez une date pour calculer la DDR théorique.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.outline,
                ),
                textAlign: TextAlign.center,
              )
            else ...[
              ResultCard(
                icon: Icons.event_note,
                title: 'DDR déduite',
                value: PregnancyCalculator.formatDate(ddr!),
                detail:
                    'Date passée moins $_weeks SA${_days > 0 ? ' et $_days j' : ''}',
              ),
              ResultCard(
                icon: Icons.event_busy,
                title: 'Âge gestationnel actuel',
                value: PregnancyCalculator.formatAge(currentAgeDays),
                detail: 'Calculé à partir de la DDR déduite',
              ),
              ResultCard(
                icon: Icons.child_friendly,
                title: 'Âge fœtal actuel',
                value: PregnancyCalculator.formatFetalAgeMonths(currentAgeDays),
                detail: 'Âge gestationnel moins 2 semaines (base 30 j/mois)',
              ),
              ResultCard(
                icon: Icons.celebration,
                title: 'Date d\'accouchement prévisionnelle (DPA)',
                value: PregnancyCalculator.formatDate(dueDate!),
                detail: 'DDR déduite + 280 jours (40 SA)',
              ),
            ],
            SizedBox(height: 35 + MediaQuery.of(context).padding.bottom),
          ],
        ),
      ),
    );
  }
}

// ==========================================
// COMPOSANTS RÉUTILISABLES (WIDGETS)
// ==========================================
class DateField extends StatelessWidget {
  const DateField({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    this.firstDate,
    this.lastDate,
  });

  final String label;
  final DateTime? value;
  final ValueChanged<DateTime> onChanged;
  final DateTime? firstDate;
  final DateTime? lastDate;

  Future<void> _pick(BuildContext context) async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final limitLast = lastDate ?? DateTime(2100);
    final initial = value ?? (today.isAfter(limitLast) ? limitLast : today);

    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: firstDate ?? DateTime(1990),
      lastDate: limitLast,
      helpText: 'Choisir la date',
    );
    if (picked != null) onChanged(picked);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return OutlinedButton.icon(
      onPressed: () => _pick(context),
      icon: const Icon(Icons.calendar_today),
      label: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14),
        child: Text(
          value == null ? label : PregnancyCalculator.formatDateShort(value!),
          style: value == null
              ? TextStyle(color: theme.hintColor)
              : theme.textTheme.bodyLarge,
        ),
      ),
      style: OutlinedButton.styleFrom(
        alignment: Alignment.centerLeft,
        minimumSize: const Size.fromHeight(52),
        backgroundColor: theme.colorScheme.surfaceContainerHighest,
        side: BorderSide.none,
      ),
    );
  }
}

// ==========================================
// CHAMP DE SAISIE D'UNE DATE HÉGIRIENNE
// (conversion immédiate en grégorien)
// ==========================================
class HijriDateField extends StatelessWidget {
  const HijriDateField({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final ({int year, int month, int day})? value;
  final void Function(DateTime gregorian, int hYear, int hMonth, int hDay)
      onChanged;

  Future<void> _pick(BuildContext context) async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final todayHijri = HijriCalendar.toHijri(today);
    final initial = value ??
        (year: todayHijri.year, month: todayHijri.month, day: todayHijri.day);

    final result = await showDialog<({int year, int month, int day})>(
      context: context,
      builder: (_) => _HijriPickerDialog(
        initialDay: initial.day,
        initialMonth: initial.month,
        initialYear: initial.year,
        lastDate: today,
      ),
    );
    if (result == null) return;
    final gregorian =
        HijriCalendar.toGregorian(result.year, result.month, result.day);
    if (gregorian == null) return;
    onChanged(gregorian, result.year, result.month, result.day);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final v = value;
    return OutlinedButton.icon(
      onPressed: () => _pick(context),
      icon: const Icon(Icons.calendar_month),
      label: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14),
        child: Text(
          v == null
              ? label
              : '${v.day} ${HijriCalendar.monthNames[v.month - 1]} ${v.year} AH',
          style: v == null
              ? TextStyle(color: theme.hintColor)
              : theme.textTheme.bodyLarge,
        ),
      ),
      style: OutlinedButton.styleFrom(
        alignment: Alignment.centerLeft,
        minimumSize: const Size.fromHeight(52),
        backgroundColor: theme.colorScheme.surfaceContainerHighest,
        side: BorderSide.none,
      ),
    );
  }
}

class _HijriPickerDialog extends StatefulWidget {
  const _HijriPickerDialog({
    required this.initialDay,
    required this.initialMonth,
    required this.initialYear,
    required this.lastDate,
  });

  final int initialDay;
  final int initialMonth;
  final int initialYear;
  final DateTime lastDate;

  @override
  State<_HijriPickerDialog> createState() => _HijriPickerDialogState();
}

class _HijriPickerDialogState extends State<_HijriPickerDialog> {
  late int _year;
  late int _month;
  late int _day;

  @override
  void initState() {
    super.initState();
    _year = widget.initialYear;
    _month = widget.initialMonth;
    _day = widget.initialDay;
  }

  List<int> get _years {
    final todayHijri = HijriCalendar.toHijri(widget.lastDate);
    final min = todayHijri.year - 20;
    return [for (var y = todayHijri.year; y >= min; y--) y];
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final gregorian = HijriCalendar.toGregorian(_year, _month, _day);
    final future = gregorian != null && gregorian.isAfter(widget.lastDate);
    final valid = gregorian != null && !future;

    return AlertDialog(
      title: const Text('Date hégirienne'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            DropdownButtonFormField<int>(
              initialValue: _year,
              decoration: const InputDecoration(
                labelText: 'Année (AH)',
                border: OutlineInputBorder(),
              ),
              items: [
                for (final y in _years)
                  DropdownMenuItem(value: y, child: Text('$y AH')),
              ],
              onChanged: (v) => setState(() {
                if (v != null) _year = v;
              }),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<int>(
              initialValue: _month,
              decoration: const InputDecoration(
                labelText: 'Mois',
                border: OutlineInputBorder(),
              ),
              items: [
                for (var m = 1; m <= 12; m++)
                  DropdownMenuItem(
                    value: m,
                    child: Text(HijriCalendar.monthNames[m - 1]),
                  ),
              ],
              onChanged: (v) => setState(() {
                if (v != null) _month = v;
              }),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<int>(
              initialValue: _day,
              decoration: const InputDecoration(
                labelText: 'Jour',
                border: OutlineInputBorder(),
              ),
              items: [
                for (var d = 1;
                    d <= HijriCalendar.daysInMonth(_year, _month);
                    d++)
                  DropdownMenuItem(value: d, child: Text('$d')),
              ],
              onChanged: (v) => setState(() {
                if (v != null) _day = v;
              }),
            ),
            const SizedBox(height: 12),
            if (gregorian != null)
              Text(
                '= ${PregnancyCalculator.formatDate(gregorian)} (grégorien)',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.primary,
                  fontWeight: FontWeight.bold,
                ),
              ),
            if (future) ...[
              const SizedBox(height: 8),
              Text(
                'Date dans le futur (DDR non valide).',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.error,
                ),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Annuler'),
        ),
        FilledButton(
          onPressed: valid
              ? () => Navigator.pop(
                    context,
                    (year: _year, month: _month, day: _day),
                  )
              : null,
          child: const Text('OK'),
        ),
      ],
    );
  }
}

class _IslamicDatesList extends StatelessWidget {
  const _IslamicDatesList();

  static const List<String> _lines = [
    'عاشوراء : 10 محرم',
    'عيد المولد النبوي : 12 ربيع الأول',
    'عيد الفطر : 1 شوال',
    'عيد الأضحى : 10 ذو الحجة',
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        for (final line in _lines)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 3),
            child: Text(
              line,
              textAlign: TextAlign.end,
              style: theme.textTheme.bodyLarge,
            ),
          ),
      ],
    );
  }
}

class ResultCard extends StatelessWidget {
  const ResultCard({
    super.key,
    required this.icon,
    required this.title,
    required this.value,
    required this.detail,
  });

  final IconData icon;
  final String title;
  final String value;
  final String detail;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      elevation: 2,
      color: theme.colorScheme.surfaceContainerHighest,
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Icon(icon, size: 36, color: theme.colorScheme.primary),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: theme.textTheme.bodyMedium),
                  const SizedBox(height: 4),
                  Text(
                    value,
                    style: theme.textTheme.headlineSmall?.copyWith(
                      color: theme.colorScheme.primary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    detail,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StepperField extends StatelessWidget {
  const _StepperField({
    required this.label,
    required this.value,
    required this.onChanged,
    required this.min,
    required this.max,
  });

  final String label;
  final int value;
  final ValueChanged<int> onChanged;
  final int min;
  final int max;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      elevation: 2,
      color: theme.colorScheme.surfaceContainerHighest,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Text(label, style: theme.textTheme.bodyMedium),
            const SizedBox(height: 4),
            Text(
              '$value',
              style: theme.textTheme.headlineMedium?.copyWith(
                color: theme.colorScheme.primary,
                fontWeight: FontWeight.bold,
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton(
                  icon: const Icon(Icons.remove_circle_outline),
                  onPressed: value > min ? () => onChanged(value - 1) : null,
                ),
                const SizedBox(width: 8),
                IconButton(
                  icon: const Icon(Icons.add_circle_outline),
                  onPressed: value < max ? () => onChanged(value + 1) : null,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _OptionCard extends StatelessWidget {
  const _OptionCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      elevation: 2,
      color: theme.colorScheme.surfaceContainerHighest,
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        leading: Icon(icon, size: 36, color: theme.colorScheme.primary),
        title: Text(title, style: theme.textTheme.titleMedium),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}
