import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

class SafeMateLogo extends StatelessWidget {
  const SafeMateLogo({
    super.key,
    this.size = 46,
    this.onDarkBackground = false,
  });

  final double size;
  final bool onDarkBackground;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: onDarkBackground ? Colors.white : AppTheme.softPink,
        borderRadius: BorderRadius.circular(size * 0.34),
      ),
      child: Icon(
        Icons.health_and_safety_rounded,
        color: AppTheme.navy,
        size: size * 0.58,
      ),
    );
  }
}
