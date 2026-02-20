import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/folder_model.dart';

class SharingService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Email ile kullanıcı bul ve klasöre editor olarak ekle
  Future<void> shareFolder({
    required String folderId,
    required String email,
  }) async {
    // Mevcut kullanıcının kendi emailini kontrol et
    if (_auth.currentUser?.email == email) {
      throw 'Kendi kendinizle paylaşamazsınız.';
    }

    // Email ile kullanıcıyı bul
    final userQuery = await _firestore
        .collection('users')
        .where('email', isEqualTo: email)
        .limit(1)
        .get();

    if (userQuery.docs.isEmpty) {
      throw 'Bu email adresiyle kayıtlı kullanıcı bulunamadı.';
    }

    final targetUser = userQuery.docs.first;
    final targetUid = targetUser.id;

    // Klasörü kontrol et
    final folderDoc =
        await _firestore.collection('folders').doc(folderId).get();
    if (!folderDoc.exists) {
      throw 'Klasör bulunamadı.';
    }

    final folder = FolderModel.fromMap(folderDoc.data()!, folderDoc.id);

    // Zaten üye mi kontrol et
    if (folder.isMember(targetUid)) {
      throw 'Bu kullanıcı zaten klasörde.';
    }

    // Kullanıcıyı editor olarak ekle
    final newMember = FolderMember(
      uid: targetUid,
      email: email,
      role: 'editor',
    );

    await _firestore.collection('folders').doc(folderId).update({
      'members': FieldValue.arrayUnion([newMember.toMap()]),
      'memberUids': FieldValue.arrayUnion([targetUid]),
    });
  }

  // Üyeyi klasörden kaldır
  Future<void> removeMember({
    required String folderId,
    required String targetUid,
    required String targetEmail,
    required String targetRole,
  }) async {
    await _firestore.collection('folders').doc(folderId).update({
      'members': FieldValue.arrayRemove([
        {
          'uid': targetUid,
          'email': targetEmail,
          'role': targetRole,
        }
      ]),
      'memberUids': FieldValue.arrayRemove([targetUid]),
    });
  }

  // Klasör üyelerini getir
  Stream<List<FolderMember>> getMembers(String folderId) {
    return _firestore
        .collection('folders')
        .doc(folderId)
        .snapshots()
        .map((doc) {
      if (!doc.exists) return [];
      final folder = FolderModel.fromMap(doc.data()!, doc.id);
      return folder.members;
    });
  }
}
