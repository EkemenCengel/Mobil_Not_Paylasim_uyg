import 'package:flutter/material.dart';
import '../../models/note_model.dart';
import '../../services/note_service.dart';
import '../../theme/app_theme.dart';

class NoteDetailScreen extends StatefulWidget {
  final String folderId;
  final NoteModel? note; // null ise yeni not
  final bool canEdit;
  final bool isOwner;

  const NoteDetailScreen({
    super.key,
    required this.folderId,
    this.note,
    required this.canEdit,
    required this.isOwner,
  });

  @override
  State<NoteDetailScreen> createState() => _NoteDetailScreenState();
}

class _NoteDetailScreenState extends State<NoteDetailScreen> {
  final _noteService = NoteService();
  late TextEditingController _titleController;
  late TextEditingController _contentController;
  bool _isLoading = false;
  bool _hasChanges = false;

  bool get _isNew => widget.note == null;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.note?.title ?? '');
    _contentController =
        TextEditingController(text: widget.note?.content ?? '');

    _titleController.addListener(_onTextChanged);
    _contentController.addListener(_onTextChanged);
  }

  void _onTextChanged() {
    if (!_hasChanges) {
      setState(() => _hasChanges = true);
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  // Email ile not gönder
  Future<void> _sendViaEmail() async {
    final title = _titleController.text.trim();
    final content = _contentController.text.trim();

    final emailController = TextEditingController();

    final email = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Email ile Gönder'),
        content: TextField(
          controller: emailController,
          keyboardType: TextInputType.emailAddress,
          decoration: const InputDecoration(
            hintText: 'alici@email.com',
            labelText: 'Alıcı Email',
            prefixIcon: Icon(Icons.email_outlined),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('İptal'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, emailController.text.trim()),
            child: const Text('Gönder'),
          ),
        ],
      ),
    );

    if (email == null || email.isEmpty) return;

    final subject = Uri.encodeComponent(title.isNotEmpty ? title : 'Not Paylaşımı');
    final body = Uri.encodeComponent(
      '${title.isNotEmpty ? "$title\n\n" : ""}$content\n\n— Paylaşımlı Not Uygulaması ile gönderildi',
    );

    final uri = Uri.parse('mailto:$email?subject=$subject&body=$body');

    try {
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri);
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Email uygulaması bulunamadı')),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Hata: $e')),
        );
      }
    }
  }

  // Sistem paylaşım menüsü
  void _shareNote() {
    final title = _titleController.text.trim();
    final content = _contentController.text.trim();

    final text = '${title.isNotEmpty ? "$title\n\n" : ""}$content';

    SharePlus.instance.share(
      ShareParams(
        text: text,
        subject: title.isNotEmpty ? title : 'Not Paylaşımı',
      ),
    );
  }

  // Paylaşım menüsü
  void _showShareMenu() {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.cardColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppTheme.textSecondary.withAlpha(80),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Notu Paylaş',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 16),
            ListTile(
              leading: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppTheme.primaryColor.withAlpha(25),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.email_outlined, color: AppTheme.primaryColor),
              ),
              title: const Text('Email ile Gönder'),
              subtitle: Text(
                'Belirli bir email adresine gönder',
                style: TextStyle(color: AppTheme.textSecondary, fontSize: 12),
              ),
              onTap: () {
                Navigator.pop(context);
                _sendViaEmail();
              },
            ),
            const SizedBox(height: 8),
            ListTile(
              leading: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppTheme.accentColor.withAlpha(25),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.share_outlined, color: AppTheme.accentColor),
              ),
              title: const Text('Diğer Uygulamalar'),
              subtitle: Text(
                'WhatsApp, Telegram vb. ile paylaş',
                style: TextStyle(color: AppTheme.textSecondary, fontSize: 12),
              ),
              onTap: () {
                Navigator.pop(context);
                _shareNote();
              },
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }

  Future<void> _saveNote() async {
    final title = _titleController.text.trim();
    final content = _contentController.text.trim();

    if (title.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Row(
            children: [
              Icon(Icons.warning_amber_rounded,
                  color: AppTheme.warningColor, size: 20),
              SizedBox(width: 12),
              Text('Başlık boş olamaz'),
            ],
          ),
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      if (_isNew) {
        await _noteService.addNote(
          folderId: widget.folderId,
          title: title,
          content: content,
        );
      } else {
        await _noteService.updateNote(
          folderId: widget.folderId,
          noteId: widget.note!.noteId,
          title: title,
          content: content,
        );
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.check_circle,
                    color: AppTheme.successColor, size: 20),
                const SizedBox(width: 12),
                Text(_isNew ? 'Not oluşturuldu' : 'Not güncellendi'),
              ],
            ),
          ),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Hata: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<bool> _onWillPop() async {
    if (!_hasChanges || !widget.canEdit) return true;

    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Kaydedilmemiş Değişiklikler'),
        content: const Text(
          'Değişiklikleriniz kaydedilmedi. Çıkmak istediğinizden emin misiniz?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Hayır'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.errorColor),
            child: const Text('Çık'),
          ),
        ],
      ),
    );

    return result ?? false;
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_hasChanges || !widget.canEdit,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;
        final shouldPop = await _onWillPop();
        if (shouldPop && context.mounted) {
          Navigator.pop(context);
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(_isNew ? 'Yeni Not' : 'Not Düzenle'),
          actions: [
            // Paylaş butonu
            IconButton(
              onPressed: _showShareMenu,
              icon: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppTheme.accentColor.withAlpha(25),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.share_outlined,
                  color: AppTheme.accentColor,
                  size: 20,
                ),
              ),
            ),
            if (widget.canEdit)
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: _isLoading
                    ? const Padding(
                        padding: EdgeInsets.all(12),
                        child: SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.5,
                            color: AppTheme.primaryColor,
                          ),
                        ),
                      )
                    : IconButton(
                        onPressed: _saveNote,
                        icon: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: AppTheme.primaryColor.withAlpha(25),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(
                            Icons.check_rounded,
                            color: AppTheme.primaryColor,
                          ),
                        ),
                      ),
              ),
          ],
        ),
        body: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              // Başlık
              TextField(
                controller: _titleController,
                readOnly: !widget.canEdit,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                decoration: InputDecoration(
                  hintText: 'Başlık',
                  hintStyle: TextStyle(
                    color: AppTheme.textSecondary.withAlpha(120),
                    fontWeight: FontWeight.bold,
                  ),
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  fillColor: Colors.transparent,
                  filled: true,
                  contentPadding: const EdgeInsets.symmetric(
                      horizontal: 4, vertical: 8),
                ),
                textCapitalization: TextCapitalization.sentences,
              ),

              // Bilgi satırı
              if (!_isNew) ...[
                Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
                  child: Row(
                    children: [
                      Icon(Icons.person_outline,
                          size: 14, color: AppTheme.textSecondary),
                      const SizedBox(width: 6),
                      Text(
                        widget.note!.createdByEmail.isNotEmpty
                            ? widget.note!.createdByEmail
                            : 'Bilinmeyen',
                        style: TextStyle(
                          fontSize: 12,
                          color: AppTheme.textSecondary,
                        ),
                      ),
                      const SizedBox(width: 16),
                      if (!widget.canEdit)
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: AppTheme.warningColor.withAlpha(30),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: const Text(
                            'Salt Okunur',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: AppTheme.warningColor,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                const Divider(),
              ],

              // İçerik
              Expanded(
                child: TextField(
                  controller: _contentController,
                  readOnly: !widget.canEdit,
                  maxLines: null,
                  expands: true,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        height: 1.7,
                      ),
                  decoration: InputDecoration(
                    hintText: 'Notunuzu buraya yazın...',
                    hintStyle: TextStyle(
                      color: AppTheme.textSecondary.withAlpha(120),
                    ),
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    fillColor: Colors.transparent,
                    filled: true,
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 4, vertical: 8),
                  ),
                  textCapitalization: TextCapitalization.sentences,
                  textAlignVertical: TextAlignVertical.top,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
