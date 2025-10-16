import 'package:flutter/material.dart';
import '../models/message_model.dart';
import '../utils/constants.dart';
import '../utils/date_utils.dart';

/// A message bubble widget with sender styling for chat conversations
class MessageBubble extends StatelessWidget {
  final MessageModel message;
  final bool isCurrentUser;
  final String? senderName;
  final bool showTimestamp;
  final bool showSenderName;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  const MessageBubble({
    super.key,
    required this.message,
    required this.isCurrentUser,
    this.senderName,
    this.showTimestamp = true,
    this.showSenderName = false,
    this.onTap,
    this.onLongPress,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      onLongPress: onLongPress,
      child: Container(
        margin: EdgeInsets.only(
          left: isCurrentUser ? 50 : AppConstants.paddingM,
          right: isCurrentUser ? AppConstants.paddingM : 50,
          bottom: AppConstants.paddingS,
        ),
        child: Column(
          crossAxisAlignment: isCurrentUser 
              ? CrossAxisAlignment.end 
              : CrossAxisAlignment.start,
          children: [
            if (showSenderName && !isCurrentUser && senderName != null) ...[
              Padding(
                padding: const EdgeInsets.only(
                  left: AppConstants.paddingS,
                  bottom: AppConstants.paddingXS,
                ),
                child: Text(
                  senderName!,
                  style: AppConstants.caption.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
            _buildMessageBubble(),
            if (showTimestamp) ...[
              const SizedBox(height: AppConstants.paddingXS),
              _buildTimestamp(),
            ],
          ],
        ),
      ),
    );
  }

  /// Builds the main message bubble
  Widget _buildMessageBubble() {
    return Container(
      constraints: const BoxConstraints(
        maxWidth: 280,
        minWidth: 60,
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: AppConstants.paddingM,
        vertical: AppConstants.paddingS,
      ),
      decoration: BoxDecoration(
        color: isCurrentUser 
            ? AppConstants.sentMessageColor 
            : AppConstants.receivedMessageColor,
        borderRadius: BorderRadius.only(
          topLeft: const Radius.circular(AppConstants.radiusM),
          topRight: const Radius.circular(AppConstants.radiusM),
          bottomLeft: Radius.circular(
            isCurrentUser ? AppConstants.radiusM : AppConstants.paddingXS,
          ),
          bottomRight: Radius.circular(
            isCurrentUser ? AppConstants.paddingXS : AppConstants.radiusM,
          ),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Text(
        message.text,
        style: AppConstants.bodyMedium.copyWith(
          color: isCurrentUser 
              ? Colors.white 
              : AppConstants.primaryTextColor,
        ),
      ),
    );
  }

  /// Builds the timestamp below the message
  Widget _buildTimestamp() {
    return Padding(
      padding: EdgeInsets.only(
        left: isCurrentUser ? 0 : AppConstants.paddingS,
        right: isCurrentUser ? AppConstants.paddingS : 0,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            AppDateUtils.formatMessageTime(message.timestamp),
            style: AppConstants.caption,
          ),
          if (isCurrentUser) ...[
            const SizedBox(width: AppConstants.paddingXS),
            Icon(
              message.isRead ? Icons.done_all : Icons.done,
              size: 12,
              color: message.isRead 
                  ? AppConstants.primaryPurple 
                  : AppConstants.lightTextColor,
            ),
          ],
        ],
      ),
    );
  }
}

/// A system message bubble for displaying system notifications in chat
class SystemMessageBubble extends StatelessWidget {
  final String message;
  final DateTime timestamp;

  const SystemMessageBubble({
    super.key,
    required this.message,
    required this.timestamp,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(
        horizontal: AppConstants.paddingL,
        vertical: AppConstants.paddingS,
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppConstants.paddingM,
              vertical: AppConstants.paddingS,
            ),
            decoration: BoxDecoration(
              color: AppConstants.surfaceColor,
              borderRadius: BorderRadius.circular(AppConstants.radiusM),
            ),
            child: Text(
              message,
              style: AppConstants.bodySmall.copyWith(
                color: AppConstants.secondaryTextColor,
                fontStyle: FontStyle.italic,
              ),
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(height: AppConstants.paddingXS),
          Text(
            AppDateUtils.formatMessageTime(timestamp),
            style: AppConstants.caption,
          ),
        ],
      ),
    );
  }
}

/// A typing indicator bubble to show when someone is typing
class TypingIndicatorBubble extends StatefulWidget {
  final String? senderName;

  const TypingIndicatorBubble({
    super.key,
    this.senderName,
  });

  @override
  State<TypingIndicatorBubble> createState() => _TypingIndicatorBubbleState();
}

class _TypingIndicatorBubbleState extends State<TypingIndicatorBubble>
    with TickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );
    _animation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    ));
    _animationController.repeat();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(
        left: AppConstants.paddingM,
        right: 50,
        bottom: AppConstants.paddingS,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (widget.senderName != null) ...[
            Padding(
              padding: const EdgeInsets.only(
                left: AppConstants.paddingS,
                bottom: AppConstants.paddingXS,
              ),
              child: Text(
                '${widget.senderName} is typing...',
                style: AppConstants.caption.copyWith(
                  fontWeight: FontWeight.w500,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ),
          ],
          Container(
            constraints: const BoxConstraints(
              maxWidth: 280,
              minWidth: 60,
            ),
            padding: const EdgeInsets.symmetric(
              horizontal: AppConstants.paddingM,
              vertical: AppConstants.paddingM,
            ),
            decoration: BoxDecoration(
              color: AppConstants.receivedMessageColor,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(AppConstants.radiusM),
                topRight: Radius.circular(AppConstants.radiusM),
                bottomLeft: Radius.circular(AppConstants.paddingXS),
                bottomRight: Radius.circular(AppConstants.radiusM),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: AnimatedBuilder(
              animation: _animation,
              builder: (context, child) {
                return Row(
                  mainAxisSize: MainAxisSize.min,
                  children: List.generate(3, (index) {
                    final delay = index * 0.2;
                    final animationValue = (_animation.value - delay).clamp(0.0, 1.0);
                    final opacity = (animationValue * 2).clamp(0.0, 1.0);
                    
                    return Container(
                      margin: EdgeInsets.only(
                        right: index < 2 ? AppConstants.paddingXS : 0,
                      ),
                      child: Opacity(
                        opacity: opacity,
                        child: Container(
                          width: 6,
                          height: 6,
                          decoration: const BoxDecoration(
                            color: AppConstants.lightTextColor,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                    );
                  }),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}