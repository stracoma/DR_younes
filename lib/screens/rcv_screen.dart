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
  final _ageDiagController = TextEditingController();
  final _hba1cController = TextEditingController();
  final _egfrController = TextEditingController();

  bool _atteinteOrgane = false;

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
          age > (_isDiabetique ? 69 : 89) ||
          pas == null ||
          ctG == null ||
          hdlG == null ||
          hdlG >= ctG) {
        final bool vieuxDiabetique = _isDiabetique && age != null && age > 69;
        final bool tresEleve = vieuxDiabetique && _atteinteOrgane;
        _resultat = {
          'titre': tresEleve
              ? 'Risque très élevé'
              : 'Données incomplètes ou invalides',
          'desc': vieuxDiabetique
              ? 'il n\'existe pas actuellement de calculateur ESC donnant un SCORE2-Diabetes fiable spécifiquement pour un diabétique de plus de 69 ans.'
              : 'Veuillez saisir un âge valide (${_isDiabetique ? '40-69 ans pour SCORE2-Diabetes' : '40-89 ans'}), la PAS, le cholestérol total et le HDL (le HDL doit être inférieur au cholestérol total).',
          'color': tresEleve ? Colors.purple.shade900 : Colors.grey.shade800,
          'bg': tresEleve ? Colors.purple.shade50 : Colors.grey.shade100,
        };
        return;
      }

      final bool isSenior = age >= 70;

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
          return;
        }

        // Diabétique : SCORE2-Diabetes (ESC 2023) — uniquement 40-69 ans.
        final ageDiag = double.tryParse(
          _ageDiagController.text.replaceAll(',', '.'),
        );
        final hba1cPct = double.tryParse(
          _hba1cController.text.replaceAll(',', '.'),
        );
        final egfr = double.tryParse(_egfrController.text.replaceAll(',', '.'));

        if (ageDiag == null ||
            ageDiag < 10 ||
            ageDiag > age ||
            hba1cPct == null ||
            hba1cPct < 3 ||
            hba1cPct > 20 ||
            egfr == null ||
            egfr < 15 ||
            egfr > 140) {
          _resultat = {
            'titre': 'Données incomplètes ou invalides',
            'desc':
                'Veuillez saisir l\'âge au diagnostic du diabète (entre 10 et l\'âge actuel), l\'HbA1c (en %, entre 3 et 20) et l\'eGFR (mL/min/1,73 m²).',
            'color': Colors.grey.shade800,
            'bg': Colors.grey.shade100,
          };
          return;
        }

        final double hba1cMmol = (hba1cPct - 2.15) * 10.929;

        final double pctRisque = _score2Diabetes(
          age: age,
          homme: _isHomme,
          fumeur: _fumeur,
          pas: pas,
          tcMmol: ctG * 2.586,
          hdlMmol: hdlG * 2.586,
          ageDiag: ageDiag,
          hba1c: hba1cMmol,
          egfr: egfr,
        );

        String cibleLdl;
        String niveau;
        Color color;
        Color bg;
        if (pctRisque >= 20.0) {
          niveau = 'RISQUE TRÈS ÉLEVÉ (SCORE2-Diabetes)';
          cibleLdl = '< 0.55 g/L (1.4 mmol/L)';
          color = Colors.purple.shade900;
          bg = Colors.purple.shade50;
        } else if (pctRisque >= 10.0) {
          niveau = 'RISQUE ÉLEVÉ (SCORE2-Diabetes)';
          cibleLdl = '< 0.70 g/L (1.8 mmol/L)';
          color = Colors.red.shade800;
          bg = Colors.red.shade50;
        } else if (pctRisque >= 5.0) {
          niveau = 'RISQUE MODÉRÉ (SCORE2-Diabetes)';
          cibleLdl = '< 1.00 g/L (2.6 mmol/L)';
          color = Colors.orange.shade800;
          bg = Colors.orange.shade50;
        } else {
          niveau = 'RISQUE FAIBLE (SCORE2-Diabetes)';
          cibleLdl = '< 1.16 g/L (3.0 mmol/L)';
          color = Colors.green.shade800;
          bg = Colors.green.shade50;
        }

        _resultat = {
          'niveau': niveau,
          'pourcentage': '${pctRisque.toStringAsFixed(1)}%',
          'desc':
              'Risque SCORE2-Diabetes de maladie cardiovasculaire fatale et non fatale à 10 ans (ESC 2023, recalibré France / risque faible).',
          'cibleLdl': cibleLdl,
          'color': color,
          'bg': bg,
        };
        return;
      }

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
          lp =
              0.0634 * (age - 73) +
              0.3524 * smk +
              0.0094 * (pas - 150) +
              0.0850 * (tcMmol - 6) +
              (-0.3564) * (hdlMmol - 1.4) +
              (-0.0247) * (age - 73) * smk +
              (-0.0005) * (age - 73) * (pas - 150) +
              0.0073 * (age - 73) * (tcMmol - 6) +
              0.0091 * (age - 73) * (hdlMmol - 1.4);
        } else {
          lp =
              0.0789 * (age - 73) +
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
          lp =
              0.3742 * (age - 60) / 5 +
              smk * 0.6012 +
              0.2777 * (pas - 120) / 20 +
              0.1458 * (tcMmol - 6) +
              (-0.2698) * (hdlMmol - 1.3) / 0.5 +
              (-0.0755) * (age - 60) / 5 * smk +
              (-0.0255) * (age - 60) / 5 * (pas - 120) / 20 +
              (-0.0281) * (age - 60) / 5 * (tcMmol - 6) +
              0.0426 * (age - 60) / 5 * (hdlMmol - 1.3) / 0.5;
        } else {
          lp =
              0.4648 * (age - 60) / 5 +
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

      final double seuilModere = age < 50 ? 2.5 : (isSenior ? 7.5 : 5.0);
      final double seuilEleve = age < 50 ? 7.5 : (isSenior ? 15.0 : 10.0);

      if (pctRisque >= seuilEleve) {
        niveau = 'RISQUE ÉLEVÉ ($scoreNom)';
        cibleLdl = isSenior
            ? '< 0.55 g/L (1.4 mmol/L)'
            : '< 0.70 g/L (1.8 mmol/L)';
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

  double _score2Diabetes({
    required double age,
    required bool homme,
    required bool fumeur,
    required double pas,
    required double tcMmol,
    required double hdlMmol,
    required double ageDiag,
    required double hba1c,
    required double egfr,
  }) {
    final smk = fumeur ? 1.0 : 0.0;
    final ageTerm = (age - 60) / 5;
    final bpTerm = (pas - 120) / 20;
    final tcTerm = tcMmol - 6;
    final hdlTerm = (hdlMmol - 1.3) / 0.5;
    final lnEggTerm = (log(egfr) - 4.5) / 0.15;
    final hbaTerm = (hba1c - 31) / 9.34;

    double scale1, scale2, s0, lp;
    if (homme) {
      lp =
          0.5368 * ageTerm +
          0.4774 * smk +
          0.1322 * bpTerm +
          0.6457 +
          0.1102 * tcTerm +
          -0.1087 * hdlTerm +
          -0.0672 * ageTerm * smk +
          -0.0268 * ageTerm * bpTerm +
          -0.0983 * ageTerm +
          -0.0181 * ageTerm * tcTerm +
          0.0095 * ageTerm * hdlTerm +
          -0.0998 * ((ageDiag - 50) / 5) +
          0.0955 * hbaTerm +
          -0.0591 * lnEggTerm +
          0.0058 * lnEggTerm * lnEggTerm +
          -0.0134 * hbaTerm * ageTerm +
          0.0115 * lnEggTerm * ageTerm;
      s0 = 0.9605;
      scale1 = -0.5699;
      scale2 = 0.7476;
    } else {
      lp =
          0.6624 * ageTerm +
          0.6139 * smk +
          0.1421 * bpTerm +
          0.8096 +
          0.1127 * tcTerm +
          -0.1568 * hdlTerm +
          -0.1122 * ageTerm * smk +
          -0.0167 * ageTerm * bpTerm +
          -0.1272 * ageTerm +
          -0.0200 * ageTerm * tcTerm +
          0.0186 * ageTerm * hdlTerm +
          -0.118 * ((ageDiag - 50) / 5) +
          0.1173 * hbaTerm +
          -0.0640 * lnEggTerm +
          0.0062 * lnEggTerm * lnEggTerm +
          -0.0196 * hbaTerm * ageTerm +
          0.0169 * lnEggTerm * ageTerm;
      s0 = 0.9776;
      scale1 = -0.7380;
      scale2 = 0.7019;
    }

    final double raw = 1.0 - pow(s0, exp(lp));
    final double risk = 1.0 - exp(-exp(scale1 + scale2 * log(-log(1.0 - raw))));
    return risk * 100.0;
  }

  Widget _champsScoreSelonAge() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Padding(
          padding: EdgeInsets.only(top: 6, bottom: 10),
          child: Text(
            'Diabétique (40-69 ans) : score SCORE2-Diabetes (ESC 2023) utilisé.',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
        ),
        TextField(
          controller: _ageDiagController,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
            labelText: 'Âge au diagnostic du diabète (ans)',
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _hba1cController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'HbA1c (%)',
                  border: OutlineInputBorder(),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: TextField(
                controller: _egfrController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'eGFR (mL/min/1,73 m²)',
                  border: OutlineInputBorder(),
                ),
              ),
            ),
          ],
        ),
      ],
    );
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
                        ? 'Algorithme ESC SCORE2-Diabetes (40-69 ans)'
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
                decoration: InputDecoration(
                  labelText: _isDiabetique
                      ? 'Âge (40 - 69 ans)'
                      : 'Âge (40 - 89 ans)',
                  border: const OutlineInputBorder(),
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
                  'Complications du diabète :',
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
                if (!_atteinteOrgane) _champsScoreSelonAge(),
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
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _resultat!['titre'],
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                              color: _resultat!['color'],
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(_resultat!['desc']),
                        ],
                      ),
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
