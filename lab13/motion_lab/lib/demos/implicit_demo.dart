import 'package:material_ui/material_ui.dart';

class ImplicitDemo extends StatefulWidget {
  const ImplicitDemo({super.key});

  @override
  State<ImplicitDemo> createState() => _ImplicitDemoState();
}

class _ImplicitDemoState extends State<ImplicitDemo> {
  bool _big = false;
  int _count = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Implicit animations')),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 600),
              curve: Curves.easeInOut,
              width: _big ? 220 : 100,
              height: _big ? 220 : 100,
              decoration: BoxDecoration(
                color: _big ? Colors.teal : Colors.orange,
                borderRadius: BorderRadius.circular(_big ? 48 : 8),
              ),
            ),
            const SizedBox(height: 16),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              transitionBuilder: (child, animation) => FadeTransition(
                opacity: animation,
                child: ScaleTransition(scale: animation, child: child),
              ),
              child: Text(
                '$_count',
                key: ValueKey(_count),
                style: Theme.of(context).textTheme.headlineMedium,
              ),
            ),
            const SizedBox(height: 12),
            AnimatedOpacity(
              opacity: _big ? 1.0 : 0.2,
              duration: const Duration(milliseconds: 400),
              child: AnimatedDefaultTextStyle(
                duration: const Duration(milliseconds: 500),
                style: TextStyle(
                  fontSize: _big ? 22 : 14,
                  color: _big ? Colors.teal : Colors.orange,
                  fontWeight: FontWeight.bold,
                ),
                child: const Text('Hello, motion!'),
              ),
            ),
            AnimatedPadding(
              padding: EdgeInsets.all(_big ? 20 : 4),
              duration: const Duration(milliseconds: 500),
              child: SizedBox(
                width: 220,
                child: AnimatedAlign(
                  alignment: _big ? Alignment.centerRight : Alignment.centerLeft,
                  duration: const Duration(milliseconds: 600),
                  curve: Curves.easeOutBack,
                  child: const Icon(Icons.circle, size: 16, color: Colors.teal),
                ),
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => setState(() {
          _big = !_big;
          _count++;
        }),
        child: const Icon(Icons.play_arrow),
      ),
    );
  }
}
