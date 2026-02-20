import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../models/folder_model.dart';
import '../../services/sharing_service.dart';
import '../../theme/app_theme.dart';

class SharingScreen extends StatefulWidget {
  final FolderModel folder;

  const SharingScreen({super.key, required this.folder});

  @override
  State<SharingScreen> createState() => _SharingScreenState();
}

class _SharingScreenState extends State<SharingScreen> {
  final _sharingService = SharingService();
  final _emailController = TextEditingController();
  final _currentUid = FirebaseAuth.instance.currentUser!.uid;
  bool _isSharing = false;

  bool get _isOwner => widget.folder.isOwner(_currentUid);

  Future<void> _shareFolder() async {
    final email = _emailController.text.trim();
    if (email.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Row(
            children: [
              Icon(Icons.warning_amber_rounded,
                  color: AppTheme.warningColor, size: 20),
              SizedBox(width: 12),
              Text('Email adresi girin'),
            ],
          ),
        ),
      );
      return;
    }

    setState(() => _isSharing = true);
    try {
      await _sharingService.shareFolder(
        folderId: widget.folder.folderId,
        email: email,
      );
      _emailController.clear();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.check_circle,
                    color: AppTheme.successColor, size: 20),
                const SizedBox(width: 12),
                Expanded(
                    child: Text('$email davet edildi')),
              ],
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.error_outline,
                    color: AppTheme.errorColor, size: 20),
                const SizedBox(width: 12),
                Expanded(child: Text(e.toString())),
              ],
            ),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isSharing = false);
    }
  }

  void _showRemoveMemberDialog(FolderMember member) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Üyeyi Kaldır'),
        content: Text(
          '${member.email} bu klasörden kaldırılacak.',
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
                await _sharingService.removeMember(
                  folderId: widget.folder.folderId,
                  targetUid: member.uid,
                  targetEmail: member.email,
                  targetRole: member.role,
                );
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Row(
                        children: [
                          const Icon(Icons.person_remove,
                              color: AppTheme.warningColor, size: 20),
                          const SizedBox(width: 12),
                          Text('${member.email} kaldırıldı'),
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
            child: const Text('Kaldır'),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Paylaşım Yönetimi'),
      ),
      body: Column(
        children: [
          // Klasör bilgisi
          Container(
            width: double.infinity,
            margin: const EdgeInsets.all(16),
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppTheme.primaryColor.withAlpha(30),
                  AppTheme.accentColor.withAlpha(15),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                  color: AppTheme.primaryColor.withAlpha(40)),
            ),
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: AppTheme.primaryColor.withAlpha(40),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Icon(Icons.folder_shared_rounded,
                      color: AppTheme.primaryColor),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.folder.folderName,
                        style: Theme.of(context)
                            .textTheme
                            .titleMedium
                            ?.copyWith(fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${widget.folder.members.length} üye',
                        style: TextStyle(
                          color: AppTheme.textSecondary,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Davet formu (sadece sahip)
          if (_isOwner)
            Padding(
              padding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      decoration: const InputDecoration(
                        hintText: 'Email adresi ile davet et',
                        prefixIcon: Icon(Icons.person_add_outlined,
                            color: AppTheme.primaryColor),
                        contentPadding: EdgeInsets.symmetric(
                            horizontal: 16, vertical: 14),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  SizedBox(
                    height: 52,
                    child: ElevatedButton(
                      onPressed: _isSharing ? null : _shareFolder,
                      child: _isSharing
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2,
                              ),
                            )
                          : const Icon(Icons.send_rounded),
                    ),
                  ),
                ],
              ),
            ),

          const SizedBox(height: 8),

          // Üye listesi başlığı
          Padding(
            padding:
                const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Üyeler',
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      color: AppTheme.textSecondary,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.5,
                    ),
              ),
            ),
          ),

          // Üye listesi
          Expanded(
            child: StreamBuilder<List<FolderMember>>(
              stream:
                  _sharingService.getMembers(widget.folder.folderId),
              builder: (context, snapshot) {
                if (snapshot.connectionState ==
                    ConnectionState.waiting) {
                  return const Center(
                    child: CircularProgressIndicator(
                        color: AppTheme.primaryColor),
                  );
                }

                final members = snapshot.data ?? [];

                return ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: members.length,
                  itemBuilder: (context, index) {
                    final member = members[index];
                    final isCurrentMemberOwner =
                        member.role == 'owner';

                    return Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppTheme.cardColor,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: isCurrentMemberOwner
                              ? AppTheme.ownerBadge.withAlpha(40)
                              : AppTheme.dividerColor,
                        ),
                      ),
                      child: Row(
                        children: [
                          // Avatar
                          Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: isCurrentMemberOwner
                                    ? [
                                        AppTheme.ownerBadge.withAlpha(60),
                                        AppTheme.ownerBadge.withAlpha(30)
                                      ]
                                    : [
                                        AppTheme.accentColor.withAlpha(60),
                                        AppTheme.accentColor.withAlpha(30)
                                      ],
                              ),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Center(
                              child: Text(
                                member.email.isNotEmpty
                                    ? member.email[0].toUpperCase()
                                    : '?',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 18,
                                  color: isCurrentMemberOwner
                                      ? AppTheme.ownerBadge
                                      : AppTheme.accentColor,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 14),

                          // Info
                          Expanded(
                            child: Column(
                              crossAxisAlignment:
                                  CrossAxisAlignment.start,
                              children: [
                                Text(
                                  member.email,
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodyMedium
                                      ?.copyWith(
                                        fontWeight: FontWeight.w500,
                                      ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 4),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 8, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: isCurrentMemberOwner
                                        ? AppTheme.ownerBadge
                                            .withAlpha(25)
                                        : AppTheme.editorBadge
                                            .withAlpha(25),
                                    borderRadius:
                                        BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    isCurrentMemberOwner
                                        ? 'Sahip'
                                        : 'Düzenleyen',
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                      color: isCurrentMemberOwner
                                          ? AppTheme.ownerBadge
                                          : AppTheme.editorBadge,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),

                          // Remove button (sadece sahip, sahibi kaldıramaz)
                          if (_isOwner &&
                              !isCurrentMemberOwner)
                            IconButton(
                              onPressed: () =>
                                  _showRemoveMemberDialog(member),
                              icon: const Icon(
                                Icons.person_remove_outlined,
                                color: AppTheme.errorColor,
                                size: 22,
                              ),
                            ),
                        ],
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
