import 'package:flutter/material.dart';

class HomeScreen extends StatelessWidget {
  final VoidCallback onOpenEpubPressed;
  final VoidCallback onOpenChaptersPressed;

  const HomeScreen({super.key, required this.onOpenEpubPressed, required this.onOpenChaptersPressed});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Welcome to the Living Library!',
            style: TextStyle(
              fontSize: 26, 
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'This is the hub between worlds, where all kinds of reality, be it sci-fi, fantasy, horror, or others can be glimpsed. Beware that the library is alive and is constantly expanding its reach',
            style: TextStyle(
              fontSize: 16, 
              color: Colors.white70,
            ),
          ),
          const SizedBox(height: 30),
          ElevatedButton.icon(
            onPressed: onOpenEpubPressed,
            icon: const Icon(Icons.picture_as_pdf),
            label: const Text('Open Epub Viewer'),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color.fromARGB(255, 110, 154, 0),
              foregroundColor: Colors.white,
            ),
          ),
          const SizedBox(height: 12),
          ElevatedButton.icon(
            onPressed: onOpenChaptersPressed,
            icon: const Icon(Icons.menu_book),
            label: const Text('Open Webnovels & Media'),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color.fromARGB(255, 110, 154, 0),
              foregroundColor: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}