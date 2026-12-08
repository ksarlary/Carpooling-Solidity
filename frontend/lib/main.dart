import 'package:material_ui/material_ui.dart';

import 'screens/home_screen.dart';

void main() => runApp(const CarpoolingApp());

class CarpoolingApp extends StatelessWidget {
  const CarpoolingApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Covoiturage',
    debugShowCheckedModeBanner: false,
    locale: const Locale('fr'),
    supportedLocales: const [Locale('fr')],
    localizationsDelegates: GlobalMaterialLocalizations.delegates,
    theme: ThemeData(
      useMaterial3: true,
      colorSchemeSeed: Colors.indigo,
      inputDecorationTheme: const InputDecorationTheme(
        border: OutlineInputBorder(),
      ),
    ),
    home: const HomeScreen(),
  );
}
