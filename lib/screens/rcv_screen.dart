import 'dart:math';
import 'package:flutter/material.dart';

// Score Cardiovasculaire

class ScoreCvScreen extends StatefulWidget {
  const ScoreCvScreen({super.key});

  @override
  State<ScoreCvScreen> createState() => _ScoreCvScreenState();
}

class _ScoreCvScreenState extends State<ScoreCvScreen> {
  bool _isDiabetique = false;

  bool _isHomme = true;
  bool _fumeur = false;
  final _ageController = TextEditingController();
  final _pasController = TextEditingController();
  final _ctController = TextEditingController();
  final _hdlController = TextEditingController();

  bool _atteinteOrgane = false;
  bool _dureePlus10Ans = false;

  Map<String, dynamic>? _resultat;

  void _calculer() {
    setState(() {
      _resultat = null;
      final age = double.tryParse(_ageController.text.replaceAll(',', '.'));
      final pas = double.tryParse(_pasController.text.replaceAll(',', '.'));
      final ctG = double.tryParse(_ctController.text.replaceAll(',', '.'));
      final hdlG = double.tryParse(_hdlController.text.replaceAll(',', '.'));

      if (age == null ||
          age < 40 ||
          age > 89 ||
          pas == null ||
          ctG == null ||
          hdlG == null ||
          hdlG >= ctG) {
        _resultat = {
          'titre': 'Données incomplètes ou invalides',
          'desc':
              'Veuillez saisir un âge valide (entre 40 et 89 ans), la PAS, le cholestérol total et le HDL (le HDL doit être inférieur au cholestérol total).',
          'color': Colors.grey.shade800,
          'bg': Colors.grey.shade100,
        };
        return;
      }

      final double nonHdlG = ctG - hdlG;
      final bool htaSevere = pas >= 180;
      final bool dyslipidemieSevere = nonHdlG >= 2.20;
      final bool auMoinsUnFdrMajeur =
          _fumeur || htaSevere || dyslipidemieSevere;

      if (_isDiabetique) {
        if (_atteinteOrgane) {
          _resultat = {
            'niveau': 'RISQUE TRÈS ÉLEVÉ',
            'pourcentage': '≥ 20%',
            'desc':
                'Diabète avec maladie CV avérée ou atteinte sévère des organes cibles (ex: DFG < 45 mL/min ou protéinurie).',
            'cibleLdl': '< 0.55 g/L (1.4 mmol/L)',
            'color': Colors.purple.shade900,
            'bg': Colors.purple.shade50,
          };
        } else if (_dureePlus10Ans || auMoinsUnFdrMajeur) {
          List<String> raisons = [];
          if (_dureePlus10Ans) raisons.add('Diabète ≥ 10 ans');
          if (_fumeur) raisons.add('Tabagisme');
          if (htaSevere) raisons.add('HTA sévère (PAS ≥ 180)');
          if (dyslipidemieSevere) {
            raisons.add('Dyslipidémie sévère (Non-HDL ≥ 2.20 g/L)');
          }

          _resultat = {
            'niveau': 'RISQUE ÉLEVÉ',
            'pourcentage': '10% à 19%',
            'desc': 'Diabète associé à : ${raisons.join(', ')}.',
            'cibleLdl': '< 0.70 g/L (1.8 mmol/L)',
            'color': Colors.red.shade800,
            'bg': Colors.red.shade50,
          };
        } else {
          _resultat = {
            'niveau': 'RISQUE MODÉRÉ',
            'pourcentage': '< 10%',
            'desc':
                'Diabète récent (< 10 ans), bien contrôlé, sans atteinte d\'organe ni autre facteur de risque majeur.',
            'cibleLdl': '< 1.00 g/L (2.6 mmol/L)',
            'color': Colors.orange.shade800,
            'bg': Colors.orange.shade50,
          };
        }
        return;
      }

      final bool isSenior = age >= 70;
      final String scoreNom = isSenior ? 'SCORE2-OP' : 'SCORE2';

      final double tcMmol = ctG * 2.586;
      final double hdlMmol = hdlG * 2.586;
      final double smk = _fumeur ? 1.0 : 0.0;

      // Région France = risque faible (classification ESC/HeartScore)
      double scale1, scale2, s0, adjust;
      if (isSenior) {
        scale1 = _isHomme ? -0.34 : -0.52;
        scale2 = _isHomme ? 1.19 : 1.01;
        s0 = _isHomme ? 0.7576 : 0.8082;
        adjust = _isHomme ? 0.0929 : 0.229;
      } else {
        scale1 = _isHomme ? -0.5699 : -0.7380;
        scale2 = _isHomme ? 0.7476 : 0.7019;
        s0 = _isHomme ? 0.9605 : 0.9776;
        adjust = 0.0;
      }

      double lp;
      if (isSenior) {
        if (_isHomme) {
          lp = 0.0634 * (age - 73) +
              0.3524 * smk +
              0.0094 * (pas - 150) +
              0.0850 * (tcMmol - 6) +
              (-0.3564) * (hdlMmol - 1.4) +
              (-0.0247) * (age - 73) * smk +
              (-0.0005) * (age - 73) * (pas - 150) +
              0.0073 * (age - 73) * (tcMmol - 6) +
              0.0091 * (age - 73) * (hdlMmol - 1.4);
        } else {
          lp = 0.0789 * (age - 73) +
              0.4921 * smk +
              0.0102 * (pas - 150) +
              0.0605 * (tcMmol - 6) +
              (-0.3040) * (hdlMmol - 1.4) +
              (-0.0255) * (age - 73) * smk +
              (-0.0004) * (age - 73) * (pas - 150) +
              (-0.0009) * (age - 73) * (tcMmol - 6) +
              0.0154 * (age - 73) * (hdlMmol - 1.4);
        }
      } else {
        if (_isHomme) {
          lp = 0.3742 * (age - 60) / 5 +
              smk * 0.6012 +
              0.2777 * (pas - 120) / 20 +
              0.1458 * (tcMmol - 6) +
              (-0.2698) * (hdlMmol - 1.3) / 0.5 +
              (-0.0755) * (age - 60) / 5 * smk +
              (-0.0255) * (age - 60) / 5 * (pas - 120) / 20 +
              (-0.0281) * (age - 60) / 5 * (tcMmol - 6) +
              0.0426 * (age - 60) / 5 * (hdlMmol - 1.3) / 0.5;
        } else {
          lp = 0.4648 * (age - 60) / 5 +
              smk * 0.7744 +
              0.3131 * (pas - 120) / 20 +
              0.1002 * (tcMmol - 6) +
              (-0.2606) * (hdlMmol - 1.3) / 0.5 +
              (-0.1088) * (age - 60) / 5 * smk +
              (-0.0277) * (age - 60) / 5 * (pas - 120) / 20 +
              (-0.0226) * (age - 60) / 5 * (tcMmol - 6) +
              0.0613 * (age - 60) / 5 * (hdlMmol - 1.3) / 0.5;
        }
      }

      final double raw = 1.0 - pow(s0, exp(lp - adjust));
      final double pctRisque =
          (1.0 - exp(-exp(scale1 + scale2 * log(-log(1.0 - raw))))) * 100.0;

      String niveau;
      String cibleLdl;
      Color color;
      Color bg;

      final double seuilModere =
          age < 50 ? 2.5 : (isSenior ? 7.5 : 5.0);
      final double seuilEleve =
          age < 50 ? 7.5 : (isSenior ? 15.0 : 10.0);

      if (pctRisque >= seuilEleve) {
        niveau = 'RISQUE ÉLEVÉ ($scoreNom)';
        cibleLdl = isSenior ? '< 0.55 g/L (1.4 mmol/L)' : '< 0.70 g/L (1.8 mmol/L)';
        color = Colors.purple.shade900;
        bg = Colors.purple.shade50;
      } else if (pctRisque >= seuilModere) {
        niveau = 'RISQUE MODÉRÉ ($scoreNom)';
        cibleLdl = '< 1.00 g/L (2.6 mmol/L)';
        color = Colors.orange.shade800;
        bg = Colors.orange.shade50;
      } else {
        niveau = 'RISQUE FAIBLE ($scoreNom)';
        cibleLdl = '< 1.16 g/L (3.0 mmol/L)';
        color = Colors.green.shade800;
        bg = Colors.green.shade50;
      }

      _resultat = {
        'niveau': niveau,
        'pourcentage': '${pctRisque.toStringAsFixed(1)}%',
        'desc':
            'Risque SCORE2 de maladie cardiovasculaire fatale et non fatale à 10 ans (recalibré France / risque régional faible).',
        'cibleLdl': cibleLdl,
        'color': color,
        'bg': bg,
      };
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Risque Cardiovasculaire'),
        centerTitle: true,
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Card(
                color: _isDiabetique
                    ? Colors.blue.shade50
                    : Colors.grey.shade100,
                child: SwitchListTile(
                  title: const Text(
                    'Patient Diabétique (DT2) ?',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text(
                    _isDiabetique
                        ? 'Algorithme ESC SCORE2-Diabetes'
                        : 'Algorithme ESC SCORE2 / SCORE2-OP (Non diabétique)',
                  ),
                  value: _isDiabetique,
                  onChanged: (val) => setState(() {
                    _isDiabetique = val;
                    _resultat = null;
                  }),
                ),
              ),
              const SizedBox(height: 15),

              Row(
                children: [
                  Expanded(
                    child: Row(
                      children: [
                        const Text('Sexe: '),
                        ChoiceChip(
                          label: const Text('H'),
                          selected: _isHomme,
                          onSelected: (v) => setState(() => _isHomme = true),
                        ),
                        const SizedBox(width: 5),
                        ChoiceChip(
                          label: const Text('F'),
                          selected: !_isHomme,
                          onSelected: (v) => setState(() => _isHomme = false),
                        ),
                      ],
                    ),
                  ),
                  FilterChip(
                    label: const Text('Fumeur actif'),
                    selected: _fumeur,
                    onSelected: (v) => setState(() => _fumeur = v),
                  ),
                ],
              ),
              const SizedBox(height: 10),

              TextField(
                controller: _ageController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Âge (40 - 89 ans)',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 10),

              TextField(
                controller: _pasController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Pression Artérielle Systolique - PAS (mmHg)',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _ctController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Cholestérol total (g/L)',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextField(
                      controller: _hdlController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'HDL (g/L)',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              const Text(
                'Non-HDL calculé automatiquement (cholestérol total − HDL).',
                style: TextStyle(fontSize: 12, color: Colors.black54),
              ),

              if (_isDiabetique) ...[
                const Divider(height: 25),
                const Text(
                  'Complications et ancienneté du diabète :',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                CheckboxListTile(
                  title: const Text(
                    'Atteinte d\'organe cible ou maladie CV avérée',
                  ),
                  subtitle: const Text(
                    'Ex: DFG < 45, Protéinurie, Anévrisme, AVC/IDM connu',
                  ),
                  value: _atteinteOrgane,
                  onChanged: (v) =>
                      setState(() => _atteinteOrgane = v ?? false),
                ),
                CheckboxListTile(
                  title: const Text('Durée du diabète ≥ 10 ans'),
                  value: _dureePlus10Ans,
                  onChanged: (v) =>
                      setState(() => _dureePlus10Ans = v ?? false),
                ),
              ],

              const SizedBox(height: 15),
              ElevatedButton(
                onPressed: _calculer,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                child: const Text('Calculer le Risque Cardiovasculaire'),
              ),

              const SizedBox(height: 20),
              if (_resultat != null) ...[
                if (_resultat!['titre'] != null)
                  Card(
                    color: _resultat!['bg'],
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Text(_resultat!['desc']),
                    ),
                  )
                else
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: _resultat!['bg'],
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: _resultat!['color'], width: 2),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                _resultat!['niveau'],
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: _resultat!['color'],
                                ),
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: _resultat!['color'],
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                _resultat!['pourcentage'],
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Text(
                          _resultat!['desc'],
                          style: const TextStyle(fontSize: 14),
                        ),
                        const Divider(height: 20),
                        const Text(
                          'Cible Thérapeutique LDL-C (ESC) :',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _resultat!['cibleLdl'],
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: _resultat!['color'],
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }
}
