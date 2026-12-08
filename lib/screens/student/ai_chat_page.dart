
import 'package:material_ui/material_ui.dart';
import 'package:flutter_markdown/flutter_markdown.dart';

import '../../constants/app_colors.dart';
import '../../models/chat_message.dart';
import '../../service/gemini_service.dart';

class AIChatPage extends StatefulWidget {
  const AIChatPage({super.key});

  @override
  State<AIChatPage> createState() => _AIChatPageState();
}

class _AIChatPageState extends State<AIChatPage> {
  final GeminiService _geminiService = GeminiService();

  final TextEditingController _messageController =
  TextEditingController();

  final ScrollController _scrollController =
  ScrollController();

  final List<ChatMessage> _messages = [];

  bool _isLoading = false;
  bool _isTyping = false;

  Future<void> _sendMessage() async {
    final message = _messageController.text.trim();

    if (message.isEmpty || _isLoading) return;

    _messageController.clear();

    // Add user message and an empty AI message.
    setState(() {
      _messages.add(
        ChatMessage(
          text: message,
          role: MessageRole.user,
        ),
      );

      _messages.add(
        ChatMessage(
          text: '',
          role: MessageRole.assistant,
        ),
      );

      _isLoading = true;
      _isTyping = true;
    });

    _scrollToBottom();

    try {
      await for (final chunk
      in _geminiService.sendMessageStream(message)) {
        if (!mounted) return;

        setState(() {
          _isTyping = false;

          final lastMessage = _messages.last;

          _messages[_messages.length - 1] = ChatMessage(
            text: lastMessage.text + chunk,
            role: MessageRole.assistant,
            timestamp: lastMessage.timestamp,
          );
        });

        _scrollToBottom();
      }
    } catch (e) {
      if (!mounted) return;

      final errorText = e.toString().toLowerCase();

      String displayMessage;

      if (errorText.contains('quota')) {
        displayMessage =
        'CampusCare AI has reached its usage limit. Please try again later.';
      } else if (errorText.contains('network') ||
          errorText.contains('socket')) {
        displayMessage =
        'Network connection failed. Please check your internet connection.';
      } else if (errorText.contains('unauthorized') ||
          errorText.contains('permission')) {
        displayMessage =
        'Unable to access the AI service. Please try again later.';
      } else {
        displayMessage =
        'Sorry, something went wrong. Please try again.';
      }

      setState(() {
        _messages[_messages.length - 1] = ChatMessage(
          text: displayMessage,
          role: MessageRole.assistant,
        );
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _isTyping = false;
        });

        _scrollToBottom();
      }
    }
  }

  void _startNewChat() {
    setState(() {
      _messages.clear();
      _geminiService.startNewChat();
    });

    _messageController.clear();

    if (_scrollController.hasClients) {
      _scrollController.jumpTo(0);
    }
  }
  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollController.hasClients) return;

      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    });
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: page,
      appBar: AppBar(
        backgroundColor: forest,
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Row(
          children: [
            CircleAvatar(
              backgroundColor: Color(0xFFE4F0C5),
              child: Icon(
                Icons.smart_toy_outlined,
                color: forest,
              ),
            ),
            SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'CampusCare AI',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  'AI Assistant',
                  style: TextStyle(
                    fontSize: 12,
                    color: Color(0xFFDCEBB6),
                  ),
                ),
              ],
            ),
          ],
        ),
        actions: [

          IconButton(
            tooltip: 'New Chat',
            onPressed: _isLoading ? null : _startNewChat,
            icon: const Icon(Icons.add_comment_outlined),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: _messages.isEmpty
                  ? _buildWelcomeScreen()
                  : _buildMessageList(),
            ),
            _buildMessageInput(),
          ],
        ),
      ),
    );
  }

  Widget _buildWelcomeScreen() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 76,
              height: 76,
              decoration: BoxDecoration(
                color: paleGreen,
                borderRadius: BorderRadius.circular(24),
              ),
              child: const Icon(
                Icons.smart_toy_outlined,
                color: forest,
                size: 42,
              ),
            ),
            const SizedBox(height: 22),
            const Text(
              'Hello! I’m CampusCare AI',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: ink,
                fontSize: 21,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 10),
            const Text(
              'How can I help you today? '
                  'Ask me anything and let’s explore together.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: muted,
                fontSize: 14,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 24),
            _buildSuggestion(
              'Explain artificial intelligence',
            ),
            const SizedBox(height: 10),
            _buildSuggestion(
              'Give me some study tips',
            ),
            const SizedBox(height: 10),
            _buildSuggestion(
              'How can I improve my productivity?',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSuggestion(String suggestion) {
    return InkWell(
      onTap: _isLoading
          ? null
          : () {
        _messageController.text = suggestion;
        _sendMessage();
      },
      borderRadius: BorderRadius.circular(14),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 13,
        ),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: line),
        ),
        child: Row(
          children: [
            const Icon(
              Icons.chat_bubble_outline,
              color: teal,
              size: 18,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                suggestion,
                style: const TextStyle(
                  color: ink,
                  fontSize: 13,
                ),
              ),
            ),
            const Icon(
              Icons.arrow_forward_ios,
              color: muted,
              size: 14,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMessageList() {
    return ListView.builder(
      controller: _scrollController,
      padding: const EdgeInsets.all(16),
      itemCount: _messages.length + (_isTyping ? 1 : 0),
      itemBuilder: (context, index) {
        if (_isTyping && index == _messages.length) {
          return _buildTypingIndicator();
        }

        return _buildMessageBubble(_messages[index]);
      },
    );
  }
  Widget _buildTypingIndicator() {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: line),
        ),
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _TypingDot(delay: 0),
            SizedBox(width: 5),
            _TypingDot(delay: 150),
            SizedBox(width: 5),
            _TypingDot(delay: 300),
          ],
        ),
      ),
    );
  }

  Widget _buildMessageBubble(ChatMessage message) {

    return Align(
      alignment: message.isUser
          ? Alignment.centerRight
          : Alignment.centerLeft,
      child: Container(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.78,
        ),
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.symmetric(
          horizontal: 15,
          vertical: 12,
        ),
        decoration: BoxDecoration(
          color: message.isUser ? forest : Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(18),
            topRight: const Radius.circular(18),
            bottomLeft: Radius.circular(
              message.isUser ? 18 : 4,
            ),
            bottomRight: Radius.circular(
              message.isUser ? 4 : 18,
            ),
          ),
          border: message.isUser
              ? null
              : Border.all(color: line),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            message.isUser
                ? Text(
              message.text,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 14,
                height: 1.5,
              ),
            )
                : MarkdownBody(
              data: message.text,
              selectable: true,
              styleSheet: MarkdownStyleSheet(
                p: const TextStyle(
                  color: ink,
                  fontSize: 14,
                  height: 1.5,
                ),
                strong: const TextStyle(
                  color: ink,
                  fontWeight: FontWeight.bold,
                ),
                h1: const TextStyle(
                  color: ink,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
                h2: const TextStyle(
                  color: ink,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
                h3: const TextStyle(
                  color: ink,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
                listBullet: const TextStyle(
                  color: teal,
                  fontSize: 14,
                ),
                code: const TextStyle(
                  color: forest,
                  backgroundColor: paleGreen,
                  fontSize: 13,
                ),
              ),
            ),
            const SizedBox(height: 5),
            Text(
              _formatTime(message.timestamp),
              style: TextStyle(
                color: message.isUser
                    ? Colors.white70
                    : muted,
                fontSize: 10,
              ),
            ),
          ],
        ),
      ),
    );
  }



  Widget _buildMessageInput() {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(
          top: BorderSide(color: line),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: TextField(
              controller: _messageController,
              minLines: 1,
              maxLines: 4,
              textCapitalization: TextCapitalization.sentences,
              textInputAction: TextInputAction.send,
              onSubmitted: (_) => _sendMessage(),
              decoration: InputDecoration(
                hintText: 'Ask me anything...',
                hintStyle: const TextStyle(
                  color: muted,
                  fontSize: 14,
                ),
                filled: true,
                fillColor: page,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 13,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(24),
                  borderSide: BorderSide.none,
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(24),
                  borderSide: const BorderSide(color: line),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(24),
                  borderSide: const BorderSide(color: teal),
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          SizedBox(
            width: 48,
            height: 48,
            child: IconButton.filled(
              onPressed: _isLoading ? null : _sendMessage,
              style: IconButton.styleFrom(
                backgroundColor: forest,
                foregroundColor: Colors.white,
                disabledBackgroundColor: muted,
              ),
              icon: const Icon(Icons.send_rounded),
            ),
          ),
        ],
      ),
    );
  }

  String _formatTime(DateTime time) {
    final hour = time.hour.toString().padLeft(2, '0');
    final minute = time.minute.toString().padLeft(2, '0');

    return '$hour:$minute';
  }
}
class _TypingDot extends StatefulWidget {
  final int delay;

  const _TypingDot({required this.delay});

  @override
  State<_TypingDot> createState() => _TypingDotState();
}

class _TypingDotState extends State<_TypingDot>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );

    Future.delayed(Duration(milliseconds: widget.delay), () {
      if (mounted) {
        _controller.repeat(reverse: true);
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: Tween<double>(
        begin: 0.3,
        end: 1.0,
      ).animate(_controller),
      child: Container(
        width: 7,
        height: 7,
        decoration: const BoxDecoration(
          color: teal,
          shape: BoxShape.circle,
        ),
      ),
    );
  }
}
