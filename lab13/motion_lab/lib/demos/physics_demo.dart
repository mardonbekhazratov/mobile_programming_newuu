import 'package:material_ui/material_ui.dart';
import 'package:flutter/physics.dart';

class PhysicsDemo extends StatefulWidget {
  const PhysicsDemo({super.key});

  @override
  State<PhysicsDemo> createState() => _PhysicsDemoState();
}

class _PhysicsDemoState extends State<PhysicsDemo>
    with TickerProviderStateMixin {
  late final AnimationController _controller =
      AnimationController.unbounded(vsync: this);
  late final AnimationController _dropController =
      AnimationController(vsync: this);

  Alignment _dragAlignment = Alignment.center;
  Animation<Alignment> _animation =
      const AlwaysStoppedAnimation(Alignment.center);
  bool _bouncing = false;

  @override
  void initState() {
    super.initState();
    _controller.addListener(
      () => setState(() => _dragAlignment = _animation.value),
    );
    _dropController.addStatusListener((status) {
      if (status == AnimationStatus.completed && !_bouncing) {
        _bouncing = true;
        const bounce = SpringDescription(mass: 1, stiffness: 220, damping: 8);
        _dropController.animateWith(
          SpringSimulation(bounce, 1.0, 1.0, -3.5),
        );
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _dropController.dispose();
    super.dispose();
  }

  void _runSpring(Offset pixelsPerSecond, Size size) {
    _animation = _controller.drive(
      AlignmentTween(begin: _dragAlignment, end: Alignment.center),
    );
    final velocity = Offset(
      pixelsPerSecond.dx / size.width,
      pixelsPerSecond.dy / size.height,
    ).distance;
    const spring = SpringDescription(mass: 1, stiffness: 180, damping: 12);
    _controller.animateWith(SpringSimulation(spring, 0, 1, -velocity));
  }

  void _dropBall() {
    _bouncing = false;
    _dropController.value = 0;
    _dropController.animateWith(GravitySimulation(2.0, 0, 1, 0));
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Physics: spring & gravity')),
      body: Stack(
        children: [
          GestureDetector(
            onPanDown: (_) => _controller.stop(),
            onPanUpdate: (details) => setState(() {
              _dragAlignment += Alignment(
                details.delta.dx / (size.width / 2),
                details.delta.dy / (size.height / 2),
              );
            }),
            onPanEnd: (details) =>
                _runSpring(details.velocity.pixelsPerSecond, size),
            child: Align(
              alignment: _dragAlignment,
              child: const Card(
                child: Padding(
                  padding: EdgeInsets.all(24),
                  child: FlutterLogo(size: 96),
                ),
              ),
            ),
          ),
          AnimatedBuilder(
            animation: _dropController,
            builder: (context, child) => Align(
              alignment: Alignment(0.75, _dropController.value * 1.8 - 0.9),
              child: child,
            ),
            child: const CircleAvatar(
              radius: 20,
              backgroundColor: Colors.teal,
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _dropBall,
        icon: const Icon(Icons.arrow_downward),
        label: const Text('Drop'),
      ),
    );
  }
}
