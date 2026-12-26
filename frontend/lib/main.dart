import 'package:flutter/material.dart';
import 'services/api_service.dart';
import 'screens/auth_screen.dart';
import 'screens/home_screen.dart';
import 'utils/theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const SchemeFinderApp());
}

class SchemeFinderApp extends StatefulWidget {
  const SchemeFinderApp({super.key});
  @override
  State<SchemeFinderApp> createState() => _SchemeFinderAppState();
}

class _SchemeFinderAppState extends State<SchemeFinderApp> {
  final api = ApiService.instance;
  late final Future<void> startup = api.restore();

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Scheme Finder',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(),
      // Switch the navigator itself on login/logout so protected detail pages
      // cannot remain visible above the login screen after token expiry.
      home: FutureBuilder<void>(
        future: startup,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Scaffold(body: Center(child: CircularProgressIndicator()));
          }
          return ValueListenableBuilder<bool>(
            valueListenable: api.auth,
            builder: (context, signedIn, _) => Navigator(
              key: ValueKey(signedIn),
              onGenerateRoute: (_) => MaterialPageRoute(
                builder: (_) => signedIn ? const HomeShell() : const LoginScreen(),
              ),
            ),
          );
        },
      ),
    );
  }
}
