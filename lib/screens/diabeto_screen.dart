import 'dart:math';
import 'package:flutter/material.dart';

// Diabeto

class DiabetoHomeScreen extends StatelessWidget {
  const DiabetoHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Diabeto'),
          centerTitle: true,
          backgroundColor: Theme.of(context).colorScheme.inversePrimary,
          bottom: const TabBar(
            tabs: [
              Tab(icon: Icon(Icons.science), text: 'LDL (Friedewald)'),
              Tab(icon: Icon(Icons.bar_chart), text: 'GAJ / HbA1c'),
              Tab(icon: Icon(Icons.medical_services), text: 'DFG (CKD-EPI)'),
            ],
          ),
        ),
        body: const TabBarView(
          children: [LdlCalculator(), GajCalculator(), DfgCalculator()],
        ),
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// 1. CALCUL DU LDL (Formule de Friedewald)
// -----------------------------------------------------------------------------
class LdlCalculator extends StatefulWidget {
  const LdlCalculator({super.key});

  @override
  State<LdlCalculator> createState() => _LdlCalculatorState();
}

class _LdlCalculatorState extends State<LdlCalculator> {
  final _ctController = TextEditingController();
  final _hdlController = TextEditingController();
  final _tgController = TextEditingController();

  double? _ldlG;
  double? _ldlMmol;
  String? _errorText;

  void _calculer() {
    setState(() {
      _errorText = null;
      _ldlG = null;
      _ldlMmol = null;

      final ct = double.tryParse(_ctController.text.replaceAll(',', '.'));
      final hdl = double.tryParse(_hdlController.text.replaceAll(',', '.'));
      final tg = double.tryParse(_tgController.text.replaceAll(',', '.'));

      if (ct == null || hdl == null || tg == null) {
        _errorText = 'Veuillez saisir des valeurs numériques valides.';
        return;
      }

      if (tg > 4.0) {
        _errorText =
            'La formule de Friedewald est invalide si les Triglycérides sont > 4.0 g/L (4.5 mmol/L).';
        return;
      }

      _ldlG = ct - hdl - (tg / 5.0);
      _ldlMmol = _ldlG! * 2.586;
    });
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Formule de Friedewald (g/L)',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _ctController,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'Cholestérol Total (g/L)',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _hdlController,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'HDL-Cholestérol (g/L)',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _tgController,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'Triglycérides (g/L)',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 15),
          ElevatedButton(
            onPressed: _calculer,
            child: const Text('Calculer le LDL'),
          ),
          const SizedBox(height: 20),
          if (_errorText != null)
            Card(
              color: Colors.red.shade50,
              child: Padding(
                padding: const EdgeInsets.all(12.0),
                child: Text(
                  _errorText!,
                  style: TextStyle(color: Colors.red.shade900),
                ),
              ),
            ),
          if (_ldlG != null)
            Card(
              color: Colors.teal.shade50,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    Text(
                      'LDL-Cholestérol estimé :',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.teal.shade900,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      '${_ldlG!.toStringAsFixed(2)} g/L',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.teal.shade900,
                      ),
                    ),
                    Text(
                      '(${_ldlMmol!.toStringAsFixed(2)} mmol/L)',
                      style: const TextStyle(
                        fontSize: 14,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// 2. CALCUL GAJ MOYENNE À PARTIR DE HBA1C
// -----------------------------------------------------------------------------
class GajCalculator extends StatefulWidget {
  const GajCalculator({super.key});

  @override
  State<GajCalculator> createState() => _GajCalculatorState();
}

class _GajCalculatorState extends State<GajCalculator> {
  final _hba1cController = TextEditingController();
  double? _gajG;
  double? _gajMmol;
  String? _warningMessage;

  void _calculer() {
    setState(() {
      _gajG = null;
      _gajMmol = null;
      _warningMessage = null;

      final hba1c = double.tryParse(_hba1cController.text.replaceAll(',', '.'));

      if (hba1c == null || hba1c <= 0) return;

      if (hba1c < 4.0 || hba1c > 12.0) {
        _warningMessage =
            'Attention : La formule ADAG est validée pour des valeurs d\'HbA1c entre 4.0% et 12.0%. Les résultats hors plage sont indicatifs.';
      }

      final eAgMgDl = (28.7 * hba1c) - 46.7;

      if (eAgMgDl > 0) {
        _gajG = eAgMgDl / 100.0;
        _gajMmol = eAgMgDl / 18.0;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Estimation de la Glycémie Moyenne (eAG)',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _hba1cController,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'HbA1c (%)',
              hintText: 'Valeurs validées entre 4.0% et 12.0%',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 15),
          ElevatedButton(
            onPressed: _calculer,
            child: const Text('Calculer la Glycémie Moyenne'),
          ),
          const SizedBox(height: 20),
          if (_warningMessage != null)
            Card(
              color: Colors.amber.shade50,
              child: Padding(
                padding: const EdgeInsets.all(12.0),
                child: Text(
                  _warningMessage!,
                  style: TextStyle(color: Colors.amber.shade900, fontSize: 13),
                ),
              ),
            ),
          const SizedBox(height: 10),
          if (_gajG != null)
            Card(
              color: Colors.blue.shade50,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    Text(
                      'Glycémie Moyenne Estimée (eAG) :',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.blue.shade900,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      '${_gajG!.toStringAsFixed(2)} g/L',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.blue.shade900,
                      ),
                    ),
                    Text(
                      '(${_gajMmol!.toStringAsFixed(2)} mmol/L)',
                      style: const TextStyle(
                        fontSize: 14,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// 3. CALCUL DFG (CKD-EPI 2021) & STADE MRC
// -----------------------------------------------------------------------------
class DfgCalculator extends StatefulWidget {
  const DfgCalculator({super.key});

  @override
  State<DfgCalculator> createState() => _DfgCalculatorState();
}

class _DfgCalculatorState extends State<DfgCalculator> {
  final _creatController = TextEditingController();
  final _ageController = TextEditingController();
  bool _isHomme = true;

  double? _dfg;
  String? _stade;
  String? _descriptionStade;
  Color _stadeColor = Colors.grey;

  void _calculer() {
    setState(() {
      _dfg = null;
      final creatMgL = double.tryParse(
        _creatController.text.replaceAll(',', '.'),
      );
      final age = double.tryParse(_ageController.text.replaceAll(',', '.'));

      if (creatMgL == null || age == null || creatMgL <= 0 || age <= 0) return;

      final double scr = creatMgL / 10.0;

      final double kappa = _isHomme ? 0.9 : 0.7;
      final double alpha = _isHomme ? -0.302 : -0.241;
      final double genderFactor = _isHomme ? 1.0 : 1.012;

      final double ratio = scr / kappa;
      final double minVal = min(ratio, 1.0);
      final double maxVal = max(ratio, 1.0);

      _dfg =
          142 *
          pow(minVal, alpha) *
          pow(maxVal, -1.200) *
          pow(0.9938, age) *
          genderFactor;

      _evaluerStade(_dfg!);
    });
  }

  void _evaluerStade(double dfg) {
    if (dfg >= 90) {
      _stade = 'Stade 1';
      _descriptionStade =
          'Fonction rénale normale ou élevée (si atteinte rénale présente).';
      _stadeColor = Colors.green;
    } else if (dfg >= 60) {
      _stade = 'Stade 2';
      _descriptionStade = 'Diminution légère du DFG.';
      _stadeColor = Colors.lightGreen.shade700;
    } else if (dfg >= 45) {
      _stade = 'Stade 3a';
      _descriptionStade = 'Diminution légère à modérée du DFG.';
      _stadeColor = Colors.orange;
    } else if (dfg >= 30) {
      _stade = 'Stade 3b';
      _descriptionStade = 'Diminution modérée à sévère du DFG.';
      _stadeColor = Colors.deepOrange;
    } else if (dfg >= 15) {
      _stade = 'Stade 4';
      _descriptionStade = 'Diminution sévère du DFG.';
      _stadeColor = Colors.red;
    } else {
      _stade = 'Stade 5';
      _descriptionStade = 'Insuffisance rénale terminale.';
      _stadeColor = Colors.purple.shade900;
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Estimation du DFG (CKD-EPI 2021)',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              const Text('Sexe : '),
              ChoiceChip(
                label: const Text('Homme'),
                selected: _isHomme,
                onSelected: (val) => setState(() => _isHomme = true),
              ),
              const SizedBox(width: 10),
              ChoiceChip(
                label: const Text('Femme'),
                selected: !_isHomme,
                onSelected: (val) => setState(() => _isHomme = false),
              ),
            ],
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _creatController,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'Créatininémie (mg/L)',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _ageController,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'Âge (ans)',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 15),
          ElevatedButton(
            onPressed: _calculer,
            child: const Text('Calculer le DFG'),
          ),
          const SizedBox(height: 20),
          if (_dfg != null)
            Card(
              color: Colors.grey.shade50,
              shape: RoundedRectangleBorder(
                side: BorderSide(color: _stadeColor, width: 2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    const Text('DFG Estimé :', style: TextStyle(fontSize: 14)),
                    const SizedBox(height: 4),
                    Text(
                      '${_dfg!.toStringAsFixed(1)} mL/min/1.73m²',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: _stadeColor,
                      ),
                    ),
                    const Divider(height: 20),
                    Text(
                      _stade!,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: _stadeColor,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _descriptionStade!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 14),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
