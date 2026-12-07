import 'package:material_ui/material_ui.dart';

/// A round network picture. Offline or on a broken link it shows an icon,
/// never Flutter's red error box.
class Avatar extends StatelessWidget {
  const Avatar(this.url, {super.key, this.size = 48});
  final String url;
  final double size;

  @override
  Widget build(BuildContext context) {
    return ClipOval(
      child: Image.network(
        url,
        width: size,
        height: size,
        fit: BoxFit.cover,
        errorBuilder: (context, _, _) => Container(
          width: size,
          height: size,
          color: Theme.of(context).colorScheme.surfaceContainerHighest,
          child: Icon(
            Icons.person_outline,
            size: size * 0.6,
            color: Theme.of(context).colorScheme.outline,
          ),
        ),
      ),
    );
  }
}
