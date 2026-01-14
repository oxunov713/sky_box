// lib/pages/ai_chat_page_stt.dart
// INVESTOR DEMO VERSION - STT only, auto-submit on silence
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import '../cubits/files_cubit.dart';
import '../models/file_model.dart';
import '../services/ai_service.dart';
import '../utils/app_colors.dart';

class ChatMessage {
  final String id;
  final String text;
  final bool isUser;
  final DateTime timestamp;
  final List<FileModel>? foundFiles;
  final num? tokensUsed;

  ChatMessage({
    required this.id,
    required this.text,
    required this.isUser,
    required this.timestamp,
    this.foundFiles,
    this.tokensUsed,
  });
}

class SearchProgress {
  final int current;
  final int total;
  final String status;

  SearchProgress({
    required this.current,
    required this.total,
    required this.status,
  });
}

class AIChatPageSTT extends StatefulWidget {
  final String lockerId;
  final String lockerNumber;

  const AIChatPageSTT({
    Key? key,
    required this.lockerId,
    required this.lockerNumber,
  }) : super(key: key);

  @override
  State<AIChatPageSTT> createState() => _AIChatPageSTTState();
}

class _AIChatPageSTTState extends State<AIChatPageSTT>
    with TickerProviderStateMixin {
  final List<ChatMessage> _messages = [];
  final TextEditingController _textController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final AIService _aiService = AIService();

  // STT
  late stt.SpeechToText _speech;
  bool _isListening = false;
  String _currentTranscript = '';
  DateTime? _lastSpeechTime;

  bool _isSearching = false;
  SearchProgress? _currentProgress;
  num _totalTokens = 0;

  late AnimationController _waveController;
  late AnimationController _pulseController;

  @override
  void initState() {
    super.initState();
    _initAnimations();
    _initSpeech();
    _addWelcomeMessage();
  }

  void _initAnimations() {
    _waveController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    )..repeat();

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..repeat(reverse: true);
  }

  Future<void> _initSpeech() async {
    _speech = stt.SpeechToText();
    await _speech.initialize(
      onError: (error) => print('❌ STT Error: $error'),
      onStatus: (status) => print('🎤 STT Status: $status'),
    );
  }

  void _addWelcomeMessage() {
    setState(() {
      _messages.add(ChatMessage(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        text: '👋 Salom! SkyBox AI Demo\n\n'
            '🎤 Mikrofon bosing va gapiring\n'
            '⏱️ Gap tugaganda avtomatik jo\'natiladi\n'
            '🔍 Men fayllar ichidan qidirib topaman!\n\n'
            '📊 Free tokens: Unlimited (Demo)',
        isUser: false,
        timestamp: DateTime.now(),
      ));
    });
  }

  Future<void> _startListening() async {
    if (!_speech.isAvailable) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('❌ Mikrofon mavjud emas!')),
      );
      return;
    }

    setState(() {
      _isListening = true;
      _currentTranscript = '';
    });

    await _speech.listen(
      onResult: (result) {
        setState(() {
          _currentTranscript = result.recognizedWords;
          _lastSpeechTime = DateTime.now();
        });

        // Auto-submit after 2 seconds of silence
        _checkSilenceAndSubmit();
      },
      listenFor: const Duration(seconds: 30),
      pauseFor: const Duration(seconds: 2),
      cancelOnError: true,
      partialResults: true,
      localeId: 'uz_UZ', // Uzbek
    );
  }

  void _checkSilenceAndSubmit() {
    Future.delayed(const Duration(seconds: 2), () {
      if (_lastSpeechTime == null) return;

      final timeSinceLastSpeech =
          DateTime.now().difference(_lastSpeechTime!).inSeconds;

      if (timeSinceLastSpeech >= 2 && _currentTranscript.trim().isNotEmpty) {
        _stopListeningAndSubmit();
      }
    });
  }

  Future<void> _stopListeningAndSubmit() async {
    await _speech.stop();
    setState(() => _isListening = false);

    if (_currentTranscript.trim().isNotEmpty) {
      await _handleSendMessage(_currentTranscript);
    }
  }

  Future<void> _stopListening() async {
    await _speech.stop();
    setState(() => _isListening = false);
  }

  Future<void> _handleSendMessage([String? overrideText]) async {
    final text = overrideText ?? _textController.text.trim();
    if (text.isEmpty) return;

    // User message
    setState(() {
      _messages.insert(
        0,
        ChatMessage(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          text: text,
          isUser: true,
          timestamp: DateTime.now(),
        ),
      );
      _isSearching = true;
      _currentTranscript = '';
    });

    _textController.clear();
    _scrollToBottom();

    try {
      final filesState = context.read<FilesCubit>().state;
      final files =
      filesState is FilesLoaded ? filesState.files : <FileModel>[];

      // AI Search with progress
      final response = await _aiService.processQueryWithDeepSearch(
        query: text,
        files: files,
        lockerId: widget.lockerId,
        stopOnFirstMatch: false, // Set true to save tokens
        onProgress: (current, total, status) {
          if (mounted) {
            setState(() {
              _currentProgress = SearchProgress(
                current: current,
                total: total,
                status: status,
              );
            });
          }
        },
      );

      // Update token count
      _totalTokens = _aiService.getTotalTokensUsed();

      // AI response
      final aiMessage = ChatMessage(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        text: response.text,
        isUser: false,
        timestamp: DateTime.now(),
        foundFiles:
        response.foundFiles.isNotEmpty ? response.foundFiles : null,
        tokensUsed: response.tokensUsed,
      );

      setState(() {
        _messages.insert(0, aiMessage);
      });

      _scrollToBottom();
    } catch (e) {
      setState(() {
        _messages.insert(
          0,
          ChatMessage(
            id: DateTime.now().millisecondsSinceEpoch.toString(),
            text: '❌ Xatolik: $e',
            isUser: false,
            timestamp: DateTime.now(),
          ),
        );
      });
    } finally {
      setState(() {
        _isSearching = false;
        _currentProgress = null;
      });
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          0,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  void dispose() {
    _waveController.dispose();
    _pulseController.dispose();
    _textController.dispose();
    _scrollController.dispose();
    _speech.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 600;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: _buildAppBar(),
      body: Column(
        children: [
          if (_isSearching && _currentProgress != null) _buildProgressBar(),
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              reverse: true,
              padding: EdgeInsets.symmetric(
                horizontal: isMobile ? 16 : 24,
                vertical: 16,
              ),
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                final message = _messages[index];
                return _buildMessageBubble(message, isMobile);
              },
            ),
          ),
          _buildSTTInputArea(isMobile),
        ],
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: AppColors.surface,
      elevation: 0,
      leading: IconButton(
        icon: Icon(Icons.arrow_back, color: AppColors.textPrimary),
        onPressed: () => Navigator.pop(context),
      ),
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.auto_awesome, color: AppColors.accent, size: 20),
              const SizedBox(width: 8),
              const Text(
                'SkyBox AI',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: AppColors.accent.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  'DEMO',
                  style: TextStyle(
                    fontSize: 10,
                    color: AppColors.accent,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          Text(
            'Tokens: $_totalTokens',
            style: TextStyle(fontSize: 11, color: AppColors.textMuted),
          ),
        ],
      ),
      actions: [
        if (_isListening)
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Row(
              children: [
                SizedBox(
                  width: 20,
                  height: 20,
                  child: _buildWaveAnimation(),
                ),
                const SizedBox(width: 8),
                Text(
                  'Tinglayapman...',
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.error,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _buildProgressBar() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.accent.withOpacity(0.1),
            AppColors.accent.withOpacity(0.05),
          ],
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              _buildWaveAnimation(),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _currentProgress!.status,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    Text(
                      'Files: ${_currentProgress!.current}/${_currentProgress!.total}',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                '${((_currentProgress!.current / _currentProgress!.total) * 100).toInt()}%',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppColors.accent,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: _currentProgress!.current / _currentProgress!.total,
              backgroundColor: AppColors.background,
              valueColor: AlwaysStoppedAnimation<Color>(AppColors.accent),
              minHeight: 6,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWaveAnimation() {
    return SizedBox(
      width: 40,
      height: 40,
      child: AnimatedBuilder(
        animation: _waveController,
        builder: (context, child) {
          return CustomPaint(
            painter: WavePainter(
              animationValue: _waveController.value,
              color: AppColors.accent,
            ),
          );
        },
      ),
    );
  }

  Widget _buildMessageBubble(ChatMessage message, bool isMobile) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        mainAxisAlignment:
        message.isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!message.isUser) ...[
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [AppColors.accent, AppColors.accent.withOpacity(0.7)],
                ),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.auto_awesome,
                  color: Colors.white, size: 20),
            ),
            const SizedBox(width: 12),
          ],
          Flexible(
            child: Column(
              crossAxisAlignment: message.isUser
                  ? CrossAxisAlignment.end
                  : CrossAxisAlignment.start,
              children: [
                Container(
                  padding:
                  const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                  decoration: BoxDecoration(
                    gradient: message.isUser
                        ? LinearGradient(
                      colors: [
                        AppColors.accent,
                        AppColors.accent.withOpacity(0.8)
                      ],
                    )
                        : null,
                    color: message.isUser ? null : AppColors.surface,
                    borderRadius: BorderRadius.only(
                      topLeft: const Radius.circular(20),
                      topRight: const Radius.circular(20),
                      bottomLeft: Radius.circular(message.isUser ? 20 : 6),
                      bottomRight: Radius.circular(message.isUser ? 6 : 20),
                    ),
                  ),
                  child: Text(
                    message.text,
                    style: TextStyle(
                      color: message.isUser
                          ? Colors.white
                          : AppColors.textPrimary,
                      fontSize: 15,
                      height: 1.6,
                    ),
                  ),
                ),
                if (message.foundFiles != null &&
                    message.foundFiles!.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  _buildFoundFilesCard(message.foundFiles!),
                ],
              ],
            ),
          ),
          if (message.isUser) ...[
            const SizedBox(width: 12),
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: AppColors.accent.withOpacity(0.15),
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.person, color: AppColors.accent, size: 20),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildFoundFilesCard(List<FileModel> files) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.accent.withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '✅ Topilgan fayllar (${files.length})',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 15,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: files.map((file) => _buildFileChip(file)).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildFileChip(FileModel file) {
    return InkWell(
      onTap: () => context.read<FilesCubit>().openFile(file),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              AppColors.accent.withOpacity(0.1),
              AppColors.accent.withOpacity(0.05),
            ],
          ),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.insert_drive_file, size: 16, color: AppColors.accent),
            const SizedBox(width: 8),
            Text(
              file.name,
              style: TextStyle(fontSize: 13, color: AppColors.textPrimary),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSTTInputArea(bool isMobile) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: isMobile ? 16 : 24,
        vertical: 16,
      ),
      decoration: BoxDecoration(
        color: AppColors.surface,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 12,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        child: Column(
          children: [
            // STT Transcript Display
            if (_isListening && _currentTranscript.isNotEmpty)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      AppColors.accent.withOpacity(0.1),
                      AppColors.accent.withOpacity(0.05),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.accent.withOpacity(0.3)),
                ),
                child: Text(
                  _currentTranscript,
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),

            // Input Row
            Row(
              children: [
                // Microphone Button
                Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: _isListening
                          ? [Colors.red.shade600, Colors.red.shade400]
                          : [AppColors.accent, AppColors.accent.withOpacity(0.8)],
                    ),
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: (_isListening ? Colors.red : AppColors.accent)
                            .withOpacity(0.3),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: IconButton(
                    icon: Icon(
                      _isListening ? Icons.mic_off : Icons.mic,
                      color: Colors.white,
                      size: 28,
                    ),
                    onPressed: _isSearching
                        ? null
                        : (_isListening ? _stopListening : _startListening),
                  ),
                ),

                const SizedBox(width: 12),

                // Text Input
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                      color: AppColors.background,
                      borderRadius: BorderRadius.circular(28),
                      border: Border.all(color: AppColors.borderLight),
                    ),
                    child: TextField(
                      controller: _textController,
                      style:
                      TextStyle(color: AppColors.textPrimary, fontSize: 15),
                      decoration: InputDecoration(
                        hintText: 'Yoki yozing...',
                        hintStyle: TextStyle(color: AppColors.textMuted),
                        border: InputBorder.none,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 14,
                        ),
                      ),
                      maxLines: null,
                      textInputAction: TextInputAction.send,
                      onSubmitted: (_) => _handleSendMessage(),
                      enabled: !_isListening && !_isSearching,
                    ),
                  ),
                ),

                const SizedBox(width: 12),

                // Send Button
                Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        AppColors.accent,
                        AppColors.accent.withOpacity(0.8)
                      ],
                    ),
                    shape: BoxShape.circle,
                  ),
                  child: IconButton(
                    icon: const Icon(Icons.send_rounded,
                        color: Colors.white, size: 22),
                    onPressed: (_isSearching || _isListening)
                        ? null
                        : () => _handleSendMessage(),
                  ),
                ),
              ],
            ),

            // STT Status
            if (_isListening)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: Colors.red,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Tinglayapman... Gap tugaganda avtomatik jo\'natiladi',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.textMuted,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

// Wave Painter
class WavePainter extends CustomPainter {
  final double animationValue;
  final Color color;

  WavePainter({required this.animationValue, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    final centerY = size.height / 2;
    final barWidth = size.width / 5;

    for (int i = 0; i < 5; i++) {
      final x = i * barWidth;
      final delay = i * 0.2;
      final adjustedValue = (animationValue - delay) % 1.0;
      final height =
          size.height * (0.2 + 0.6 * (1 - (adjustedValue - 0.5).abs() * 2));

      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(x + 2, centerY - height / 2, barWidth - 4, height),
          const Radius.circular(2),
        ),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(WavePainter oldDelegate) =>
      animationValue != oldDelegate.animationValue;
}