import 'package:flutter/material.dart';
import '../db/database_helper.dart';
import '../models/note.dart';

class AddNoteScreen extends StatefulWidget {
  final Note? note;
  const AddNoteScreen({super.key, this.note});

  @override
  State<AddNoteScreen> createState() => _AddNoteScreenState();
}

class _AddNoteScreenState extends State<AddNoteScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _contentController = TextEditingController();
  final dbHelper = DatabaseHelper();

  @override
  void initState() {
    super.initState();
    if (widget.note != null) {
      _titleController.text = widget.note!.title;
      _contentController.text = widget.note!.content;
    }
  }

  Future<void> _saveNote() async {
    debugPrint("==> Tombol Simpan ditekan");
    if (!_formKey.currentState!.validate()) return;

    final title = _titleController.text.trim();
    final content = _contentController.text.trim();

    try {
      if (widget.note == null) {
        debugPrint("==> Mode tambah");
        final id = await dbHelper.insertNote(Note(title: title, content: content));
        debugPrint("inserted id: $id");
        if (id != 0 && id != -1) {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Catatan ditambahkan")));
          Navigator.pop(context, true);
        } else {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Gagal menyimpan catatan")));
        }
      } else {
        debugPrint("==> Mode edit");
        final updated = await dbHelper.updateNote(
          Note(id: widget.note!.id, title: title, content: content),
        );
        debugPrint("updated rows: $updated");
        if (updated > 0) {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Catatan diperbarui")));
          Navigator.pop(context, true);
        } else {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Gagal memperbarui catatan")));
        }
      }
    } catch (e, st) {
      debugPrint("Error _saveNote: $e\n$st");
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Error: $e")));
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.note == null ? "Tambah Catatan" : "Edit Catatan"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(labelText: "Judul"),
                validator: (value) =>
                    value!.isEmpty ? "Judul tidak boleh kosong" : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _contentController,
                decoration: const InputDecoration(labelText: "Isi Catatan"),
                maxLines: 5,
                validator: (value) =>
                    value!.isEmpty ? "Isi catatan tidak boleh kosong" : null,
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: _saveNote,
                child: Text(widget.note == null ? "Simpan" : "Perbarui"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
