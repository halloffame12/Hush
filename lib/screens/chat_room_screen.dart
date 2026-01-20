import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class ChatRoomScreen extends StatefulWidget {
  final String roomId;

  const ChatRoomScreen({
    super.key,
    required this.roomId,
  });

  @override
  State<ChatRoomScreen> createState() => _ChatRoomScreenState();
}

class _ChatRoomScreenState extends State<ChatRoomScreen> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final List<Map<String, String>> _messages = [];
  final bool _isTyping = false;

  @override
  void initState() {
    super.initState();
    _loadMessages();
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _loadMessages() async {
    // Simulate loading messages from server
    await Future.delayed(const Duration(milliseconds: 300));
    if (mounted) {
      setState(() {
        _messages.add({
          'sender': 'Echo_abc123',
          'content': 'Hey, welcome!',
          'isOwn': 'false',
        });
        _messages.add({
          'sender': 'You',
          'content': 'Thanks! How is it here?',
          'isOwn': 'true',
        });
        _messages.add({
          'sender': 'Echo_abc123',
          'content': 'Pretty quiet, I like it.',
          'isOwn': 'false',
        });
      });
      _scrollToBottom();
    }
  }

  void _scrollToBottom() {
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  void _sendMessage() {
    final text = _messageController.text.trim();
    if (text.isEmpty) return;

    setState(() {
      _messages.add({
        'sender': 'You',
        'content': text,
        'isOwn': 'true',
      });
    });

    _messageController.clear();
    _scrollToBottom();

    // Simulate server echo
    Future.delayed(const Duration(milliseconds: 500), () {
      if (mounted) {
        setState(() {
          _messages.add({
            'sender': 'Echo_abc123',
            'content': 'Got your message!',
            'isOwn': 'false',
          });
        });
        _scrollToBottom();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 600;

    return Scaffold(
      appBar: AppBar(
        title: const Text('HUSH'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
        elevation: 0,
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Messages list
            Expanded(
              child: _messages.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: const [
                          Icon(
                            Icons.chat_bubble_outline,
                            size: 48,
                            color: Color(0xFF6E6E73),
                          ),
                          SizedBox(height: 16),
                          Text(
                            'Start the conversation',
                            style: TextStyle(
                              color: Color(0xFF9A9A9C),
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    )
                  : ListView.builder(
                      controller: _scrollController,
                      padding: EdgeInsets.all(isMobile ? 12.0 : 16.0),
                      itemCount: _messages.length,
                      itemBuilder: (context, index) {
                        final msg = _messages[index];
                        final isOwn = msg['isOwn'] == 'true';

                        return Align(
                          alignment: isOwn
                              ? Alignment.centerRight
                              : Alignment.centerLeft,
                          child: Container(
                            margin: const EdgeInsets.only(bottom: 8),
                            constraints: BoxConstraints(
                              maxWidth:
                                  MediaQuery.of(context).size.width * 0.75,
                            ),
                            decoration: BoxDecoration(
                              color: isOwn
                                  ? const Color(0xFF6E6E73)
                                  : const Color(0xFF1F1F22),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                            child: Column(
                              crossAxisAlignment: isOwn
                                  ? CrossAxisAlignment.end
                                  : CrossAxisAlignment.start,
                              children: [
                                Text(
                                  msg['sender']!,
                                  style: const TextStyle(
                                    fontSize: 11,
                                    color: Color(0xFF9A9A9C),
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  msg['content']!,
                                  style: const TextStyle(
                                    fontSize: 14,
                                    color: Color(0xFFEDEDED),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),

            // Typing indicator (if applicable)
            if (_isTyping)
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Text(
                  'Someone is typing...',
                  style: TextStyle(
                    fontSize: 12,
                    color: Color(0xFF9A9A9C),
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ),

            // Message input
            Container(
              padding: EdgeInsets.all(isMobile ? 12.0 : 16.0),
              decoration: const BoxDecoration(
                border: Border(
                  top: BorderSide(color: Color(0xFF1F1F22)),
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _messageController,
                      decoration: InputDecoration(
                        hintText: 'Message',
                        border: InputBorder.none,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                        suffix: _messageController.text.isNotEmpty
                            ? SizedBox(
                                width: 20,
                                height: 20,
                                child: IconButton(
                                  padding: EdgeInsets.zero,
                                  icon: const Icon(Icons.clear, size: 16),
                                  onPressed: _messageController.clear,
                                ),
                              )
                            : null,
                      ),
                      maxLines: null,
                      onChanged: (value) {
                        setState(() {});
                      },
                    ),
                  ),
                  IconButton(
                    onPressed:
                        _messageController.text.isEmpty ? null : _sendMessage,
                    icon: const Icon(Icons.send),
                    color: _messageController.text.isEmpty
                        ? const Color(0xFF6E6E73)
                        : const Color(0xFF6E6E73),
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
