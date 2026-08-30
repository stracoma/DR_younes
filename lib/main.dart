import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'screens/anemia_screen.dart';
import 'screens/diabeto_screen.dart';
import 'screens/hepatitis_screen.dart';
import 'screens/pediatrie_screen.dart';
import 'screens/pregnancy_screen.dart';
import 'screens/rcv_screen.dart';
import 'screens/thyroid_screen.dart';

void main() {
  runApp(const DrYounesApp());
}

class DrYounesApp extends StatelessWidget {
  const DrYounesApp({super.key});

  static final DateTime _validUntil = DateTime(2028, 12, 31);

  bool get _isExpired {
    final now = DateTime.now();
    return now.isAfter(_validUntil);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Youzahabou',
      debugShowCheckedModeBanner: false,
      locale: const Locale('fr'),
      supportedLocales: const [Locale('fr')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
        useMaterial3: true,
      ),
      home: _isExpired ? const ExpiredScreen() : const HomeScreen(),
    );
  }
}

class ExpiredScreen extends StatelessWidget {
  const ExpiredScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color.fromARGB(40, 100, 0, 0),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            'Date limite dépassée.\nVeuillez contacter :\nyounesbis@doctor.com',
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.red,
              fontWeight: FontWeight.bold,
              fontSize: 18,
            ),
          ),
        ),
      ),
    );
  }
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  static const _apps = <_AppEntry>[
    _AppEntry(
      title: 'Anémie',
      subtitle: 'Algorithme décisionnel',
      icon: Icons.bloodtype,
      color: Colors.teal,
      screen: WizardScreen(),
    ),
    _AppEntry(
      title: 'Thyroïde',
      subtitle: 'TSH, hypo/hyperthyroïdie',
      icon: Icons.monitor_heart,
      color: Colors.blue,
      screen: HomePage(),
    ),
    _AppEntry(
      title: 'Grossesse',
      subtitle: 'Calculatrice, DDR, DPA',
      icon: Icons.pregnant_woman,
      color: Colors.pink,
      screen: PregnancyHomeScreen(),
    ),
    _AppEntry(
      title: 'Hépatite B',
      subtitle: 'Sérologie VHB',
      icon: Icons.science,
      color: Colors.indigo,
      screen: SerologyScreen(),
    ),
    _AppEntry(
      title: 'Diabeto',
      subtitle: 'LDL, GAJ/HbA1c, DFG',
      icon: Icons.bloodtype_outlined,
      color: Colors.orange,
      screen: DiabetoHomeScreen(),
    ),
    _AppEntry(
      title: 'Risque Cardiovasculaire',
      subtitle: 'Score SCORE2 / SCORE2-Diabetes',
      icon: Icons.favorite,
      color: Colors.red,
      screen: ScoreCvScreen(),
    ),
    _AppEntry(
      title: 'Croissance Pédiatrique',
      subtitle: 'Courbes OMS 0-19 ans',
      icon: Icons.child_care,
      color: Colors.green,
      screen: PediatrieHomeScreen(),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          '           Dr A.Younes\nyounesbi@doctor.com',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontStyle: FontStyle.italic,
            fontSize: 14,
          ),
        ),
        centerTitle: true,
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 8),
              Icon(
                Icons.local_hospital,
                size: 64,
                color: Theme.of(context).colorScheme.primary,
              ),
              const SizedBox(height: 8),
              Text(
                'Choisissez un outil clinique',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 24),
              for (final app in _apps) ...[
                _AppCard(app: app),
                const SizedBox(height: 12),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _AppEntry {
  const _AppEntry({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.screen,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final Widget screen;
}

class _AppCard extends StatelessWidget {
  const _AppCard({required this.app});

  final _AppEntry app;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      elevation: 2,
      color: theme.colorScheme.surfaceContainerHighest,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => Navigator.of(
          context,
        ).push(MaterialPageRoute(builder: (_) => app.screen)),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: app.color.withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                ),
                child: Icon(app.icon, size: 34, color: app.color),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      app.title,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      app.subtitle,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right),
            ],
          ),
        ),
      ),
    );
  }
}
