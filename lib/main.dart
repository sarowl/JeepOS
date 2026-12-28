import 'package:material_ui/material_ui.dart';

import 'screens/loading_screen.dart';
import 'screens/login_screen.dart';
import 'screens/screen_widgets.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Jeep OS',
      debugShowCheckedModeBanner: false,
      theme: jeepTheme,
      home: const LoadingScreen(),
      routes: {'/login': (_) => const LoginScreen()},
    );
  }
}
