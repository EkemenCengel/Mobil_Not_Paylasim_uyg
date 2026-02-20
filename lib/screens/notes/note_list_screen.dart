import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../models/folder_model.dart';
import '../../models/note_model.dart';
import '../../services/note_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/note_card.dart';
import '../../widgets/empty_state.dart';
import 'note_detail_screen.dart';
import '../sharing/sharing_screen.dart';

class NoteListScreen extends StatefulWidget {
  final FolderModel folder;

  const NoteListScreen({super.key, required this.folder});

  @override
  State<NoteListScreen> createState() => _NoteListScreenState();
}

class _NoteListScreenState extends State<NoteListScreen> {
  final _noteService = NoteService();
  final _currentUid = FirebaseAuth.instance.currentUser!.uid;

  bool get _isOwner => widget.folder.isOwner(_currentUid);
  bool get _canEdit =>
      _isOwner || widget.folder.isEditor(_currentUid);

  void _openNoteDetail({NoteModel? note}) {
    if (!_canEdit && note == null) return; // Editör olmayan not oluşturamaz

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => NoteDetailScreen(
          folderId: widget.folder.folderId,
          note: note,
          canEdit: _canEdit,
          isOwner: _isOwner,
        ),
      ),
    );
  }

  void _showDeleteNoteDialog(NoteModel note) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Notu Sil'),
        content: Text(
          '${note.title} notu silinecek. Bu işlem geri alınamaz.',
          style: TextStyle(color: AppTheme.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('İptal',
                style: TextStyle(color: AppTheme.textSecondary)),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              try {
                await _noteService.deleteNote(
                  folderId: widget.folder.folderId,
                  noteId: note.noteId,
                );
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Row(
                        children: [
                          Icon(Icons.delete_outline,
                              color: AppTheme.errorColor, size: 20),
                          SizedBox(width: 12),
                          Text('Not silindi'),
                        ],
                      ),
                    ),
                  );
                }
              } catch (e) {
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Hata: $e')),
                  );
                }
              }
            },
            style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.errorColor),
            child: const Text('Sil'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.folder_rounded,
                size: 22,
                color: _isOwner
                    ? AppTheme.primaryColor
                    : AppTheme.accentColor),
            const SizedBox(width: 10),
            Flexible(
              child: Text(
                widget.folder.folderName,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        actions: [
          if (_isOwner)
            IconButton(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => SharingScreen(folder: widget.folder),
                ),
              ),
              icon: const Icon(Icons.people_outline),
              tooltip: 'Paylaşım Yönetimi',
            ),
        ],
      ),
      body: StreamBuilder<List<NoteModel>>(
        stream: _noteService.getNotes(widget.folder.folderId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: AppTheme.primaryColor),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline,
                      size: 48, color: AppTheme.errorColor),
                  const SizedBox(height: 16),
                  Text('Bir hata oluştu',
                      style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 8),
                  Text(snapshot.error.toString(),
                      style: TextStyle(color: AppTheme.textSecondary)),
                ],
              ),
            );
          }

          final notes = snapshot.data ?? [];

          if (notes.isEmpty) {
            return EmptyStateWidget(
              icon: Icons.note_add_outlined,
              title: 'Henüz not yok',
              subtitle: _canEdit
                  ? 'Bu klasöre ilk notu ekleyerek başlayın!'
                  : 'Bu klasörde henüz not bulunmuyor.',
              buttonText: _canEdit ? 'Not Ekle' : null,
              onButtonPressed: _canEdit ? () => _openNoteDetail() : null,
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.only(top: 12, bottom: 100),
            itemCount: notes.length,
            itemBuilder: (context, index) {
              final note = notes[index];
              // Sahibi veya klasör sahibi silebilir
              final canDelete =
                  _isOwner || note.createdBy == _currentUid;

              return NoteCard(
                note: note,
                onTap: () => _openNoteDetail(note: note),
                canDelete: canDelete,
                onDelete: canDelete
                    ? () => _showDeleteNoteDialog(note)
                    : null,
              );
            },
          );
        },
      ),
      floatingActionButton: _canEdit
          ? FloatingActionButton.extended(
              onPressed: () => _openNoteDetail(),
              icon: const Icon(Icons.add_rounded),
              label: const Text('Not Ekle'),
            )
          : null,
    );
  }
}
