import 'dart:convert';

class Note {
  final String id;
  final String title;
  final String description;
  final String imagePath;
  final String date;

  const Note({
    required this.id,
    required this.title,
    required this.description,
    required this.imagePath,
    required this.date,
  });

  /// Konversi dari Note ke Map (untuk disimpan di Storage)
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'imagePath': imagePath,
      'date': date,
    };
  }

  /// Konversi dari Map ke Note (saat load data)
  factory Note.fromMap(Map<String, dynamic> map) {
    return Note(
      id: map['id'] ?? '',
      title: map['title'] ?? '',
      description: map['description'] ?? '',
      imagePath: map['imagePath'] ?? '',
      date: map['date'] ?? '',
    );
  }

  /// Konversi ke JSON String (kalau disimpan sebagai String di SharedPreferences)
  String toJson() => json.encode(toMap());

  /// Konversi dari JSON String ke Note
  factory Note.fromJson(String source) => Note.fromMap(json.decode(source));

  /// Copy Note (berguna untuk fitur Edit tanpa ubah data asli)
  Note copyWith({
    String? id,
    String? title,
    String? description,
    String? imagePath,
    String? date,
  }) {
    return Note(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      imagePath: imagePath ?? this.imagePath,
      date: date ?? this.date,
    );
  }
}
