import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';
import '../../models/folder_model.dart';

class FolderCard extends StatelessWidget {
  final FolderModel folder;
  final String currentUid;
  final VoidCallback onTap;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;
  final VoidCallback? onShare;

  const FolderCard({
    super.key,
    required this.folder,
    required this.currentUid,
    required this.onTap,
    this.onEdit,
    this.onDelete,
    this.onShare,
  });

  @override
  Widget build(BuildContext context) {
    final isOwner = folder.isOwner(currentUid);
    final memberCount = folder.members.length;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Material(
        color: AppTheme.cardColor,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: isOwner
                    ? AppTheme.primaryColor.withAlpha(50)
                    : AppTheme.dividerColor,
                width: 1,
              ),
            ),
            child: Row(
              children: [
                // Folder icon
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: isOwner
                          ? [
                              AppTheme.primaryColor.withAlpha(40),
                              AppTheme.primaryColor.withAlpha(20)
                            ]
                          : [
                              AppTheme.accentColor.withAlpha(40),
                              AppTheme.accentColor.withAlpha(20)
                            ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(
                    Icons.folder_rounded,
                    color: isOwner ? AppTheme.primaryColor : AppTheme.accentColor,
                    size: 28,
                  ),
                ),
                const SizedBox(width: 16),

                // Folder info
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        folder.folderName,
                        style:
                            Theme.of(context).textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          // Role badge
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: isOwner
                                  ? AppTheme.ownerBadge.withAlpha(30)
                                  : AppTheme.editorBadge.withAlpha(30),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              isOwner ? 'Sahip' : 'Düzenleyen',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: isOwner
                                    ? AppTheme.ownerBadge
                                    : AppTheme.editorBadge,
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          // Member count
                          Icon(Icons.people_outline,
                              size: 14, color: AppTheme.textSecondary),
                          const SizedBox(width: 4),
                          Text(
                            '$memberCount',
                            style: TextStyle(
                              fontSize: 12,
                              color: AppTheme.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                // Menu
                if (isOwner)
                  PopupMenuButton<String>(
                    icon: Icon(Icons.more_vert,
                        color: AppTheme.textSecondary, size: 22),
                    color: AppTheme.surfaceColor,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                    onSelected: (value) {
                      switch (value) {
                        case 'edit':
                          onEdit?.call();
                        case 'share':
                          onShare?.call();
                        case 'delete':
                          onDelete?.call();
                      }
                    },
                    itemBuilder: (context) => [
                      const PopupMenuItem(
                        value: 'edit',
                        child: Row(
                          children: [
                            Icon(Icons.edit_outlined,
                                size: 20, color: AppTheme.primaryColor),
                            SizedBox(width: 12),
                            Text('Düzenle'),
                          ],
                        ),
                      ),
                      const PopupMenuItem(
                        value: 'share',
                        child: Row(
                          children: [
                            Icon(Icons.share_outlined,
                                size: 20, color: AppTheme.accentColor),
                            SizedBox(width: 12),
                            Text('Paylaş'),
                          ],
                        ),
                      ),
                      const PopupMenuItem(
                        value: 'delete',
                        child: Row(
                          children: [
                            Icon(Icons.delete_outlined,
                                size: 20, color: AppTheme.errorColor),
                            SizedBox(width: 12),
                            Text('Sil',
                                style: TextStyle(color: AppTheme.errorColor)),
                          ],
                        ),
                      ),
                    ],
                  )
                else
                  Icon(Icons.chevron_right_rounded,
                      color: AppTheme.textSecondary),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
