import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/note_model.dart';

class NoteService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Klasördeki notları real-time getir
  Stream<List<NoteModel>> getNotes(String folderId) {
    return _firestore
        .collection('folders')
        .doc(folderId)
        .collection('notes')
        .orderBy('updatedAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => NoteModel.fromMap(doc.data(), doc.id))
            .toList());
  }

  // Not ekle
  Future<void> addNote({
    required String folderId,
    required String title,
    required String content,
  }) async {
    final user = _auth.currentUser!;
    final noteRef = _firestore
        .collection('folders')
        .doc(folderId)
        .collection('notes')
        .doc();

    final note = NoteModel(
      noteId: noteRef.id,
      title: title,
      content: content,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
      createdBy: user.uid,
      createdByEmail: user.email ?? '',
    );

    await noteRef.set(note.toMap());
  }

  // Not güncelle
  Future<void> updateNote({
    required String folderId,
    required String noteId,
    required String title,
    required String content,
  }) async {
    await _firestore
        .collection('folders')
        .doc(folderId)
        .collection('notes')
        .doc(noteId)
        .update({
      'title': title,
      'content': content,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  // Not sil
  Future<void> deleteNote({
    required String folderId,
    required String noteId,
  }) async {
    await _firestore
        .collection('folders')
        .doc(folderId)
        .collection('notes')
        .doc(noteId)
        .delete();
  }

  // Tek notu getir
  Future<NoteModel?> getNote(String folderId, String noteId) async {
    final doc = await _firestore
        .collection('folders')
        .doc(folderId)
        .collection('notes')
        .doc(noteId)
        .get();
    if (doc.exists) {
      return NoteModel.fromMap(doc.data()!, doc.id);
    }
    return null;
  }
}
