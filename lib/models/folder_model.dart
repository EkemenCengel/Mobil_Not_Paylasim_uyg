import 'package:cloud_firestore/cloud_firestore.dart';

class FolderMember {
  final String uid;
  final String email;
  final String role; // "owner" or "editor"

  FolderMember({
    required this.uid,
    required this.email,
    required this.role,
  });

  factory FolderMember.fromMap(Map<String, dynamic> map) {
    return FolderMember(
      uid: map['uid'] ?? '',
      email: map['email'] ?? '',
      role: map['role'] ?? 'editor',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'email': email,
      'role': role,
    };
  }
}

class FolderModel {
  final String folderId;
  final String ownerId;
  final String folderName;
  final DateTime createdAt;
  final List<FolderMember> members;

  FolderModel({
    required this.folderId,
    required this.ownerId,
    required this.folderName,
    required this.createdAt,
    required this.members,
  });

  factory FolderModel.fromMap(Map<String, dynamic> map, String id) {
    final membersList = (map['members'] as List<dynamic>?)
            ?.map((m) => FolderMember.fromMap(m as Map<String, dynamic>))
            .toList() ??
        [];
    return FolderModel(
      folderId: id,
      ownerId: map['ownerId'] ?? '',
      folderName: map['folderName'] ?? '',
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      members: membersList,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'ownerId': ownerId,
      'folderName': folderName,
      'createdAt': FieldValue.serverTimestamp(),
      'members': members.map((m) => m.toMap()).toList(),
      'memberUids': members.map((m) => m.uid).toList(),
    };
  }

  bool isOwner(String uid) => ownerId == uid;

  bool isEditor(String uid) {
    return members.any((m) => m.uid == uid && m.role == 'editor');
  }

  bool isMember(String uid) {
    return members.any((m) => m.uid == uid);
  }

  String getUserRole(String uid) {
    final member = members.where((m) => m.uid == uid).firstOrNull;
    return member?.role ?? 'none';
  }
}
