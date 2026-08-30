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
            DateField(
              label: 'Sélectionner la DDR',
              value: _ddr,
              onChanged: (d) => setState(() => _ddr = d),
              lastDate: today,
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
              Text(
                'Sélectionnez la DDR pour calculer.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.outline,
                ),
                textAlign: TextAlign.center,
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
