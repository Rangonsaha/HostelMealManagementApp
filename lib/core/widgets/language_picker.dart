import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hostel_meal/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

import 'package:hostel_meal/core/design/tokens.dart';
import 'package:hostel_meal/core/design/typography.dart';
import 'package:hostel_meal/core/l10n.dart';
import 'package:hostel_meal/core/language.dart';

/// Each language is named in its own script, so it can be found whichever language is showing.
String languageName(AppLanguage language, AppLocalizations l) => switch (language) {
  AppLanguage.system => l.languageSystem,
  AppLanguage.en => 'English',
  AppLanguage.bn => 'বাংলা',
};

/// What the language row shows as its current value.
String currentLanguageLabel(BuildContext context, AppLanguage language) {
  final l = context.l10n;
  if (language != AppLanguage.system) return languageName(language, l);
  final shown = Localizations.localeOf(context).languageCode == 'bn' ? 'বাংলা' : 'English';
  return '${l.languageSystem} ($shown)';
}

Future<void> showLanguagePicker(BuildContext context, WidgetRef ref) async {
  final current = ref.read(languageProvider);
  final picked = await showModalBottomSheet<AppLanguage>(
    context: context,
    builder: (sheet) {
      final p = sheet.palette;
      final l = sheet.l10n;
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(Space.page, 0, Space.page, Space.x4),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.only(bottom: Space.x2),
                child: Text(l.language, style: AppType.heading.copyWith(color: p.textPrimary)),
              ),
              RadioGroup<AppLanguage>(
                groupValue: current,
                onChanged: (v) => Navigator.of(sheet).pop(v),
                child: Column(
                  children: [
                    for (final option in AppLanguage.values)
                      RadioListTile<AppLanguage>(
                        value: option,
                        contentPadding: EdgeInsets.zero,
                        title: Text(languageName(option, l)),
                        subtitle: option == AppLanguage.system
                            ? Text(
                                l.languageSystemCaption(
                                  Localizations.localeOf(context).languageCode == 'bn' ? 'বাংলা' : 'English',
                                ),
                              )
                            : null,
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
  if (picked != null) await ref.read(languageProvider.notifier).set(picked);
}

/// A compact switch for screens shown before sign-in: names the other language.
class LanguageToggle extends ConsumerWidget {
  const LanguageToggle({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bangla = Localizations.localeOf(context).languageCode == 'bn';
    return TextButton.icon(
      onPressed: () => ref.read(languageProvider.notifier).set(bangla ? AppLanguage.en : AppLanguage.bn),
      style: TextButton.styleFrom(foregroundColor: context.palette.textSecondary),
      icon: const Icon(Icons.translate_rounded, size: 18),
      label: Text(bangla ? 'English' : 'বাংলা'),
    );
  }
}
