import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/message_provider.dart';
import '../providers/auth_provider.dart';
import '../models/models.dart';
import '../widgets/empty_state_widgets.dart';
import '../widgets/loading_widgets.dart';
import '../widgets/error_widgets.dart';
import '../utils/constants.dart';
import '../utils/date_utils.dart';
import 'chat_screen.dart';

/// Screen displaying list of conversations for the current user
class ChatListScreen extends StatefulWidget {
  const ChatListScreen({super.key});

  @override
  State<ChatListScreen> createState() => _ChatListScreenState();
}

class _ChatListScreenState extends State<ChatListScreen> {
  late MessageProvider _messageProvider;
  late AuthProvider _authProvider;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _messageProvider = context.read<MessageProvider>();
      _authProvider = context.read<AuthProvider>();
      _messageProvider.initialize();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppConstants.backgroundColor,
      appBar: _buildAppBar(),
      body: Consumer<MessageProvider>(
        builder: (context, messageProvider, child) {
          if (messageProvider.isLoading && messageProvider.conversations.isEmpty) {
            return const LoadingWidget(message: 'Loading conversations...');
          }

          if (messageProvider.error != null) {
            return AppErrorWidget(
              title: 'Error',
              message: messageProvider.error!,
              onRetry: () => messageProvider.refreshConversations(),
            );
          }

          if (messageProvider.conversations.isEmpty) {
            return EmptyStateWidget(
              icon: Icons.chat_bubble_outline,
              title: AppConstants.emptyMessagesTitle,
              message: AppConstants.emptyMessagesMessage,
              buttonText: 'Discover People',
              onAction: () {
                // Navigate back to main screen and switch to home tab
                Navigator.of(context).pop();
              },
            );
          }

          return RefreshIndicator(
            onRefresh: () => messageProvider.refreshConversations(),
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(vertical: AppConstants.paddingS),
              itemCount: messageProvider.conversations.length,
              itemBuilder: (context, index) {
                final conversation = messageProvider.conversations[index];
                return _buildConversationTile(conversation);
              },
            ),
          );
        },
      ),
    );
  }

  /// Build the app bar
  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      title: const Text(
        'Messages',
        style: AppConstants.headingMedium,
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

  /// Build a conversation tile
  Widget _buildConversationTile(ConversationModel conversation) {
    final currentUserId = _authProvider.currentUser?.uid ?? '';
    final otherParticipantName = conversation.getOtherParticipantName(currentUserId);
    final hasUnread = conversation.hasUnreadMessages(currentUserId);
    
    return Container(
      margin: const EdgeInsets.symmetric(
        horizontal: AppConstants.paddingM,
        vertical: AppConstants.paddingXS,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppConstants.radiusM),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.all(AppConstants.paddingM),
        leading: _buildProfileImage(otherParticipantName),
        title: Row(
          children: [
            Expanded(
              child: Text(
                otherParticipantName,
                style: AppConstants.bodyLarge.copyWith(
                  fontWeight: hasUnread ? FontWeight.w600 : FontWeight.normal,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            if (hasUnread) ...[
              Container(
                width: 8,
                height: 8,
                decoration: const BoxDecoration(
                  color: AppConstants.primaryPurple,
                  shape: BoxShape.circle,
                ),
              ),
            ],
          ],
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: AppConstants.paddingXS),
            Text(
              conversation.lastMessage.isEmpty 
                  ? 'No messages yet' 
                  : conversation.lastMessage,
              style: AppConstants.bodyMedium.copyWith(
                color: hasUnread 
                    ? AppConstants.primaryTextColor 
                    : AppConstants.secondaryTextColor,
                fontWeight: hasUnread ? FontWeight.w500 : FontWeight.normal,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: AppConstants.paddingXS),
            Text(
              AppDateUtils.formatConversationTime(conversation.lastMessageTime),
              style: AppConstants.caption.copyWith(
                color: hasUnread 
                    ? AppConstants.primaryPurple 
                    : AppConstants.lightTextColor,
              ),
            ),
          ],
        ),
        onTap: () => _openChat(conversation),
      ),
    );
  }

  /// Build profile image placeholder
  Widget _buildProfileImage(String name) {
    return Container(
      width: AppConstants.profileImageM,
      height: AppConstants.profileImageM,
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
          name.isNotEmpty ? name[0].toUpperCase() : '?',
          style: AppConstants.headingSmall.copyWith(
            color: AppConstants.primaryPurple,
          ),
        ),
      ),
    );
  }

  /// Open chat screen for a conversation
  void _openChat(ConversationModel conversation) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => ChatScreen(
          conversationId: conversation.id,
          otherParticipantName: conversation.getOtherParticipantName(
            _authProvider.currentUser?.uid ?? '',
          ),
        ),
      ),
    );
  }
}