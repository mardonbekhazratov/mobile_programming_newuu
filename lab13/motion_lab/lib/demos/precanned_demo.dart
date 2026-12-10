import 'package:animations/animations.dart';
import 'package:material_ui/material_ui.dart';

class PrecannedDemo extends StatefulWidget {
  const PrecannedDemo({super.key});

  @override
  State<PrecannedDemo> createState() => _PrecannedDemoState();
}

class _PrecannedDemoState extends State<PrecannedDemo> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Pre-canned (Material motion)')),
      body: PageTransitionSwitcher(
        transitionBuilder: (child, primary, secondary) => FadeThroughTransition(
          animation: primary,
          secondaryAnimation: secondary,
          child: child,
        ),
        child: switch (_tab) {
          0 => const Inbox(key: ValueKey('inbox')),
          1 => const Starred(key: ValueKey('starred')),
          _ => const OnboardingStepView(key: ValueKey('onboarding')),
        },
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (i) => setState(() => _tab = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.inbox), label: 'Inbox'),
          NavigationDestination(icon: Icon(Icons.star), label: 'Starred'),
          NavigationDestination(icon: Icon(Icons.swipe), label: 'Onboarding'),
        ],
      ),
    );
  }
}

class Inbox extends StatelessWidget {
  const Inbox({super.key});

  @override
  Widget build(BuildContext context) => ListView(
        children: [
          for (var i = 1; i <= 5; i++)
            OpenContainer(
              closedBuilder: (context, open) =>
                  ListTile(title: Text('Message $i'), onTap: open),
              openBuilder: (context, close) => Scaffold(
                appBar: AppBar(title: Text('Message $i')),
                body: const Center(child: Text('The tile grew into this page.')),
              ),
            ),
        ],
      );
}

class Starred extends StatelessWidget {
  const Starred({super.key});

  @override
  Widget build(BuildContext context) =>
      const Center(child: Text('No starred messages'));
}

class OnboardingStepView extends StatefulWidget {
  const OnboardingStepView({super.key});

  @override
  State<OnboardingStepView> createState() => _OnboardingStepViewState();
}

class _OnboardingStepViewState extends State<OnboardingStepView> {
  int _step = 0;
  bool _reverse = false;

  static const _titles = [
    'Step 1: Welcome',
    'Step 2: Shared Axis',
    'Step 3: Fade Scale Modal',
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Expanded(
          child: PageTransitionSwitcher(
            reverse: _reverse,
            transitionBuilder: (child, primary, secondary) =>
                SharedAxisTransition(
              animation: primary,
              secondaryAnimation: secondary,
              transitionType: SharedAxisTransitionType.horizontal,
              child: child,
            ),
            child: Center(
              key: ValueKey(_step),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    _titles[_step],
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 16),
                  FilledButton.tonal(
                    onPressed: () => showModal(
                      context: context,
                      configuration: const FadeScaleTransitionConfiguration(),
                      builder: (context) => AlertDialog(
                        title: const Text('FadeScale modal'),
                        content: const Text(
                          'Opened with showModal & FadeScaleTransitionConfiguration.',
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.of(context).pop(),
                            child: const Text('Close'),
                          ),
                        ],
                      ),
                    ),
                    child: const Text('Open dialog'),
                  ),
                ],
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              OutlinedButton(
                onPressed: _step > 0
                    ? () => setState(() {
                          _reverse = true;
                          _step--;
                        })
                    : null,
                child: const Text('Back'),
              ),
              FilledButton(
                onPressed: _step < _titles.length - 1
                    ? () => setState(() {
                          _reverse = false;
                          _step++;
                        })
                    : null,
                child: const Text('Next'),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
