import 'package:flutter/material.dart';

class SideMenu extends StatelessWidget {
   final String currentRoute;
   final Function(String) onSelectRoute;

  const SideMenu({
    super.key,
    required this.currentRoute,
    required this.onSelectRoute,
  });

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          const DrawerHeader(
            decoration: BoxDecoration(color: Color.fromARGB(255, 3, 3, 3)),
            child: Text(
              'Reader Menu',
              style: TextStyle(color: Colors.white, fontSize: 24),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.home),
            title: const Text('Home / Introduction'),
            selected: currentRoute == 'home',
            onTap: () {
              onSelectRoute('home');
              Navigator.pop(context);
            },
          ),
          ListTile(
            leading: const Icon(Icons.picture_as_pdf),
            title: const Text('Epub Reader'),
            selected: currentRoute == 'epub',
            onTap: () {
              onSelectRoute('epub');
              Navigator.pop(context);
            },
          ),
          ListTile(
            leading: const Icon(Icons.menu_book),
            title: const Text('Webnovels & Media'),
            selected: currentRoute == 'Webnovels',
            onTap: () {
              onSelectRoute('Webnovels');
              Navigator.pop(context);
            },
          ),
        ]
      )

    );
  }
}