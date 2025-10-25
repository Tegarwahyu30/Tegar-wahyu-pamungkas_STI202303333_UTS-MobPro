import 'dart:io';
import 'package:flutter/material.dart';
import '../models/note.dart';

class GalleryPage extends StatelessWidget {
  final List<Note> notes;
  const GalleryPage({Key? key, required this.notes}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final images = notes.map((n) => n.imagePath).toList();
    return Scaffold(
      appBar: AppBar(
          title: const Text('Galeri', style: TextStyle(color: Colors.black87))),
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: GridView.count(
          crossAxisCount: 3,
          mainAxisSpacing: 8,
          crossAxisSpacing: 8,
          children: images.map((path) {
            return GestureDetector(
              onTap: () {
                showDialog(
                  context: context,
                  builder: (_) => Dialog(
                    insetPadding: const EdgeInsets.all(16),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: Image.file(File(path), fit: BoxFit.contain),
                    ),
                  ),
                );
              },
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.file(File(path), fit: BoxFit.cover),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }
}
