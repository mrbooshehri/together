import 'package:flutter/services.dart';

/// Loads the bundled production fonts for synthetic widget/golden rendering.
/// Flutter's default test font is Ahem, which is not useful for typography
/// geometry or owner review.
Future<void> loadTogetherTestFonts() async {
  for (final (family, assets) in const [
    ('MaterialIcons', ['fonts/MaterialIcons-Regular.otf']),
    (
      'packages/lucide_icons_flutter/Lucide',
      ['packages/lucide_icons_flutter/assets/lucide.ttf'],
    ),
    (
      'DMSans',
      [
        'assets/fonts/dm_sans/DMSans-Regular.ttf',
        'assets/fonts/dm_sans/DMSans-Medium.ttf',
        'assets/fonts/dm_sans/DMSans-SemiBold.ttf',
        'assets/fonts/dm_sans/DMSans-Bold.ttf',
      ],
    ),
    (
      'Vazirmatn',
      [
        'assets/fonts/vazirmatn/Vazirmatn-Regular.ttf',
        'assets/fonts/vazirmatn/Vazirmatn-Medium.ttf',
        'assets/fonts/vazirmatn/Vazirmatn-SemiBold.ttf',
        'assets/fonts/vazirmatn/Vazirmatn-Bold.ttf',
      ],
    ),
  ]) {
    final loader = FontLoader(family);
    for (final asset in assets) {
      loader.addFont(rootBundle.load(asset));
    }
    await loader.load();
  }
}
