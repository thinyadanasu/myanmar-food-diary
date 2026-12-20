import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'router.dart';
import 'theme/app_theme.dart';
import '../features/settings/presentation/settings_providers.dart';
import '../l10n/app_localizations.dart';

class MyanmarFoodDiaryApp extends ConsumerStatefulWidget {
  const MyanmarFoodDiaryApp({super.key});

  @override
  ConsumerState<MyanmarFoodDiaryApp> createState() => _AppState();
}

class _AppState extends ConsumerState<MyanmarFoodDiaryApp> {
  late final GoRouter _router = createRouter();

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      onGenerateTitle: (c) => AppLocalizations.of(c).appTitle,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      routerConfig: _router,
      locale: ref.watch(localeProvider),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
    );
  }
}
