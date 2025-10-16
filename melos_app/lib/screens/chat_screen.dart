import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/message_provider.dart';
import '../providers/auth_provider.dart';
import '../models/models.dart';
import '../widgets/message_bubble.dart';
import '../widgets/loading_widgets.dart';
import '../widgets/error_widgets.dart';
import '../utils/constants.dart';

/// Screen for displaying and sending messages in a conversation
class ChatScreen extends StatefulWidget {
  final String conversationId;
  final String otherParticipantName;

  const ChatScreen({
    super.key,
    required this.conversationId,
    required this.otherParticipantName,
  });

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  late MessageProvider _messageProvider;
  late AuthProvider _authProvider;
  late TextEditingController _messageController;
  late ScrollController _scrollController;
  late FocusNode _messageFocusNode;

  bool _isComposing = false;
  bool _isSending = false;
  String _currentUserId = '';
  int _characterCount = 0;

  @override
  void initState() {
    super.initState();
    _messageController = TextEditingController();
    _scrollController = ScrollController();
    _messageFocusNode = FocusNode();
    
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _messageProvider = context.read<MessageProvider>();
      _authProvider = context.read<AuthProvider>();
      _currentUserId = _authProvider.currentUser?.uid ?? '';
      _messageProvider.loadMessages(widget.conversationId);
    });

    _messageController.addListener(_onMessageChanged);
  }

  @override
  void dispose() {
    _messageController.removeListener(_onMessageChanged);
    _messageController.dispose();
    _scrollController.dispose();
    _messageFocusNode.dispose();
    _messageProvider.clearCurrentConversation();
    super.dispose();
  }

  void _onMessageChanged() {
    final text = _messageController.text;
    final isComposing = text.trim().isNotEmpty;
    final characterCount = text.length;
    
    if (isComposing != _isComposing || characterCount != _characterCount) {
      setState(() {
        _isComposing = isComposing;
        _characterCount = characterCount;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppConstants.backgroundColor,
      appBar: _buildAppBar(),
      body: Column(
        children: [
          Expanded(
            child: Consumer<MessageProvider>(
              builder: (context, messageProvider, child) {
                if (messageProvider.isLoading && messageProvider.currentMessages.isEmpty) {
                  return const LoadingWidget(message: 'Loading messages...');
                }

                if (messageProvider.error != null) {
                  return AppErrorWidget(
                    title: 'Error',
                    message: messageProvider.error!,
                    onRetry: () => messageProvider.loadMessages(widget.conversationId),
                  );
                }

                return _buildMessagesList(messageProvider.currentMessages);
              },
            ),
          ),
          _buildMessageInput(),
        ],
      ),
    );
  }

  /// Build the app bar
  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      leading: IconButton(
        icon: const Icon(
          Icons.arrow_back,
          color: AppConstants.primaryTextColor,
        ),
        onPressed: () => Navigator.of(context).pop(),
      ),
      title: Row(
        children: [
          _buildProfileImage(),
          const SizedBox(width: AppConstants.paddingM),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.otherParticipantName,
                  style: AppConstants.bodyLarge.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
                const Text(
                  'Active now', // Could be enhanced with real presence
                  style: AppConstants.caption,
                ),
              ],
            ),
          ),
        ],
      ),
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(1),
        child: Container(
          height: 1,
          color: AppConstants.borderColor,
        ),
      ),
    );
  }

  /// Build profile image for the other participant
  Widget _buildProfileImage() {
    return Container(
      width: AppConstants.profileImageS,
      height: AppConstants.profileImageS,
      decoration: BoxDecoration(
        color: AppConstants.primaryPurple.withOpacity(0.1),
        shape: BoxShape.circle,
        border: Border.all(
          color: AppConstants.primaryPurple.withOpacity(0.2),
          width: 1,
        ),
      ),
      child: Center(
        child: Text(
          widget.otherParticipantName.isNotEmpty 
              ? widget.otherParticipantName[0].toUpperCase() 
              : '?',
          style: AppConstants.bodyMedium.copyWith(
            color: AppConstants.primaryPurple,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  /// Build the messages list
  Widget _buildMessagesList(List<MessageModel> messages) {
    if (messages.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.chat_bubble_outline,
              size: AppConstants.iconXL,
              color: AppConstants.lightTextColor,
            ),
            const SizedBox(height: AppConstants.paddingM),
            Text(
              'Start the conversation',
              style: AppConstants.headingSmall.copyWith(
                color: AppConstants.secondaryTextColor,
              ),
            ),
            const SizedBox(height: AppConstants.paddingS),
            Text(
              'Send a message to ${widget.otherParticipantName}',
              style: AppConstants.bodyMedium.copyWith(
                color: AppConstants.lightTextColor,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      controller: _scrollController,
      reverse: true, // Show newest messages at bottom
      padding: const EdgeInsets.symmetric(vertical: AppConstants.paddingM),
      itemCount: messages.length,
      itemBuilder: (context, index) {
        final message = messages[index];
        final isCurrentUser = message.senderId == _currentUserId;
        
        // Check if we should show timestamp (first message or significant time gap)
        final showTimestamp = index == messages.length - 1 || 
            _shouldShowTimestamp(message, messages[index + 1]);

        return MessageBubble(
          message: message,
          isCurrentUser: isCurrentUser,
          showTimestamp: showTimestamp,
        );
      },
    );
  }

  /// Build the message input area
  Widget _buildMessageInput() {
    final isOverLimit = _characterCount > AppConstants.maxMessageLength;
    final remainingChars = AppConstants.maxMessageLength - _characterCount;
    
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(
          top: BorderSide(
            color: AppConstants.borderColor,
            width: 1,
          ),
        ),
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppConstants.paddingM),
          child: Column(
            children: [
              // Character count indicator (show when approaching limit)
              if (_characterCount > AppConstants.maxMessageLength * 0.8) ...[
                Padding(
                  padding: const EdgeInsets.only(bottom: AppConstants.paddingS),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Text(
                        '$remainingChars characters remaining',
                        style: AppConstants.caption.copyWith(
                          color: isOverLimit 
                              ? AppConstants.errorColor 
                              : AppConstants.lightTextColor,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              
              // Message input row
              Row(
                children: [
                  Expanded(
                    child: Container(
                      constraints: const BoxConstraints(
                        maxHeight: 120, // Allow for multiple lines
                      ),
                      decoration: BoxDecoration(
                        color: AppConstants.surfaceColor,
                        borderRadius: BorderRadius.circular(AppConstants.radiusL),
                        border: Border.all(
                          color: isOverLimit 
                              ? AppConstants.errorColor 
                              : AppConstants.borderColor,
                          width: 1,
                        ),
                      ),
                      child: TextField(
                        controller: _messageController,
                        focusNode: _messageFocusNode,
                        maxLines: null,
                        textCapitalization: TextCapitalization.sentences,
                        enabled: !_isSending,
                        decoration: const InputDecoration(
                          hintText: 'Type a message...',
                          hintStyle: AppConstants.bodyMedium,
                          border: InputBorder.none,
                          contentPadding: EdgeInsets.symmetric(
                            horizontal: AppConstants.paddingM,
                            vertical: AppConstants.paddingS,
                          ),
                        ),
                        style: AppConstants.bodyMedium,
                      ),
                    ),
                  ),
                  const SizedBox(width: AppConstants.paddingS),
                  _buildSendButton(),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Build the send button
  Widget _buildSendButton() {
    final canSend = _isComposing && 
                   !_isSending && 
                   _characterCount <= AppConstants.maxMessageLength;
    
    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        color: canSend 
            ? AppConstants.primaryPurple 
            : AppConstants.lightTextColor,
        shape: BoxShape.circle,
      ),
      child: _isSending
          ? const Padding(
              padding: EdgeInsets.all(12),
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: Colors.white,
              ),
            )
          : IconButton(
              onPressed: canSend ? _sendMessage : null,
              icon: const Icon(
                Icons.send,
                color: Colors.white,
                size: AppConstants.iconM,
              ),
            ),
    );
  }

  /// Send a message
  Future<void> _sendMessage() async {
    final text = _messageController.text.trim();
    if (text.isEmpty || _isSending) return;

    // Validate message
    final validation = _messageProvider.validateMessageText(text);
    if (!validation['isValid']) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(validation['errorMessage'] ?? 'Invalid message'),
          backgroundColor: AppConstants.errorColor,
        ),
      );
      return;
    }

    setState(() {
      _isSending = true;
    });

    // Clear the input immediately for better UX
    _messageController.clear();
    setState(() {
      _isComposing = false;
      _characterCount = 0;
    });

    // Scroll to bottom to show the new message
    _scrollToBottom();

    final success = await _messageProvider.sendMessage(widget.conversationId, text);
    
    setState(() {
      _isSending = false;
    });
    
    if (!success && mounted) {
      // Show error and restore message if sending failed
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_messageProvider.error ?? 'Failed to send message'),
          backgroundColor: AppConstants.errorColor,
          action: SnackBarAction(
            label: 'Retry',
            textColor: Colors.white,
            onPressed: () {
              _messageController.text = text;
              setState(() {
                _isComposing = true;
                _characterCount = text.length;
              });
            },
          ),
        ),
      );
    }
  }

  /// Scroll to the bottom of the messages list
  void _scrollToBottom() {
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        0,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  /// Determine if timestamp should be shown between messages
  bool _shouldShowTimestamp(MessageModel current, MessageModel previous) {
    final timeDifference = previous.timestamp.difference(current.timestamp);
    return timeDifference.inMinutes > 5; // Show timestamp if more than 5 minutes apart
  }
}