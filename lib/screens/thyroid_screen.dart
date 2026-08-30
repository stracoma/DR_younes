import 'package:flutter/material.dart';

// Algorithmes Thyroïdiens

const _primary = Color(0xFF0D6E6E);
const _accent = Color(0xFF26A69A);

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFE0F2F1), Color(0xFFF4FAFA)],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Align(
                  alignment: Alignment.centerLeft,
                  child: Navigator.of(context).canPop()
                      ? IconButton(
                          onPressed: () => Navigator.of(context).pop(),
                          icon: const Icon(Icons.arrow_back, color: _primary),
                          tooltip: 'Retour',
                        )
                      : const SizedBox.shrink(),
                ),
                const SizedBox(height: 4),
                const Center(
                  child: CircleAvatar(
                    radius: 36,
                    backgroundColor: _accent,
                    child: Icon(Icons.monitor_heart, size: 38, color: Colors.white),
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Suspicion de trouble thyroïdien',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: _primary,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Choisissez un profil biologique pour démarrer l\'algorithme',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 14, color: Colors.blueGrey.shade600),
                ),
                const SizedBox(height: 28),
                _ChoiceCard(
                  title: 'TSH > 4 mU/l',
                  subtitle: 'Suspicion d\'hypothyroïdie',
                  icon: Icons.arrow_upward,
                  color: Color(0xFF1E88E5),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const HypothyroidFlow()),
                  ),
                ),
                const SizedBox(height: 16),
                _ChoiceCard(
                  title: 'TSH < 0,2 mU/l',
                  subtitle: 'Suspicion d\'hyperthyroïdie',
                  icon: Icons.arrow_downward,
                  color: Color(0xFFE53935),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const HyperthyroidFlow()),
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  'Référence : TSH normale 0,2 - 4 mU/l',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 12, color: Colors.blueGrey.shade400),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ChoiceCard extends StatelessWidget {
  const _ChoiceCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [color.withValues(alpha: 0.15), Colors.white],
            ),
          ),
          padding: const EdgeInsets.all(20),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: color,
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: Colors.white, size: 30),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: color,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: TextStyle(fontSize: 14, color: Colors.blueGrey.shade700),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right, color: color),
            ],
          ),
        ),
      ),
    );
  }
}

//
// ----------------------
// Flux Hypothyroïdie
// ----------------------
class HypothyroidFlow extends StatefulWidget {
  const HypothyroidFlow({super.key});

  @override
  _HypothyroidFlowState createState() => _HypothyroidFlowState();
}

class _HypothyroidFlowState extends State<HypothyroidFlow> {
  List<String> history = ['start'];

  void next(String step) => setState(() => history.add(step));
  void back() {
    if (history.length <= 1) {
      Navigator.of(context).pop();
    } else {
      setState(() => history.removeLast());
    }
  }

  @override
  Widget build(BuildContext context) {
    String step = history.last;
    switch (step) {
      case 'start':
        return Question(
          title: 'Hypothyroïdie',
          text: 'Grossesse\n<<drapeaux rouges>>',
          onYes: () => next('specialist'),
          onNo: () => next('reversible'),
          onBack: back,
        );
      case 'specialist':
        return Result(
          'Avis spécialisé',
          detail: 'Grossesse avec signes d\'appel ou facteurs de risque.\nOrientation vers un spécialiste.',
          onBack: back,
        );
      case 'reversible':
        return Question(
          title: 'Hypothyroïdie',
          text: 'Cause réversible ?\nMédicaments, iode?\nThyroïdite au décours ?',
          onYes: () => next('control'),
          onNo: () => next('known'),
          onBack: back,
        );
      case 'control':
        return Result(
          'Contrôle à deux mois',
          detail: 'Cause réversible corrigée.\nRéévaluation TSH dans 2 mois.',
          onBack: back,
        );
      case 'known':
        return Question(
          title: 'Hypothyroïdie',
          text: 'Hypothyroïdie connue ?',
          onYes: () => next('adjust'),
          onNo: () => next('tsh20'),
          onBack: back,
        );
      case 'adjust':
        return Result(
          'Adaptation de la posologie',
          detail: 'Ajuster la posologie du traitement substitutif.',
          onBack: back,
        );
      case 'tsh20':
        return Question(
          title: 'Hypothyroïdie',
          text: 'TSH > 20 mU/l ?',
          onYes: () => next('severe'),
          onNo: () => next('t4'),
          onBack: back,
        );
      case 'severe':
        return Result(
          'Hypothyroïdie avérée\nTraitement substitutif',
          detail: 'TSH > 20 mU/l : hypothyroïdie franche.\nInstaurer un traitement substitutif.',
          onBack: back,
        );
      case 't4':
        return QuestionCustom(
          title: 'Hypothyroïdie',
          text: 'Dosage T4 libre ?',
          option1: '< 8 pmol/L',
          option2: 'Normal',
          onOption1: () => next('t4low'),
          onOption2: () => next('subclinical'),
          onBack: back,
        );
      case 't4low':
        return Result(
          'T4 < 8 pmol/l → Hypothyroïdie avérée',
          onBack: back,
        );
      case 'subclinical':
        return Question(
          title: 'Hypothyroïdie',
          text: 'Clinique compatible ?',
          onYes: () => next('tsh10'),
          onNo: () => next('antiTPO'),
          onBack: back,
        );
      case 'tsh10':
        return Question(
          title: 'Hypothyroïdie',
          text: 'TSH ≥ 10 mU/l ?',
          onYes: () => next('trial'),
          onNo: () => next('antiTPO'),
          onBack: back,
        );
      case 'trial':
        return Result(
          'Envisager un traitement d\'épreuve',
          detail: 'Hypothyroïdie fruste symptomatique ou TSH ≥ 10 mU/l.',
          onBack: back,
        );
      case 'antiTPO':
        return QuestionCustom(
          title: 'Hypothyroïdie',
          text: 'Dosage AC anti-TPO ?',
          option1: 'Positif',
          option2: 'Négatif',
          onOption1: () => next('positive'),
          onOption2: () => next('negative'),
          onBack: back,
        );
      case 'positive':
        return Result(
          'Positifs → suivi annuel ou traitement',
          detail: 'AC anti-TPO positifs : risque accru de passage en hypothyroïdie.',
          onBack: back,
        );
      case 'negative':
        return Result(
          'Négatifs → suivi tous les trois ans',
          onBack: back,
        );
      default:
        return Result('Fin de l\'algorithme', onBack: back);
    }
  }
}

//
// ----------------------
// Flux Hyperthyroïdie
// ----------------------
class HyperthyroidFlow extends StatefulWidget {
  const HyperthyroidFlow({super.key});

  @override
  _HyperthyroidFlowState createState() => _HyperthyroidFlowState();
}

class _HyperthyroidFlowState extends State<HyperthyroidFlow> {
  List<String> history = ['start'];

  void next(String step) => setState(() => history.add(step));
  void back() {
    if (history.length <= 1) {
      Navigator.of(context).pop();
    } else {
      setState(() => history.removeLast());
    }
  }

  @override
  Widget build(BuildContext context) {
    String step = history.last;
    switch (step) {
      // P2 : Grossesse <<Drapeaux rouges>>
      case 'start':
        return Question(
          title: 'Hyperthyroïdie',
          text: 'Grossesse\n<<Drapeaux rouges>>',
          onYes: () => next('p3specialist'),
          onNo: () => next('p4'),
          onBack: back,
        );
      // P3*
      case 'p3specialist':
        return Result(
          'Avis spécialiste',
          detail: 'Grossesse avec signes d\'appel ou facteurs de risque.\nOrientation vers un spécialiste.',
          onBack: back,
        );
      // P4 : Dosage T4 libre
      case 'p4':
        return QuestionCustom(
          title: 'Hyperthyroïdie',
          text: 'Dosage T4 libre ?',
          option1: 'Normal',
          option2: 'Élevé',
          onOption1: () => next('p5'),
          onOption2: () => next('p6'),
          onBack: back,
        );
      // P5 : Dosage T3
      case 'p5':
        return QuestionCustom(
          title: 'Hyperthyroïdie',
          text: 'Dosage T3 ?',
          option1: 'Normale',
          option2: 'Élevée',
          onOption1: () => next('p7'),
          onOption2: () => next('p6'),
          onBack: back,
        );
      // P6 : Clinique de la maladie de Basedow
      case 'p6':
        return Question(
          title: 'Hyperthyroïdie',
          text: 'Clinique de la maladie de Basedow ?',
          onYes: () => next('p8'),
          onNo: () => next('p10'),
          onBack: back,
        );
      // P7 : Hyperthyroïdie subclinique
      case 'p7':
        return Question(
          title: 'Hyperthyroïdie',
          text: 'Hyperthyroïdie subclinique.\nÂge > 60 ans.\nATCD cardiopathie.\nTSH < 0,1 mUI/L.',
          onYes: () => next('p10'),
          onNo: () => next('p11'),
          onBack: back,
        );
      // P8 : Dosage Ac anti-récepteur TSH
      case 'p8':
        return QuestionCustom(
          title: 'Hyperthyroïdie',
          text: 'Dosage Ac anti-récepteur TSH ?',
          option1: 'Négatif',
          option2: 'Positif',
          onOption1: () => next('p10'),
          onOption2: () => next('p9'),
          onBack: back,
        );
      // P9* : Maladie de Basedow
      case 'p9':
        return Result(
          'Maladie de Basedow',
          detail: 'AC anti-récepteur TSH positifs.\nDiagnostic de maladie de Basedow.',
          onBack: back,
        );
      // P10* : Avis endocrinologue
      case 'p10':
        return Result(
          'Avis de l\'endocrinologue',
          detail: 'Recherche de goitre, de nodule\n(clinique, échographique).',
          onBack: back,
        );
      // P11* : Suivi clinique
      case 'p11':
        return Result(
          'Suivi clinique tous les six mois',
          onBack: back,
        );
      default:
        return Result('Fin de l\'algorithme', onBack: back);
    }
  }
}

//
// ----------------------
// Widgets communs stylés
// ----------------------
Widget _pageShell({
  required String title,
  required Widget child,
  VoidCallback? onBack,
}) {
  return Scaffold(
    body: Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFE0F2F1), Color(0xFFF4FAFA)],
        ),
      ),
      child: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
              child: Row(
                children: [
                  if (onBack != null)
                    IconButton(
                      icon: const Icon(Icons.arrow_back, color: _primary),
                      onPressed: onBack,
                    )
                  else
                    const SizedBox(width: 48),
                  Expanded(
                    child: Center(
                      child: Text(
                        title,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: _primary,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 48),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 480),
                    child: child,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class Question extends StatelessWidget {
  final String title;
  final String text;
  final VoidCallback onYes;
  final VoidCallback onNo;
  final VoidCallback onBack;

  const Question({
    super.key,
    this.title = 'Algorithme',
    required this.text,
    required this.onYes,
    required this.onNo,
    required this.onBack,
  });

  @override
  Widget build(BuildContext context) {
    return _pageShell(
      title: title,
      onBack: onBack,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 20),
          const CircleAvatar(
            radius: 34,
            backgroundColor: _accent,
            child: Icon(Icons.help_outline, size: 34, color: Colors.white),
          ),
          const SizedBox(height: 24),
          Card(
            elevation: 3,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Text(
                text,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 20, height: 1.5, color: Color(0xFF263238)),
              ),
            ),
          ),
          const SizedBox(height: 32),
          FilledButton(
            onPressed: onYes,
            style: FilledButton.styleFrom(
              backgroundColor: _accent,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            ),
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.check_circle_outline),
                SizedBox(width: 8),
                Text('Oui', style: TextStyle(fontSize: 18)),
              ],
            ),
          ),
          const SizedBox(height: 14),
          OutlinedButton(
            onPressed: onNo,
            style: OutlinedButton.styleFrom(
              foregroundColor: _primary,
              side: const BorderSide(color: _primary, width: 1.5),
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            ),
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.cancel_outlined),
                SizedBox(width: 8),
                Text('Non', style: TextStyle(fontSize: 18)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class Result extends StatelessWidget {
  final String text;
  final String? detail;
  final VoidCallback onBack;

  const Result(this.text, {super.key, this.detail, required this.onBack});

  @override
  Widget build(BuildContext context) {
    return _pageShell(
      title: 'Résultat',
      onBack: onBack,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 20),
          const CircleAvatar(
            radius: 36,
            backgroundColor: _accent,
            child: Icon(Icons.check_circle, size: 40, color: Colors.white),
          ),
          const SizedBox(height: 24),
          Card(
            elevation: 3,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  Text(
                    text,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      height: 1.4,
                      color: _primary,
                    ),
                  ),
                  if (detail != null) ...[
                    const SizedBox(height: 14),
                    Text(
                      detail!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 15, height: 1.5, color: Color(0xFF37474F)),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class QuestionCustom extends StatelessWidget {
  final String title;
  final String text;
  final String option1;
  final String option2;
  final VoidCallback onOption1;
  final VoidCallback onOption2;
  final VoidCallback onBack;

  const QuestionCustom({
    super.key,
    this.title = 'Algorithme',
    required this.text,
    required this.option1,
    required this.option2,
    required this.onOption1,
    required this.onOption2,
    required this.onBack,
  });

  @override
  Widget build(BuildContext context) {
    return _pageShell(
      title: title,
      onBack: onBack,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 20),
          const CircleAvatar(
            radius: 34,
            backgroundColor: _accent,
            child: Icon(Icons.help_outline, size: 34, color: Colors.white),
          ),
          const SizedBox(height: 24),
          Card(
            elevation: 3,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Text(
                text,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 20, height: 1.5, color: Color(0xFF263238)),
              ),
            ),
          ),
          const SizedBox(height: 32),
          FilledButton(
            onPressed: onOption1,
            style: FilledButton.styleFrom(
              backgroundColor: _accent,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            ),
            child: Text(option1, style: const TextStyle(fontSize: 18)),
          ),
          const SizedBox(height: 14),
          OutlinedButton(
            onPressed: onOption2,
            style: OutlinedButton.styleFrom(
              foregroundColor: _primary,
              side: const BorderSide(color: _primary, width: 1.5),
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            ),
            child: Text(option2, style: const TextStyle(fontSize: 18)),
          ),
        ],
      ),
    );
  }
}
