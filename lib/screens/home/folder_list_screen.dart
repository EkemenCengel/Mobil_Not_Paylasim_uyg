import 'package:flutter/material.dart';

import '../../models/folder_model.dart';
import '../../services/auth_service.dart';
import '../../services/folder_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/folder_card.dart';
import '../../widgets/empty_state.dart';
import '../notes/note_list_screen.dart';
import '../sharing/sharing_screen.dart';

class FolderListScreen extends StatefulWidget {
  const FolderListScreen({super.key});

  @override
  State<FolderListScreen> createState() => _FolderListScreenState();
}

class _FolderListScreenState extends State<FolderListScreen> {
  final _folderService = FolderService();
  final _authService = AuthService();

  void _showCreateFolderDialog() {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Yeni Klasör'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(
            hintText: 'Klasör adı',
            prefixIcon:
                Icon(Icons.folder_outlined, color: AppTheme.primaryColor),
          ),
          textCapitalization: TextCapitalization.sentences,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('İptal',
                style: TextStyle(color: AppTheme.textSecondary)),
          ),
          ElevatedButton(
            onPressed: () async {
              final name = controller.text.trim();
              if (name.isNotEmpty) {
                Navigator.pop(context);
                try {
                  await _folderService.createFolder(name);
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Row(
                          children: [
                            const Icon(Icons.check_circle,
                                color: AppTheme.successColor, size: 20),
                            const SizedBox(width: 12),
                            Text('$name klasörü oluşturuldu'),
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
              }
            },
            child: const Text('Oluştur'),
          ),
        ],
      ),
    );
  }

  void _showEditFolderDialog(FolderModel folder) {
    final controller = TextEditingController(text: folder.folderName);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Klasörü Düzenle'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(
            hintText: 'Yeni klasör adı',
            prefixIcon:
                Icon(Icons.edit_outlined, color: AppTheme.primaryColor),
          ),
          textCapitalization: TextCapitalization.sentences,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('İptal',
                style: TextStyle(color: AppTheme.textSecondary)),
          ),
          ElevatedButton(
            onPressed: () async {
              final name = controller.text.trim();
              if (name.isNotEmpty) {
                Navigator.pop(context);
                try {
                  await _folderService.updateFolder(folder.folderId, name);
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Row(
                          children: [
                            const Icon(Icons.check_circle,
                                color: AppTheme.successColor, size: 20),
                            const SizedBox(width: 12),
                            const Text('Klasör güncellendi'),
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
              }
            },
            child: const Text('Kaydet'),
          ),
        ],
      ),
    );
  }

  void _showDeleteFolderDialog(FolderModel folder) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Klasörü Sil'),
        content: Text(
          '${folder.folderName} klasörü ve içindeki tüm notlar silinecek. Bu işlem geri alınamaz.',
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
                await _folderService.deleteFolder(folder.folderId);
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Row(
                        children: [
                          const Icon(Icons.delete_outline,
                              color: AppTheme.errorColor, size: 20),
                          const SizedBox(width: 12),
                          const Text('Klasör silindi'),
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
    final currentUser = _authService.currentUser;

    return Scaffold(
      appBar: AppBar(
        title: const Text('📁 Klasörlerim'),
        actions: [
          // Kullanıcı bilgisi
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: PopupMenuButton<String>(
              icon: Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [AppTheme.primaryColor, AppTheme.accentColor],
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Center(
                  child: Text(
                    (currentUser?.displayName?.isNotEmpty == true
                            ? currentUser!.displayName![0]
                            : currentUser?.email?[0] ?? '?')
                        .toUpperCase(),
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ),
              ),
              color: AppTheme.surfaceColor,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
              onSelected: (value) async {
                if (value == 'logout') {
                  await _authService.signOut();
                }
              },
              itemBuilder: (context) => [
                PopupMenuItem(
                  enabled: false,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        currentUser?.displayName ?? 'Kullanıcı',
                        style: const TextStyle(
                          color: AppTheme.textPrimary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        currentUser?.email ?? '',
                        style: const TextStyle(
                          color: AppTheme.textSecondary,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                const PopupMenuDivider(),
                const PopupMenuItem(
                  value: 'logout',
                  child: Row(
                    children: [
                      Icon(Icons.logout_rounded,
                          color: AppTheme.errorColor, size: 20),
                      SizedBox(width: 12),
                      Text('Çıkış Yap',
                          style: TextStyle(color: AppTheme.errorColor)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      body: StreamBuilder<List<FolderModel>>(
        stream: _folderService.getUserFolders(),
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
                  Text(
                    'Bir hata oluştu',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    snapshot.error.toString(),
                    style: TextStyle(color: AppTheme.textSecondary),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            );
          }

          final folders = snapshot.data ?? [];

          if (folders.isEmpty) {
            return EmptyStateWidget(
              icon: Icons.folder_off_rounded,
              title: 'Henüz klasör yok',
              subtitle:
                  'İlk klasörünüzü oluşturarak notlarınızı\ndüzenlemeye başlayın!',
              buttonText: 'Klasör Oluştur',
              onButtonPressed: _showCreateFolderDialog,
            );
          }

          // Sahip olunan ve paylaşılan klasörleri ayır
          final ownedFolders = folders
              .where((f) => f.isOwner(currentUser!.uid))
              .toList();
          final sharedFolders = folders
              .where((f) => !f.isOwner(currentUser!.uid))
              .toList();

          return ListView(
            padding: const EdgeInsets.only(top: 12, bottom: 100),
            children: [
              if (ownedFolders.isNotEmpty) ...[
                Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                  child: Text(
                    'Klasörlerim',
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          color: AppTheme.textSecondary,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.5,
                        ),
                  ),
                ),
                ...ownedFolders.map((folder) => FolderCard(
                      folder: folder,
                      currentUid: currentUser!.uid,
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => NoteListScreen(folder: folder),
                        ),
                      ),
                      onEdit: () => _showEditFolderDialog(folder),
                      onDelete: () => _showDeleteFolderDialog(folder),
                      onShare: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => SharingScreen(folder: folder),
                        ),
                      ),
                    )),
              ],
              if (sharedFolders.isNotEmpty) ...[
                Padding(
                  padding: const EdgeInsets.only(
                      left: 20, right: 20, top: 24, bottom: 8),
                  child: Text(
                    'Benimle Paylaşılan',
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          color: AppTheme.textSecondary,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.5,
                        ),
                  ),
                ),
                ...sharedFolders.map((folder) => FolderCard(
                      folder: folder,
                      currentUid: currentUser!.uid,
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => NoteListScreen(folder: folder),
                        ),
                      ),
                    )),
              ],
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showCreateFolderDialog,
        icon: const Icon(Icons.create_new_folder_rounded),
        label: const Text('Yeni Klasör'),
      ),
    );
  }
}
