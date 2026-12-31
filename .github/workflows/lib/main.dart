import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'data/content_db.dart';
import 'data/user_db.dart';
import 'screens/home_shell.dart';
import 'state/app_state.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final contentDb = await ContentDatabase.open();
  final userDb = await UserDatabase.open();
  final appState = AppState(contentDb: contentDb, userDb: userDb);
  runApp(NannoolApp(appState: appState));
}

class NannoolApp extends StatelessWidget {
  const NannoolApp({super.key, required this.appState});

  final AppState appState;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: appState,
      builder: (context, _) {
        return MaterialApp(
          title: 'நன்னூல்',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light(),
          darkTheme: AppTheme.dark(),
          themeMode: appState.themeMode,
          locale: const Locale('ta', 'IN'),
          supportedLocales: const [Locale('ta', 'IN'), Locale('en', 'US')],
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          builder: (context, child) {
            final media = MediaQuery.of(context);
            final combinedScaler = media.textScaler.scale(1.0) * appState.textScale;
            return MediaQuery(
              data: media.copyWith(
                textScaler: TextScaler.linear(combinedScaler.clamp(1.0, 2.5)),
              ),
              child: child ?? const SizedBox.shrink(),
            );
          },
          home: HomeShell(appState: appState),
        );
      },
    );
  }
}
