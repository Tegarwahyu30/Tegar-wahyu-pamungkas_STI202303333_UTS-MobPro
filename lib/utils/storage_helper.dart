import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';
import '../models/note.dart';

class StorageHelper {
  static const _key = 'notes_list';
  static final _uuid = Uuid();

  /// Simpan semua catatan ke SharedPreferences
  static Future<void> saveNotes(List<Note> notes) async {
    final prefs = await SharedPreferences.getInstance();

    // Simpan dalam format satu JSON string
    final jsonString = jsonEncode(notes.map((n) => n.toMap()).toList());

    await prefs.setString(_key, jsonString);
  }

  /// Muat semua catatan dari SharedPreferences
  static Future<List<Note>> loadNotes() async {
    final prefs = await SharedPreferences.getInstance();

    // Coba baca format baru (string JSON tunggal)
    final jsonString = prefs.getString(_key);
    if (jsonString != null && jsonString.isNotEmpty) {
      try {
        final List<dynamic> data = jsonDecode(jsonString);
        return data.map((e) {
          final note = Note.fromMap(Map<String, dynamic>.from(e));
          if (note.id.isEmpty) {
            return note.copyWith(id: _uuid.v4());
          }
          return note;
        }).toList();
      } catch (e) {
        print('⚠️ Error decoding JSON string: $e');
      }
    }

    // Coba baca format lama (list of string)
    final oldData = prefs.getStringList(_key);
    if (oldData != null) {
      try {
        final notes = oldData.map((e) {
          final map = jsonDecode(e);
          map['id'] ??= _uuid.v4();
          return Note.fromMap(Map<String, dynamic>.from(map));
        }).toList();

        // Konversi langsung ke format baru agar next run stabil
        await saveNotes(notes);
        return notes;
      } catch (e) {
        print('⚠️ Error reading legacy data: $e');
      }
    }

    // Jika tidak ada data
    return [];
  }

  /// Tambah catatan baru
  static Future<void> addNote(Note note) async {
    final notes = await loadNotes();
    final newNote = note.id.isEmpty ? note.copyWith(id: _uuid.v4()) : note;
    notes.add(newNote);
    await saveNotes(notes);
  }

  /// Hapus catatan berdasarkan ID
  static Future<void> deleteNote(Note note) async {
    final notes = await loadNotes();
    notes.removeWhere((n) => n.id == note.id);
    await saveNotes(notes);
  }

  /// Update catatan lama dengan data baru
  static Future<void> updateNote(
      Note oldNote, String newTitle, String newDesc) async {
    final notes = await loadNotes();
    final index = notes.indexWhere((n) => n.id == oldNote.id);

    if (index != -1) {
      notes[index] = oldNote.copyWith(
        title: newTitle,
        description: newDesc,
      );
      await saveNotes(notes);
    }
  }

  /// Ambil semua catatan
  static Future<List<Note>> getNotes() async {
    return await loadNotes();
  }
}
