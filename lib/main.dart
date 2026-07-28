import 'package:flutter/material.dart';
import 'screens/sidemenu.dart';
import 'screens/homescreen.dart';
import 'screens/epubscreen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Living Library',

      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color.fromARGB(255, 9, 9, 9),
        primaryColor: const Color.fromARGB(255, 6, 6, 6),
        colorScheme: ColorScheme.dark(
          primary: const Color.fromARGB(255, 97, 135, 3),
          secondary: const Color.fromARGB(255, 97, 135, 3),
          surface: Colors.grey[900]!,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color.fromARGB(255, 0, 0, 0),
          foregroundColor: Colors.white,
          elevation: 0,
        ),
        drawerTheme: const DrawerThemeData(
          backgroundColor: Color.fromARGB(255, 6, 6, 6),
        ),
        textTheme: const TextTheme(
          bodyLarge: TextStyle(color: Colors.white),
          bodyMedium: TextStyle(color: Colors.white),
          titleLarge: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
      ),
      home: const AppHomeScaffold(),
    );
  }
}

class AppHomeScaffold extends StatefulWidget {
  const AppHomeScaffold({super.key});

  @override
  State<AppHomeScaffold> createState() => _AppHomeScaffoldState();
}

class _AppHomeScaffoldState extends State<AppHomeScaffold> {
  String _currentRoute = 'home';

  @override
  Widget build(BuildContext context) {
    Widget activeBody;
    String appBarTitle = 'Home';

    switch (_currentRoute) {
      case 'epub':
        appBarTitle = 'Epub Viewer';
        activeBody = const EpubScreen();
        break;
      
      case 'Webnovels':
        appBarTitle = 'Webnovels';
        activeBody = const Center(child: Text('Webnovels Screen WIP'));
        break;      

      case 'home':
      default:
        appBarTitle = 'Home';
        activeBody = HomeScreen(
          onOpenEpubPressed: () => setState(() => _currentRoute = 'epub'),
          onOpenChaptersPressed: () => setState(() => _currentRoute = 'Webnovels'),
        );
        break;
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(appBarTitle),
      ),
      drawer: SideMenu(
        currentRoute: _currentRoute,
        onSelectRoute: (route) {
          setState(() {
            _currentRoute = route;
          });
        },
      ),
      body: activeBody,
    );
  }
}

