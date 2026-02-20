import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/folder_model.dart';

class FolderService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Kullanıcının erişebildiği klasörler (real-time)
  Stream<List<FolderModel>> getUserFolders() {
    final uid = _auth.currentUser!.uid;
    return _firestore
        .collection('folders')
        .where('memberUids', arrayContains: uid)
        .snapshots()
        .map((snapshot) {
      final folders = snapshot.docs
          .map((doc) => FolderModel.fromMap(doc.data(), doc.id))
          .toList();
      folders.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return folders;
    });
  }

  // Yeni klasör oluştur
  Future<void> createFolder(String name) async {
    final user = _auth.currentUser!;
    final folderRef = _firestore.collection('folders').doc();

    final ownerMember = FolderMember(
      uid: user.uid,
      email: user.email ?? '',
      role: 'owner',
    );

    final folder = FolderModel(
      folderId: folderRef.id,
      ownerId: user.uid,
      folderName: name,
      createdAt: DateTime.now(),
      members: [ownerMember],
    );

    await folderRef.set(folder.toMap());
  }

  // Klasör adını güncelle
  Future<void> updateFolder(String folderId, String newName) async {
    await _firestore.collection('folders').doc(folderId).update({
      'folderName': newName,
    });
  }

  // Klasörü sil (sadece sahip)
  Future<void> deleteFolder(String folderId) async {
    // Önce alt notları sil
    final notesSnapshot = await _firestore
        .collection('folders')
        .doc(folderId)
        .collection('notes')
        .get();

    final batch = _firestore.batch();
    for (var doc in notesSnapshot.docs) {
      batch.delete(doc.reference);
    }
    batch.delete(_firestore.collection('folders').doc(folderId));
    await batch.commit();
  }

  // Klasör bilgisini getir
  Future<FolderModel?> getFolder(String folderId) async {
    final doc = await _firestore.collection('folders').doc(folderId).get();
    if (doc.exists) {
      return FolderModel.fromMap(doc.data()!, doc.id);
    }
    return null;
  }

  // Klasörü real-time dinle
  Stream<FolderModel?> getFolderStream(String folderId) {
    return _firestore
        .collection('folders')
        .doc(folderId)
        .snapshots()
        .map((doc) {
      if (doc.exists) {
        return FolderModel.fromMap(doc.data()!, doc.id);
      }
      return null;
    });
  }
}
