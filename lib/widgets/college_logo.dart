import 'package:material_ui/material_ui.dart';

/// Displays the official St. Xavier's College (Autonomous), Mumbai crest,
/// choosing the light- or dark-background variant based on the active theme.
class CollegeLogo extends StatelessWidget {
  const CollegeLogo({super.key, this.height = 72});

  static const String lightAsset = 'assets/images/st_xaviers_logo.png';
  static const String darkAsset = 'assets/images/st_xaviers_logo_dark.png';

  final double height;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Image.asset(
      isDark ? darkAsset : lightAsset,
      height: height,
      fit: BoxFit.contain,
      semanticLabel: "St. Xavier's College (Autonomous), Mumbai logo",
    );
  }
}
