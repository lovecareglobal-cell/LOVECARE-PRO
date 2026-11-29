// lib/select_language_screen.dart
// Language picker screen. Uses services/translations.dart (same system as all converted screens).
// Has a const constructor so `const SelectLanguageScreen()` in main.dart compiles.
import 'package:flutter/material.dart';
import 'services/language_service.dart';
import 'services/translations.dart';

class SelectLanguageScreen extends StatelessWidget {
  const SelectLanguageScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final current = LanguageService.instance.locale.languageCode;
    final langs = LanguageService.languageNames.entries.toList();
    return Scaffold(
      appBar: AppBar(title: Text(tr('selectLanguage'))),
      body: ListView.builder(
        itemCount: langs.length,
        itemBuilder: (context, i) {
          final code = langs[i].key;
          final name = langs[i].value;
          final selected = code == current;
          return ListTile(
            title: Text(name),
            subtitle: Text(code),
            trailing: selected ? const Icon(Icons.check, color: Colors.green) : null,
            selected: selected,
            onTap: () async {
              await LanguageService.instance.setLanguage(code);
              if (context.mounted) Navigator.pop(context);
            },
          );
        },
      ),
    );
  }
}
