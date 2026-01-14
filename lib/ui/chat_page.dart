import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../services/messages_api_service.dart';
import '../models/message_model.dart';
import '../utils/app_colors.dart';
import 'package:google_fonts/google_fonts.dart';

class ChatPage extends StatefulWidget {
  final String lockerNumber;

  const ChatPage({Key? key, required this.lockerNumber}) : super(key: key);

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  final _apiService = MessagesApiService();
  final _messageController = TextEditingController();
  final _scrollController = ScrollController();

  List<MessageModel> _messages = [];
  MessageModel? _replyingTo;
  String? _showMenuFor;
  bool _isLoading = false;
  bool _isSending = false;
  RealtimeChannel? _channel;
  OverlayEntry? _menuOverlay;

  @override
  void initState() {
    super.initState();
    _loadMessages();
    _subscribeToMessages();
  }

  @override
  void dispose() {
    _removeMenu();
    _messageController.dispose();
    _scrollController.dispose();
    if (_channel != null) {
      _apiService.unsubscribeFromChannel(_channel!);
    }
    super.dispose();
  }

  Future<void> _loadMessages() async {
    setState(() => _isLoading = true);

    try {
      final data = await _apiService.getMessages(
        lockerNumber: widget.lockerNumber,
        limit: 100,
      );

      setState(() {
        _messages = data.map((m) => MessageModel.fromJson(m)).toList();
        _messages.sort((a, b) => a.createdAt.compareTo(b.createdAt));
      });

      _scrollToBottom();
    } catch (e) {
      _showError('Xabarlarni yuklashda xatolik: $e');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _subscribeToMessages() {
    _channel = _apiService.subscribeToMessages((payload) {
      if (payload.eventType == PostgresChangeEvent.insert) {
        final newMessage = MessageModel.fromJson(payload.newRecord);
        if (newMessage.lockerNumber == widget.lockerNumber) {
          setState(() {
            _messages.add(newMessage);
          });
          _scrollToBottom();
        }
      } else if (payload.eventType == PostgresChangeEvent.update) {
        final updatedMessage = MessageModel.fromJson(payload.newRecord);
        setState(() {
          final index = _messages.indexWhere((m) => m.id == updatedMessage.id);
          if (index != -1) {
            _messages[index] = updatedMessage;
          }
        });
      } else if (payload.eventType == PostgresChangeEvent.delete) {
        final deletedId = payload.oldRecord['id'] as String;
        setState(() {
          _messages.removeWhere((m) => m.id == deletedId);
        });
      }
    });
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _sendMessage() async {
    if (_messageController.text.trim().isEmpty) return;

    setState(() => _isSending = true);

    try {
      await _apiService.sendMessage(
        message: _messageController.text.trim(),
        senderType: 'user',
        lockerNumber: widget.lockerNumber,
        replyToMessageId: _replyingTo?.id,
      );

      _messageController.clear();
      setState(() => _replyingTo = null);
      _scrollToBottom();
    } catch (e) {
      _showError('Xabar yuborishda xatolik: $e');
    } finally {
      setState(() => _isSending = false);
    }
  }

  void _handleReply(MessageModel message) {
    setState(() {
      _replyingTo = message;
    });
  }

  Future<void> _handleCopy(MessageModel message) async {
    await Clipboard.setData(ClipboardData(text: message.message));

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Xabar nusxalandi'),
          backgroundColor: AppColors.success,
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  Future<void> _handleDelete(MessageModel message) async {
    if (message.senderType != 'user') {
      _showError('Siz faqat o\'z xabarlaringizni o\'chirishingiz mumkin');
      return;
    }

    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          'Xabarni o\'chirish',
          style: TextStyle(color: AppColors.textPrimary),
        ),
        content: Text(
          'Bu xabarni o\'chirishni xohlaysizmi?',
          style: TextStyle(color: AppColors.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(
              'Bekor qilish',
              style: TextStyle(color: AppColors.textMuted),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text('O\'chirish', style: TextStyle(color: AppColors.error)),
          ),
        ],
      ),
    );

    if (confirm == true) {
      try {
        await _apiService.deleteMessage(message.id);
      } catch (e) {
        _showError('O\'chirishda xatolik: $e');
      }
    }
  }

  void _showError(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppColors.error,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  String _formatTime(DateTime dateTime) {
    final localTime = dateTime.toLocal(); // FIKS
    final now = DateTime.now();
    final diff = now.difference(localTime);

    if (diff.inMinutes < 1) return 'Hozir';
    if (diff.inHours < 1) return '${diff.inMinutes} daqiqa oldin';
    if (diff.inDays < 1) return '${diff.inHours} soat oldin';

    return '${localTime.day} ${_getMonthName(localTime.month)}';
  }

  String _getMonthName(int month) {
    const months = [
      'Yan',
      'Fev',
      'Mar',
      'Apr',
      'May',
      'Iyun',
      'Iyul',
      'Avg',
      'Sen',
      'Okt',
      'Noy',
      'Dek',
    ];
    return months[month - 1];
  }

  MessageModel? _getReplyMessage(String? replyToId) {
    if (replyToId == null) return null;
    try {
      return _messages.firstWhere((m) => m.id == replyToId);
    } catch (e) {
      return null;
    }
  }

  // ============================================
  // MENU MANAGEMENT
  // ============================================

  void _toggleMenuFor(
    MessageModel message,
    BuildContext context,
    RenderBox iconBox,
  ) {
    if (_showMenuFor == message.id) {
      _removeMenu();
      return;
    }

    _removeMenu();

    final overlay = Overlay.of(context);
    final iconPos = iconBox.localToGlobal(Offset.zero);
    final iconSize = iconBox.size;
    final screenWidth = MediaQuery.of(context).size.width;
    final isMyMessage = message.senderType == 'user';

    // Menu o'lchamini hisoblash
    const menuWidth = 200.0;
    const menuPadding = 16.0;

    // Menu pozitsiyasini ekran chetidan chiqmasligi uchun hisoblash
    double menuLeft = iconPos.dx;
    if (menuLeft + menuWidth > screenWidth - menuPadding) {
      menuLeft = screenWidth - menuWidth - menuPadding;
    }
    if (menuLeft < menuPadding) {
      menuLeft = menuPadding;
    }

    _menuOverlay = OverlayEntry(
      builder: (context) => GestureDetector(
        onTap: _removeMenu,
        behavior: HitTestBehavior.translucent,
        child: Stack(
          children: [
            Positioned(
              left: menuLeft,
              top: iconPos.dy + iconSize.height + 6,
              child: TweenAnimationBuilder<double>(
                duration: const Duration(milliseconds: 150),
                tween: Tween(begin: 0.0, end: 1.0),
                curve: Curves.easeOutCubic,
                builder: (context, value, child) {
                  return Transform.scale(
                    scale: 0.9 + (0.1 * value),
                    alignment: Alignment.topLeft,
                    child: Opacity(opacity: value, child: child),
                  );
                },
                child: GestureDetector(
                  onTap: () {},
                  // Menu ichidagi taplarga to'sqinlik qilmaslik
                  child: Material(
                    elevation: 8,
                    borderRadius: BorderRadius.circular(12),
                    color: AppColors.surface,
                    child: Container(
                      width: menuWidth,
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.borderLight),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _buildMenuItem(
                            icon: Icons.reply,
                            label: 'Javob berish',
                            onTap: () {
                              _handleReply(message);
                              _removeMenu();
                            },
                          ),
                          _buildMenuDivider(),
                          _buildMenuItem(
                            icon: Icons.copy,
                            label: 'Nusxa olish',
                            onTap: () {
                              _handleCopy(message);
                              _removeMenu();
                            },
                          ),
                          if (isMyMessage) ...[
                            _buildMenuDivider(),
                            _buildMenuItem(
                              icon: Icons.delete,
                              label: 'O\'chirish',
                              color: AppColors.error,
                              onTap: () async {
                                await _handleDelete(message);
                                _removeMenu();
                                _loadMessages();
                              },
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );

    overlay.insert(_menuOverlay!);
    setState(() {
      _showMenuFor = message.id;
    });
  }

  void _removeMenu() {
    _menuOverlay?.remove();
    _menuOverlay = null;
    if (mounted) {
      setState(() {
        _showMenuFor = null;
      });
    }
  }

  Widget _buildMenuDivider() {
    return Container(
      height: 1,
      margin: const EdgeInsets.symmetric(horizontal: 8),
      color: AppColors.borderLight,
    );
  }

  Widget _buildMenuItem({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    Color? color,
  }) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: InkWell(
        onTap: onTap,
        hoverColor: AppColors.surfaceLight,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              Icon(icon, size: 18, color: color ?? AppColors.textPrimary),
              const SizedBox(width: 12),
              Text(
                label,
                style: TextStyle(
                  fontSize: 14,
                  color: color ?? AppColors.textPrimary,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ============================================
  // UI BUILD METHODS
  // ============================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: _buildAppBar(),
      body: Column(
        children: [
          Expanded(
            child: GestureDetector(
              onTap: _removeMenu,
              behavior: HitTestBehavior.translucent,
              child: _isLoading
                  ? Center(
                      child: CircularProgressIndicator(color: AppColors.accent),
                    )
                  : _messages.isEmpty
                  ? _buildEmptyState()
                  : _buildMessagesList(),
            ),
          ),
          if (_replyingTo != null) _buildReplyBar(),
          _buildInputArea(),
        ],
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: AppColors.surface,
      elevation: 0,
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${widget.lockerNumber} - javon uchun maxsus operator',
            style: GoogleFonts.inter(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              letterSpacing: -0.2,
            ),
          ),
          Row(
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: AppColors.success,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 6),
              Text(
                'Online',
                style: GoogleFonts.inter(
                  fontSize: 12,
                  fontWeight: FontWeight.w400,
                  color: AppColors.textMuted,
                  letterSpacing: -0.1,
                ),
              ),
            ],
          ),
        ],
      ),
      actions: [
        IconButton(
          onPressed: () => _loadMessages(),
          icon: Icon(Icons.refresh, color: AppColors.textMuted),
        ),
      ],
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.chat_bubble_outline, size: 64, color: AppColors.textMuted),
          const SizedBox(height: 16),
          Text(
            'Hali xabarlar yo\'q',
            style: TextStyle(fontSize: 16, color: AppColors.textSecondary),
          ),
          const SizedBox(height: 8),
          Text(
            'Birinchi xabaringizni yuboring',
            style: TextStyle(fontSize: 14, color: AppColors.textMuted),
          ),
        ],
      ),
    );
  }

  Widget _buildMessagesList() {
    return ListView.builder(
      controller: _scrollController,
      padding: const EdgeInsets.all(20),
      itemCount: _messages.length,
      itemBuilder: (context, index) {
        final message = _messages[index];
        final isMyMessage = message.senderType == 'user';
        final replyMessage = _getReplyMessage(message.replyToMessageId);

        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Align(
            alignment: isMyMessage
                ? Alignment.centerRight
                : Alignment.centerLeft,
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: MediaQuery.of(context).size.width * 0.75,
              ),
              child: Column(
                crossAxisAlignment: isMyMessage
                    ? CrossAxisAlignment.end
                    : CrossAxisAlignment.start,
                children: [
                  if (replyMessage != null)
                    _buildReplyPreview(replyMessage, isMyMessage),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Flexible(
                        child: _buildMessageBubble(message, isMyMessage),
                      ),
                      const SizedBox(width: 4),
                      _buildMessageMenuButton(message, isMyMessage),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildReplyPreview(MessageModel replyMessage, bool isMyMessage) {
    return Container(
      margin: const EdgeInsets.only(bottom: 4),
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: isMyMessage
            ? AppColors.accent.withOpacity(0.1)
            : AppColors.surfaceLight.withOpacity(0.5),
        borderRadius: BorderRadius.circular(8),
        border: Border(
          left: BorderSide(
            color: isMyMessage ? AppColors.accent : AppColors.textMuted,
            width: 3,
          ),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            replyMessage.senderType == 'user' ? 'Siz' : 'Operator',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: AppColors.textMuted,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            replyMessage.message.length > 50
                ? '${replyMessage.message.substring(0, 50)}...'
                : replyMessage.message,
            style: TextStyle(fontSize: 13, color: AppColors.textMuted),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildMessageBubble(MessageModel message, bool isMyMessage) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: isMyMessage ? AppColors.accent : AppColors.surfaceLight,
        borderRadius: BorderRadius.only(
          topLeft: const Radius.circular(16),
          topRight: const Radius.circular(16),
          bottomLeft: Radius.circular(isMyMessage ? 16 : 4),
          bottomRight: Radius.circular(isMyMessage ? 4 : 16),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            message.message,
            style: TextStyle(
              fontSize: 15,
              color: isMyMessage ? Colors.white : AppColors.textPrimary,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 4),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                _formatTime(message.createdAt),
                style: TextStyle(
                  fontSize: 11,
                  color: isMyMessage
                      ? Colors.white.withOpacity(0.7)
                      : AppColors.textMuted,
                ),
              ),
              if (isMyMessage) ...[
                const SizedBox(width: 6),
                Text(
                  message.isRead ? '✓✓' : '✓',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.white.withOpacity(0.7),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMessageMenuButton(MessageModel message, bool isMyMessage) {
    final isMenuOpen = _showMenuFor == message.id;

    return Builder(
      builder: (context) {
        return MouseRegion(
          cursor: SystemMouseCursors.click,
          child: GestureDetector(
            behavior: HitTestBehavior.translucent,
            onTap: () {
              final renderBox = context.findRenderObject() as RenderBox;
              _toggleMenuFor(message, context, renderBox);
            },
            child: Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: isMenuOpen ? AppColors.surfaceLight : Colors.transparent,
                borderRadius: BorderRadius.circular(4),
              ),
              child: Icon(
                Icons.more_vert,
                size: 18,
                color: isMenuOpen ? AppColors.accent : AppColors.textMuted,
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildReplyBar() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surfaceLight,
        border: Border(top: BorderSide(color: AppColors.borderLight)),
      ),
      child: Row(
        children: [
          Container(
            width: 3,
            height: 40,
            decoration: BoxDecoration(
              color: AppColors.accent,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Javob berilmoqda',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.accent,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _replyingTo!.message.length > 50
                      ? '${_replyingTo!.message.substring(0, 50)}...'
                      : _replyingTo!.message,
                  style: TextStyle(
                    fontSize: 14,
                    color: AppColors.textSecondary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: () => setState(() => _replyingTo = null),
            icon: Icon(Icons.close, color: AppColors.textMuted, size: 20),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
          ),
        ],
      ),
    );
  }

  Widget _buildInputArea() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.borderLight)),
      ),
      child: SafeArea(
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: _messageController,
                enabled: !_isSending,
                maxLines: 1,
                textInputAction: TextInputAction.send,
                onSubmitted: (_) => _sendMessage(),
                style: TextStyle(color: AppColors.textPrimary, fontSize: 15),
                decoration: InputDecoration(
                  hintText: 'Xabar yozing...',
                  hintStyle: TextStyle(color: AppColors.textMuted),
                  filled: true,
                  fillColor: AppColors.surfaceLight,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(24),
                    borderSide: BorderSide(color: AppColors.borderLight),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(24),
                    borderSide: BorderSide(color: AppColors.borderLight),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(24),
                    borderSide: BorderSide(color: AppColors.accent),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Material(
              color: _messageController.text.trim().isNotEmpty && !_isSending
                  ? AppColors.accent
                  : AppColors.surfaceLight,
              borderRadius: BorderRadius.circular(24),
              child: InkWell(
                onTap: _messageController.text.trim().isNotEmpty && !_isSending
                    ? _sendMessage
                    : null,
                borderRadius: BorderRadius.circular(24),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 12,
                  ),
                  child: _isSending
                      ? SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : Icon(Icons.send, size: 18, color: Colors.white),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
