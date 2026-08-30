import 'package:flutter/material.dart';

// Sérologie Hépatite B

class SerologyProfile {
  final bool agHbs;
  final bool antiHbs;
  final bool antiHbc;
  final String title;
  final String description;
  final String statusCategory;
  final Color statusColor;

  SerologyProfile({
    required this.agHbs,
    required this.antiHbs,
    required this.antiHbc,
    required this.title,
    required this.description,
    required this.statusCategory,
    required this.statusColor,
  });
}

class SerologyScreen extends StatefulWidget {
  const SerologyScreen({super.key});

  @override
  State<SerologyScreen> createState() => _SerologyScreenState();
}

class _SerologyScreenState extends State<SerologyScreen> {
  bool _agHbs = false;
  bool _antiHbs = false;
  bool _antiHbc = false;

  final List<SerologyProfile> _allProfiles = [
    SerologyProfile(
      agHbs: false,
      antiHbs: false,
      antiHbc: false,
      title: 'Sujet non immunisé et non infecté',
      description:
          'La personne n\'a jamais rencontré le virus et n\'est pas vaccinée. Elle est réceptive à l\'infection. La vaccination est recommandée.',
      statusCategory: 'Profil Classique (Fréquent)',
      statusColor: Colors.orange,
    ),
    SerologyProfile(
      agHbs: false,
      antiHbs: true,
      antiHbc: false,
      title: 'Immunité acquise par la VACCINATION',
      description:
          'La personne est efficacement protégée par le vaccin. Absences de marqueurs d\'infection naturelle (anti-HBc négatifs).',
      statusCategory: 'Profil Classique (Fréquent)',
      statusColor: Colors.green,
    ),
    SerologyProfile(
      agHbs: false,
      antiHbs: true,
      antiHbc: true,
      title: 'Immunité par GUÉRISON d\'une infection passée',
      description:
          'Infection ancienne guérie spontanément ou sous traitement. La personne est guérie et immunisée naturellement.',
      statusCategory: 'Profil Classique (Fréquent)',
      statusColor: Colors.green,
    ),
    SerologyProfile(
      agHbs: true,
      antiHbs: false,
      antiHbc: true,
      title: 'Infection active par le VHB',
      description:
          'Infection en cours (aiguë ou chronique). Nécessite une évaluation biologique complémentaire (Charge virale ADN VHB, Transaminases).',
      statusCategory: 'Profil Classique (Pathologique)',
      statusColor: Colors.red,
    ),
    SerologyProfile(
      agHbs: false,
      antiHbs: false,
      antiHbc: true,
      title: 'Profil "Ac anti-HBc isolés"',
      description:
          'Plusieurs hypothèses : ancienne infection guérie avec perte des anti-HBs, infection occulte à faible réplication, phase de fenêtre aiguë, ou faux positif.',
      statusCategory: 'Profil Particulier / À explorer',
      statusColor: Colors.purple,
    ),
    SerologyProfile(
      agHbs: true,
      antiHbs: true,
      antiHbc: true,
      title: 'Coexistence Ag HBs et Ac anti-HBs',
      description:
          'Cas rare : peut correspondre à une infection par un mutant d\'échappement du VHB ou à une phase de séroconversion en cours.',
      statusCategory: 'Profil Rare',
      statusColor: Colors.indigo,
    ),
    SerologyProfile(
      agHbs: true,
      antiHbs: false,
      antiHbc: false,
      title: 'Infection très précoce (Primo-infection)',
      description:
          'Phase initiale très précoce (1 à 4 semaines après exposition). Le virus est présent mais la réponse immunitaire (anti-HBc) n\'est pas encore détectable.',
      statusCategory: 'Profil Precoce (Rare)',
      statusColor: Colors.deepOrange,
    ),
    SerologyProfile(
      agHbs: true,
      antiHbs: true,
      antiHbc: false,
      title: 'Profil biologiquement aberrant',
      description:
          'Impossible en physiologie humaine (la synthèse des anti-HBc précède toujours les anti-HBs). Évoquer une erreur de laboratoire ou un faux positif.',
      statusCategory: 'Profil Impossible / Erreur',
      statusColor: Colors.grey.shade700,
    ),
  ];

  SerologyProfile get _currentProfile {
    return _allProfiles.firstWhere(
      (p) =>
          p.agHbs == _agHbs && p.antiHbs == _antiHbs && p.antiHbc == _antiHbc,
    );
  }

  @override
  Widget build(BuildContext context) {
    final profile = _currentProfile;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Simulateur Sérologie VHB'),
        centerTitle: true,
        elevation: 2,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Sélectionnez les marqueurs sérologiques :',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Card(
              elevation: 0,
              color: Theme.of(context).colorScheme.surfaceContainerHighest,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 8.0),
                child: Column(
                  children: [
                    _buildMarkerSwitch(
                      label: 'Ag HBs',
                      subtitle: 'Antigène de surface (Infection)',
                      value: _agHbs,
                      onChanged: (val) => setState(() => _agHbs = val),
                    ),
                    const Divider(height: 1),
                    _buildMarkerSwitch(
                      label: 'Ac anti-HBs',
                      subtitle: 'Anticorps anti-surface (Immunité)',
                      value: _antiHbs,
                      onChanged: (val) => setState(() => _antiHbs = val),
                    ),
                    const Divider(height: 1),
                    _buildMarkerSwitch(
                      label: 'Ac anti-HBc',
                      subtitle: 'Anticorps anti-capside (Contact VHB)',
                      value: _antiHbc,
                      onChanged: (val) => setState(() => _antiHbc = val),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            Card(
              elevation: 4,
              shape: RoundedRectangleBorder(
                side: BorderSide(color: profile.statusColor, width: 2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Chip(
                          label: Text(
                            profile.statusCategory,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          backgroundColor: profile.statusColor,
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      profile.title,
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: profile.statusColor,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      profile.description,
                      style: const TextStyle(fontSize: 15, height: 1.4),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMarkerSwitch({
    required String label,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return SwitchListTile(
      title: Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
      subtitle: Text(subtitle, style: const TextStyle(fontSize: 12)),
      value: value,
      activeThumbColor: value ? Colors.redAccent : Colors.blue,
      secondary: CircleAvatar(
        backgroundColor: value ? Colors.red.shade100 : Colors.grey.shade200,
        child: Text(
          value ? '+' : '-',
          style: TextStyle(
            color: value ? Colors.red : Colors.grey,
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
      ),
      onChanged: onChanged,
    );
  }
}
