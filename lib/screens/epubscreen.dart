import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:epub_view/epub_view.dart';

class EpubScreen extends StatefulWidget {
  const EpubScreen({super.key});

  @override
  State<EpubScreen> createState() => _EpubScreenState();
}

class _EpubScreenState extends State<EpubScreen> {
  List<FileSystemEntity> _epubFiles = [];
  bool _isScanning = false;
  File? _selectedFile;
  EpubController? _epubController;
  double _scrollPercentage = 0.0;

  @override
  void initState() {
    super.initState();
    _scanForEpubs();
  }

  File _getBookmarkFile() {
    return File('/storage/emulated/0/Download/epub_bookmarks.json');
  }

  Future<Map<String, dynamic>> _readPositions() async {
    try {
      final file = _getBookmarkFile();
      if (await file.exists()) {
        final content = await file.readAsString();
        return jsonDecode(content) as Map<String, dynamic>;
      }
    } catch (_) {}
    return {};
  }

  Future<void> _saveCurrentPosition({int? chapterIndex, double? customProgress}) async {
    if (_selectedFile == null || _epubController == null) return;
    try {
      String? cfi = _epubController!.generateEpubCfi();

      final positions = await _readPositions();
      final fileData = positions[_selectedFile!.path] is Map
          ? Map<String, dynamic>.from(positions[_selectedFile!.path])
          : <String, dynamic>{};

      if (cfi != null && cfi.isNotEmpty) {
        cfi = cfi.replaceAll('/0[null]', '');
        fileData['cfi'] = cfi;
      }

      if (chapterIndex != null) {
        fileData['chapter'] = chapterIndex > 0 ? chapterIndex - 1 : 0;
      }
      
      final double progressToSave = customProgress ?? _scrollPercentage;
      if (progressToSave > 0.0 || fileData['progress'] == null) {
        fileData['progress'] = progressToSave;
      }

      positions[_selectedFile!.path] = fileData;
      final file = _getBookmarkFile();
      await file.writeAsString(jsonEncode(positions));
    } catch (_) {}
  }

  Future<void> _scanForEpubs() async {
    setState(() => _isScanning = true);

    if (Platform.isAndroid) {
      if (await Permission.manageExternalStorage.isDenied) {
        await Permission.manageExternalStorage.request();
      }
      await Permission.storage.request();
    }

    List<FileSystemEntity> foundFiles = [];

    List<Directory> dirsToScan = [
      Directory('/storage/emulated/0/Download'),
      Directory('/storage/emulated/0/Documents'),
      Directory('/storage/emulated/0/Books'),
    ];

    for (var dir in dirsToScan) {
      if (await dir.exists()) {
        try {
          await for (var entity in dir.list(recursive: true, followLinks: false)) {
            if (entity is File && entity.path.toLowerCase().endsWith('.epub')) {
              foundFiles.add(entity);
            }
          }
        } catch (_) {}
      }
    }

    setState(() {
      _epubFiles = foundFiles;
      _isScanning = false;
    });
  }

  Future<void> _openBook(File file) async {
    _epubController?.dispose();

    final positions = await _readPositions();
    final rawData = positions[file.path];

    String? savedCfi;
    int? savedChapter;
    double savedProgress = 0.0;

    if (rawData is String) {
      savedCfi = rawData.replaceAll('/0[null]', '');
    } else if (rawData is Map) {
      savedCfi = rawData['cfi']?.toString().replaceAll('/0[null]', '');
      savedChapter = rawData['chapter'] as int?;
      savedProgress = (rawData['progress'] as num?)?.toDouble() ?? 0.0;
    }

    final controller = EpubController(
      document: EpubDocument.openFile(file),
      epubCfi: savedCfi,
    );

    setState(() {
      _selectedFile = file;
      _epubController = controller;
      _scrollPercentage = savedProgress;
    });

    if (savedChapter != null && savedChapter >= 0) {
      Future.delayed(const Duration(milliseconds: 300), () {
        controller.scrollTo(index: savedChapter!);
      });
    }
  }

  void _closeBook() {
    _saveCurrentPosition();
    _epubController?.dispose();
    setState(() {
      _selectedFile = null;
      _epubController = null;
      _scrollPercentage = 0.0;
    });
  }

  @override
  void dispose() {
    _epubController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_epubController != null && _selectedFile != null) {
      return Column(
        children: [
          Container(
            color: const Color.fromARGB(255, 18, 18, 18),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            child: Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.arrow_back, color: Colors.white),
                  onPressed: _closeBook,
                  tooltip: 'Back to Library',
                ),
                Expanded(
                  child: Text(
                    _selectedFile!.path.split('/').last,
                    style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Builder(
                  builder: (context) => IconButton(
                    icon: const Icon(Icons.list, color: Colors.white),
                    tooltip: 'Table of Contents',
                    onPressed: () => Scaffold.of(context).openEndDrawer(),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: NotificationListener<ScrollNotification>(
              onNotification: (scrollNotification) {
                if (scrollNotification.metrics.maxScrollExtent > 0) {
                  final progress = (scrollNotification.metrics.pixels /
                          scrollNotification.metrics.maxScrollExtent)
                      .clamp(0.0, 1.0);
                  if ((progress - _scrollPercentage).abs() > 0.01) {
                    setState(() {
                      _scrollPercentage = progress;
                    });
                    _saveCurrentPosition(customProgress: progress);
                  }
                }
                return false;
              },
              child: EpubView(
                controller: _epubController!,
                onDocumentLoaded: (_) {
                  if (_scrollPercentage > 0.0) {
                    _saveCurrentPosition();
                  }
                },
                onChapterChanged: (chapter) {
                  if (chapter != null) {
                    _saveCurrentPosition(chapterIndex: chapter.chapterNumber);
                  } else {
                    _saveCurrentPosition();
                  }
                },
              ),
            ),
          ),
          Container(
            color: const Color.fromARGB(255, 24, 24, 24),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                Expanded(
                  child: LinearProgressIndicator(
                    value: _scrollPercentage,
                    backgroundColor: Colors.grey[800],
                    color: const Color.fromARGB(255, 97, 135, 3),
                    minHeight: 6,
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  '${(_scrollPercentage * 100).toInt()}% read',
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      );
    }

    return Scaffold(
      floatingActionButton: FloatingActionButton(
        onPressed: _scanForEpubs,
        backgroundColor: const Color.fromARGB(255, 97, 135, 3),
        tooltip: 'Rescan Storage',
        child: const Icon(Icons.refresh, color: Colors.white),
      ),
      body: _isScanning
          ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(color: Color.fromARGB(255, 97, 135, 3)),
                  SizedBox(height: 16),
                  Text('Scanning phone storage for EPUBs...'),
                ],
              ),
            )
          : _epubFiles.isEmpty
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24.0),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.library_books, size: 70, color: Colors.grey),
                        const SizedBox(height: 16),
                        const Text(
                          'No EPUB files found',
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Place your .epub books in your Download or Documents folder, then hit refresh.',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Colors.grey),
                        ),
                        const SizedBox(height: 20),
                        ElevatedButton.icon(
                          onPressed: _scanForEpubs,
                          icon: const Icon(Icons.refresh),
                          label: const Text('Scan Again'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color.fromARGB(255, 97, 135, 3),
                            foregroundColor: Colors.white,
                          ),
                        )
                      ],
                    ),
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: _epubFiles.length,
                  itemBuilder: (context, index) {
                    final file = _epubFiles[index];
                    final fileName = file.path.split('/').last;

                    return Card(
                      color: const Color.fromARGB(255, 20, 20, 20),
                      margin: const EdgeInsets.symmetric(vertical: 6),
                      child: ListTile(
                        leading: const Icon(
                          Icons.book,
                          color: Color.fromARGB(255, 97, 135, 3),
                          size: 32,
                        ),
                        title: Text(
                          fileName,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text(
                          file.path,
                          style: const TextStyle(fontSize: 11, color: Colors.grey),
                          overflow: TextOverflow.ellipsis,
                        ),
                        trailing: const Icon(Icons.chevron_right, color: Colors.white54),
                        onTap: () => _openBook(File(file.path)),
                      ),
                    );
                  },
                ),
    );
  }
}