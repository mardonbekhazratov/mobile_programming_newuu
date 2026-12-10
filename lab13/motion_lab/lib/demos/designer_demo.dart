import 'package:material_ui/material_ui.dart';
import 'package:lottie/lottie.dart';
import 'package:rive/rive.dart';

class DesignerDemo extends StatefulWidget {
  const DesignerDemo({super.key});

  @override
  State<DesignerDemo> createState() => _DesignerDemoState();
}

class _DesignerDemoState extends State<DesignerDemo>
    with SingleTickerProviderStateMixin {
  late final AnimationController _lottie = AnimationController(vsync: this);
  bool _liked = false;
  StateMachineController? _riveController;
  SMITrigger? _bump;

  @override
  void dispose() {
    _lottie.dispose();
    _riveController?.dispose();
    super.dispose();
  }

  void _toggleLike() {
    setState(() => _liked = !_liked);
    if (_liked) {
      _lottie.forward();
    } else {
      _lottie.reverse();
    }
  }

  void _onRiveInit(Artboard artboard) {
    final controller =
        StateMachineController.fromArtboard(artboard, 'bumpy');
    if (controller != null) {
      artboard.addController(controller);
      _riveController = controller;
      _bump = controller.findInput<bool>('bump') as SMITrigger?;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Lottie and Rive')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text('Lottie: tap the heart to toggle forward / reverse'),
          GestureDetector(
            onTap: _toggleLike,
            child: Lottie.asset(
              'assets/lottie/heart.json',
              controller: _lottie,
              height: 180,
              onLoaded: (composition) {
                _lottie.duration = composition.duration;
              },
            ),
          ),
          Center(child: Text(_liked ? 'Liked' : 'Tap to like')),
          const SizedBox(height: 24),
          const Text('Rive: state machine driven from Flutter'),
          SizedBox(
            height: 240,
            child: RiveAnimation.asset(
              'assets/rive/vehicles.riv',
              fit: BoxFit.contain,
              onInit: _onRiveInit,
            ),
          ),
          const SizedBox(height: 8),
          FilledButton(
            onPressed: () => _bump?.fire(),
            child: const Text('Bump'),
          ),
        ],
      ),
    );
  }
}
