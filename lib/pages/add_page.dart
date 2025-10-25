import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';
import '../models/note.dart';
import '../utils/storage_helper.dart';

class AddPage extends StatefulWidget {
  final Note? noteToEdit; // 👈 Tambahan parameter untuk edit mode
  const AddPage({Key? key, this.noteToEdit}) : super(key: key);

  @override
  State<AddPage> createState() => _AddPageState();
}

class _AddPageState extends State<AddPage> {
  final titleController = TextEditingController();
  final descController = TextEditingController();
  File? _image;
  bool get isEditMode => widget.noteToEdit != null;

  @override
  void initState() {
    super.initState();
    if (isEditMode) {
      // 👇 Jika sedang edit, isi form dengan data lama
      titleController.text = widget.noteToEdit!.title;
      descController.text = widget.noteToEdit!.description;
      _image = File(widget.noteToEdit!.imagePath);
    }
  }

  Future<void> _pickImage() async {
    final picked = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (picked != null) {
      final dir = await getApplicationDocumentsDirectory();
      final newPath =
          '${dir.path}/${DateTime.now().millisecondsSinceEpoch}.png';
      final newImage = await File(picked.path).copy(newPath);
      setState(() => _image = newImage);
    }
  }

  Future<void> _saveNote() async {
    if (titleController.text.isEmpty || _image == null) return;

    final notes = await StorageHelper.loadNotes();

    if (isEditMode) {
      // 👇 Mode edit: update catatan lama
      final index = notes.indexWhere((n) => n.id == widget.noteToEdit!.id);
      if (index != -1) {
        notes[index] = Note(
          id: widget.noteToEdit!.id,
          title: titleController.text,
          description: descController.text,
          imagePath: _image!.path,
          date: DateTime.now().toString().split(' ')[0],
        );
      }
    } else {
      // 👇 Mode tambah baru
      final note = Note(
        id: const Uuid().v4(),
        title: titleController.text,
        description: descController.text,
        imagePath: _image!.path,
        date: DateTime.now().toString().split(' ')[0],
      );
      notes.add(note);
    }

    await StorageHelper.saveNotes(notes);
    if (mounted) Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          isEditMode ? 'Edit Catatan' : 'Tambah Catatan',
          style: const TextStyle(color: Colors.black87),
        ),
        backgroundColor: Colors.white,
        centerTitle: true,
        elevation: 1,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: titleController,
              decoration: InputDecoration(
                labelText: 'Judul',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: descController,
              maxLines: 4,
              decoration: InputDecoration(
                labelText: 'Deskripsi',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
            ),
            const SizedBox(height: 12),
            GestureDetector(
              onTap: _pickImage,
              child: Container(
                height: 180,
                width: double.infinity,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: const Color(0xFFCCE4FF),
                    width: 2,
                  ),
                ),
                child: _image == null
                    ? const Center(
                        child: Icon(
                          Icons.camera_alt,
                          size: 40,
                          color: Colors.blueAccent,
                        ),
                      )
                    : ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: Image.file(
                          _image!,
                          fit: BoxFit.cover,
                          width: double.infinity,
                        ),
                      ),
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF7FB3FF),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(30),
                ),
                padding:
                    const EdgeInsets.symmetric(horizontal: 50, vertical: 14),
              ),
              onPressed: _saveNote,
              child: Text(
                isEditMode ? 'Perbarui Catatan' : 'Simpan Catatan',
                style: const TextStyle(color: Colors.white, fontSize: 16),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
