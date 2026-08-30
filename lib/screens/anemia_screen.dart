import 'package:flutter/material.dart';

// Algorithme Anémie

enum Branch { microcytaire, normocytaire, macrocytaire }

class TshAnswer {
  const TshAnswer(this.label, this.next);

  final String label;
  final Object next;
}

class TshQuestion {
  const TshQuestion({
    required this.title,
    required this.answers,
    this.detail,
    this.branch,
  });

  final String title;
  final String? detail;
  final List<TshAnswer> answers;
  final Branch? branch;
}

class TshResult {
  const TshResult({required this.title, required this.lines, this.branch});

  final String title;
  final List<String> lines;
  final Branch? branch;
}

class TshTree {
  static TshQuestion root() {
    const carenceFer = TshResult(
      branch: Branch.microcytaire,
      title: 'Carence en fer',
      lines: [
        'Anémie hypochrome microcytaire :',
        'carence martiale',
        'Traitement martial + enquête étiologique',
        '(saignement digestif, gynécologique)',
      ],
    );
    const anemiInflammatoire = TshResult(
      branch: Branch.microcytaire,
      title: 'Anémie inflammatoire',
      lines: [
        'Ferritine normale ou élevée',
        '+ syndrome inflammatoire biologique',
        'Traiter la cause : inflammation,',
        'infection ou néoplasie',
      ],
    );
    const thalassemie = TshResult(
      branch: Branch.microcytaire,
      title: 'Thalassémie suspectée',
      lines: [
        'Électrophorèse de l\'hémoglobine',
        'NFS des parents',
        'Avis hématologique',
      ],
    );
    const myelogramme = TshResult(
      title: 'Myélogramme',
      lines: [
        'Suspicion d\'anomalie médullaire',
        '(aplasie, myélodysplasie, envahissement)',
        'Explorer la moelle : myélogramme,',
        'avis hématologique',
      ],
    );
    const hemolyseAutoImmune = TshResult(
      branch: Branch.normocytaire,
      title: 'Anémie hémolytique auto-immune',
      lines: [
        'Réticulocytes élevés + Coombs positif',
        'Corticoïdes, avis hématologique',
      ],
    );
    const hemolyseMecanique = TshResult(
      branch: Branch.normocytaire,
      title: 'Hémolyse mécanique ou corpusculaire',
      lines: [
        'Coombs négatif : schizocytes,',
        'enzymopathie, membrane',
        'Avis hématologique',
      ],
    );
    const carenceB12Folates = TshResult(
      branch: Branch.normocytaire,
      title: 'Carence en vitamine B12 ou folates',
      lines: [
        'Dosage : vitamine B12, folates',
        'Traitement substitutif',
        'Recherche de la cause',
      ],
    );
    const maladieChronique = TshResult(
      branch: Branch.normocytaire,
      title: 'Anémie de maladie chronique',
      lines: [
        'Insuffisance rénale : érythropoïétine',
        'Inflammation ou hypothyroïdie :',
        'traiter la cause',
      ],
    );
    const carenceB12 = TshResult(
      branch: Branch.macrocytaire,
      title: 'Carence en vitamine B12',
      lines: [
        'B12 basse : carence en vitamine B12',
        'Anticorps anti-facteur intrinsèque,',
        'recherche d\'une cause gastrique,',
        'avis hématologique',
      ],
    );
    const carenceFolates = TshResult(
      branch: Branch.macrocytaire,
      title: 'Carence en folates',
      lines: [
        'Folates bas : acide folique',
        'Recherche de la cause',
        '(alcool, malabsorption, médicaments)',
      ],
    );
    const macrocytoseNonMegalo = TshResult(
      branch: Branch.macrocytaire,
      title: 'Macrocytose non mégaloblastique',
      lines: [
        'Alcool, hypothyroïdie, hépatopathie',
        'Corriger la cause, surveillance',
      ],
    );

    final microInflammatoire = TshQuestion(
      branch: Branch.microcytaire,
      title: 'Syndrome inflammatoire ?',
      detail: 'Ferritine normale ou élevée\nCRP élevée ?',
      answers: [
        const TshAnswer('Oui', anemiInflammatoire),
        TshAnswer(
          'Non',
          TshQuestion(
            branch: Branch.microcytaire,
            title: 'Suspicion de thalassémie ?',
            detail:
                'Ferritine et CRP normales\nNFS des parents, électrophorèse Hb',
            answers: const [
              TshAnswer('Oui', thalassemie),
              TshAnswer('Non', myelogramme),
            ],
          ),
        ),
      ],
    );

    final micro = TshQuestion(
      branch: Branch.microcytaire,
      title: 'Ferritine ?',
      detail: 'Anémie hypochrome microcytaire\n(VGM < 80 fL)',
      answers: [
        const TshAnswer('Basse', carenceFer),
        TshAnswer('Normale ou élevée', microInflammatoire),
      ],
    );

    final normoCoombs = TshQuestion(
      branch: Branch.normocytaire,
      title: 'Test de Coombs direct ?',
      answers: const [
        TshAnswer('Positif', hemolyseAutoImmune),
        TshAnswer('Négatif', hemolyseMecanique),
      ],
    );

    final normoPeripherique = TshQuestion(
      branch: Branch.normocytaire,
      title: 'Insuffisance rénale, inflammation\nou hypothyroïdie ?',
      answers: [
        const TshAnswer('Oui', maladieChronique),
        const TshAnswer('Non', myelogramme),
      ],
    );

    final normoB12 = TshQuestion(
      branch: Branch.normocytaire,
      title: 'Vitamine B12 ou folates ?',
      answers: [
        const TshAnswer('Basse', carenceB12Folates),
        TshAnswer('Normale', normoPeripherique),
      ],
    );

    final normoFerritine = TshQuestion(
      branch: Branch.normocytaire,
      title: 'Ferritine ?',
      detail: 'Anémie arégénérative',
      answers: [
        const TshAnswer('Basse', carenceFer),
        TshAnswer('Normale ou élevée', normoB12),
      ],
    );

    final normo = TshQuestion(
      branch: Branch.normocytaire,
      title: 'Réticulocytes ?',
      detail: 'Anémie normochrome normocytaire\n(80 < VGM < 100 fL)',
      answers: [
        TshAnswer('Élevés', normoCoombs),
        TshAnswer('Normaux ou bas', normoFerritine),
      ],
    );

    final macroNonMegalo = TshQuestion(
      branch: Branch.macrocytaire,
      title: 'Cause toxique ou métabolique ?',
      detail: 'Alcool, hypothyroïdie, hépatopathie',
      answers: const [
        TshAnswer('Oui', macrocytoseNonMegalo),
        TshAnswer('Non', myelogramme),
      ],
    );

    final macroReticulo = TshQuestion(
      branch: Branch.macrocytaire,
      title: 'Réticulocytes ?',
      answers: [
        TshAnswer('Élevés', hemolyseMecanique),
        TshAnswer('Normaux ou bas', macroNonMegalo),
      ],
    );

    final macroFolates = TshQuestion(
      branch: Branch.macrocytaire,
      title: 'Folates ?',
      detail: 'Anémie normochrome macrocytaire\n(VGM > 100 fL)',
      answers: [
        const TshAnswer('Basse', carenceFolates),
        TshAnswer('Normaux', macroReticulo),
      ],
    );

    final macro = TshQuestion(
      branch: Branch.macrocytaire,
      title: 'Vitamine B12 ?',
      answers: [
        const TshAnswer('Basse', carenceB12),
        TshAnswer('Normale', macroFolates),
      ],
    );

    return TshQuestion(
      title: 'Quelle orientation ?',
      detail: 'Selon le VGM et la chromie des hématies',
      answers: [
        TshAnswer('Anémie hypochrome microcytaire', micro),
        TshAnswer('Anémie normochrome normocytaire', normo),
        TshAnswer('Anémie normochrome macrocytaire', macro),
      ],
    );
  }
}

class WizardScreen extends StatefulWidget {
  const WizardScreen({super.key});

  @override
  State<WizardScreen> createState() => _WizardScreenState();
}

class _WizardScreenState extends State<WizardScreen> {
  Object _current = TshTree.root();
  final List<TshQuestion> _stack = [];
  final List<String> _path = [];
  Branch? _lastBranch;

  bool get _canGoBack => _stack.isNotEmpty;

  Branch? get _currentBranch => switch (_current) {
    TshQuestion(:final branch) => branch,
    TshResult(:final branch) => branch,
    _ => null,
  };

  Branch? get _branch => _currentBranch ?? _lastBranch;

  void _choose(TshAnswer answer) {
    setState(() {
      if (_current is TshQuestion) {
        final question = _current as TshQuestion;
        _stack.add(question);
        if (question.branch != null) _lastBranch = question.branch;
        _path.add(answer.label.split('\n').first);
      }
      _current = answer.next;
    });
  }

  void _back() {
    setState(() {
      if (_stack.isNotEmpty) {
        _current = _stack.removeLast();
        _path.removeLast();
      }
    });
  }

  void _reset() {
    setState(() {
      _current = TshTree.root();
      _stack.clear();
      _path.clear();
      _lastBranch = null;
    });
  }

  Color _accent(ColorScheme scheme) {
    return switch (_branch) {
      Branch.microcytaire => Colors.indigo.shade600,
      Branch.normocytaire => Colors.teal.shade700,
      Branch.macrocytaire => Colors.deepPurple.shade500,
      null => scheme.primary,
    };
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final accent = _accent(theme.colorScheme);
    final bottom = MediaQuery.of(context).padding.bottom;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: accent.withValues(alpha: 0.14),
        leading: _canGoBack
            ? IconButton(
                icon: const Icon(Icons.arrow_back),
                tooltip: 'Retour',
                onPressed: _back,
              )
            : null,
        title: Text(
          'Algorithme Anémie',
          style: TextStyle(
            color: accent,
            fontWeight: FontWeight.bold,
            fontSize: 22,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(16, 16, 16, 100 + bottom),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (_path.isNotEmpty) ...[
              _PathBar(path: _path, accent: accent),
              const SizedBox(height: 12),
            ],
            switch (_current) {
              TshQuestion(:final answers, :final title, :final detail) =>
                _QuestionView(
                  title: title,
                  detail: detail,
                  branch: _branch,
                  accent: accent,
                  answers: answers,
                  onChoose: _choose,
                ),
              TshResult(:final title, :final lines) => _ResultView(
                title: title,
                lines: lines,
                branch: _branch,
                accent: accent,
                onRestart: _reset,
              ),
              _ => const SizedBox.shrink(),
            },
            const SizedBox(height: 16),
            Text(
              'Outil d\'aide à la décision. Ne remplace pas '
              'l\'avis d\'un professionnel de santé.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.outline,
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: Padding(
        padding: const EdgeInsets.only(bottom: 24),
        child: FloatingActionButton(
          tooltip: 'Accueil',
          backgroundColor: accent,
          foregroundColor: Colors.white,
          onPressed: _reset,
          child: const Icon(Icons.home),
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
    );
  }
}

class _BranchPill extends StatelessWidget {
  const _BranchPill({required this.branch, required this.accent});

  final Branch? branch;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final label = switch (branch) {
      Branch.microcytaire => 'Microcytaire',
      Branch.normocytaire => 'Normocytaire',
      Branch.macrocytaire => 'Macrocytaire',
      null => 'Algorithme',
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: accent.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: accent,
          fontWeight: FontWeight.bold,
          fontSize: 13,
        ),
      ),
    );
  }
}

class _QuestionView extends StatelessWidget {
  const _QuestionView({
    required this.title,
    required this.detail,
    required this.branch,
    required this.accent,
    required this.answers,
    required this.onChoose,
  });

  final String title;
  final String? detail;
  final Branch? branch;
  final Color accent;
  final List<TshAnswer> answers;
  final void Function(TshAnswer) onChoose;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      color: theme.colorScheme.surfaceContainerHighest,
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(Icons.help_outline, size: 28, color: accent),
                if (branch != null) ...[
                  const SizedBox(width: 8),
                  _BranchPill(branch: branch, accent: accent),
                ],
              ],
            ),
            const SizedBox(height: 16),
            Text(
              title,
              style: theme.textTheme.headlineSmall?.copyWith(
                color: accent,
                fontWeight: FontWeight.bold,
              ),
            ),
            if (detail != null) ...[
              const SizedBox(height: 8),
              Text(
                detail!,
                style: theme.textTheme.bodyLarge?.copyWith(height: 1.6),
              ),
            ],
            const SizedBox(height: 24),
            for (final answer in answers) ...[
              FilledButton(
                onPressed: () => onChoose(answer),
                style: FilledButton.styleFrom(
                  backgroundColor: accent,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 18),
                  textStyle: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: Text(answer.label, textAlign: TextAlign.center),
              ),
              if (answer != answers.last) const SizedBox(height: 12),
            ],
          ],
        ),
      ),
    );
  }
}

class _ResultView extends StatelessWidget {
  const _ResultView({
    required this.title,
    required this.lines,
    required this.branch,
    required this.accent,
    required this.onRestart,
  });

  final String title;
  final List<String> lines;
  final Branch? branch;
  final Color accent;
  final VoidCallback onRestart;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Card(
          elevation: 2,
          color: accent.withValues(alpha: 0.14),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 20),
            child: Column(
              children: [
                Icon(Icons.check_circle_outline, size: 56, color: accent),
                const SizedBox(height: 16),
                _BranchPill(branch: branch, accent: accent),
                const SizedBox(height: 12),
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.headlineMedium?.copyWith(
                    color: accent,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                for (final line in lines) ...[
                  const SizedBox(height: 6),
                  Text(
                    line,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: theme.colorScheme.onSurface,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        OutlinedButton.icon(
          onPressed: onRestart,
          icon: const Icon(Icons.home),
          label: const Text('Retour à l\'accueil'),
          style: OutlinedButton.styleFrom(
            padding: const EdgeInsets.symmetric(vertical: 14),
          ),
        ),
      ],
    );
  }
}

class _PathBar extends StatelessWidget {
  const _PathBar({required this.path, required this.accent});

  final List<String> path;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      color: theme.colorScheme.surfaceContainerHighest,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Wrap(
          spacing: 8,
          runSpacing: 4,
          children: [
            Icon(Icons.route, size: 18, color: accent),
            for (final entry in path) Chip(label: Text(entry)),
          ],
        ),
      ),
    );
  }
}
