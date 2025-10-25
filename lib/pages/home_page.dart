import 'package:flutter/material.dart';
import '../models/note.dart';
import '../utils/storage_helper.dart';
import '../widgets/note_card.dart';
import 'add_page.dart';
import 'gallery_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({Key? key}) : super(key: key);

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage>
    with SingleTickerProviderStateMixin {
  List<Note> notes = [];
  late AnimationController _fabController;
  late Animation<double> _fabAnimation;

  @override
  void initState() {
    super.initState();
    _loadNotes();

    // 🔹 Animasi kecil saat tombol tambah ditekan
    _fabController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 150),
      lowerBound: 0.9,
      upperBound: 1.0,
    );
    _fabAnimation =
        CurvedAnimation(parent: _fabController, curve: Curves.easeInOut);
  }

  @override
  void dispose() {
    _fabController.dispose();
    super.dispose();
  }

  /// 🔹 Load semua catatan dari penyimpanan lokal
  Future<void> _loadNotes() async {
    final data = await StorageHelper.loadNotes();
    if (mounted) setState(() => notes = data);
  }

  /// 🔹 Hapus catatan
  Future<void> _deleteNote(String id) async {
    setState(() => notes.removeWhere((n) => n.id == id));
    await StorageHelper.saveNotes(notes);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Catatan berhasil dihapus"),
          duration: Duration(seconds: 2),
        ),
      );
    }
  }

  /// 🔹 Navigasi ke halaman tambah / edit
  void _navigateToAddPage({Note? noteToEdit}) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => AddPage(noteToEdit: noteToEdit)),
    );
    if (result == true) _loadNotes();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      extendBody: true, // ✅ UPDATE: memberi ruang ekstra di bawah FAB
      resizeToAvoidBottomInset:
          true, // ✅ UPDATE: biar konten menyesuaikan saat keyboard atau FAB muncul
      appBar: AppBar(
        title: const Text(
          'Personal Journal',
          style: TextStyle(
            color: Colors.black87,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: Colors.white,
        centerTitle: true,
        elevation: 1,
      ),

      /// 🔹 Body utama
      body: SafeArea(
        bottom: true, // ✅ UPDATE: jaga supaya tidak tertimpa bottom bar
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                  child: notes.isEmpty
                      ? const Center(
                          child: Padding(
                            padding: EdgeInsets.only(top: 200),
                            child: Text(
                              'Belum ada catatan.',
                              style: TextStyle(color: Colors.grey),
                            ),
                          ),
                        )
                      : Padding(
                          // ✅ UPDATE: tambahkan padding bawah ekstra agar tidak overflow
                          padding: const EdgeInsets.only(
                              bottom: kBottomNavigationBarHeight + 40),
                          child: GridView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            gridDelegate:
                                const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              mainAxisSpacing: 10,
                              crossAxisSpacing: 10,
                              childAspectRatio: 0.7,
                            ),
                            itemCount: notes.length,
                            itemBuilder: (context, index) {
                              final note = notes[index];
                              return Material(
                                color: Colors.transparent,
                                child: NoteCard(
                                  note: note,
                                  onDelete: () => _deleteNote(note.id),
                                  onEdit: () =>
                                      _navigateToAddPage(noteToEdit: note),
                                ),
                              );
                            },
                          ),
                        ),
                ),
              ),
            );
          },
        ),
      ),

      /// 🔹 Tombol tambah catatan (di tengah bawah)
      floatingActionButton: ScaleTransition(
        scale: _fabAnimation,
        child: FloatingActionButton(
          backgroundColor: Colors.blueAccent,
          onPressed: () async {
            await _fabController.reverse();
            await _fabController.forward();
            _navigateToAddPage();
          },
          child: const Icon(Icons.add, color: Colors.white),
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,

      /// 🔹 Navigasi bawah dengan lekukan untuk FAB
      bottomNavigationBar: BottomAppBar(
        shape: const CircularNotchedRectangle(),
        notchMargin: 8,
        color: Colors.white,
        elevation: 10,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                icon:
                    const Icon(Icons.home, color: Colors.blueAccent, size: 28),
                onPressed: () {},
              ),
              IconButton(
                icon: const Icon(Icons.photo_library,
                    color: Colors.blueAccent, size: 28),
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => GalleryPage(notes: notes)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
