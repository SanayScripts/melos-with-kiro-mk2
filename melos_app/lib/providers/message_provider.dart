import 'package:flutter/foundation.dart';
import '../models/models.dart';
import '../services/database_service.dart';
import '../services/auth_service.dart';
import '../utils/constants.dart';

/// Provider for managing messaging state and operations
class MessageProvider extends ChangeNotifier {
  final DatabaseService _databaseService = DatabaseService();
  final AuthService _authService = AuthService();

  // State variables
  List<ConversationModel> _conversations = [];
  List<MessageModel> _currentMessages = [];
  ConversationModel? _currentConversation;
  bool _isLoading = false;
  bool _isConnected = true;
  String? _error;
  String? _currentUserId;

  // Getters
  List<ConversationModel> get conversations => _conversations;
  List<MessageModel> get currentMessages => _currentMessages;
  ConversationModel? get currentConversation => _currentConversation;
  bool get isLoading => _isLoading;
  bool get isConnected => _isConnected;
  String? get error => _error;
  String? get currentUserId => _currentUserId;

  /// Initialize the provider and load conversations
  Future<void> initialize() async {
    try {
      _setLoading(true);
      _currentUserId = _authService.currentUser?.uid;
      
      if (_currentUserId != null) {
        await loadConversations();
      }
    } catch (e) {
      _setError('Failed to initialize messaging: $e');
    } finally {
      _setLoading(false);
    }
  }

  /// Load conversations for the current user
  Future<void> loadConversations() async {
    if (_currentUserId == null) return;

    try {
      _setError(null);
      
      // Listen to conversations stream
      _databaseService.getConversations(_currentUserId!).listen(
        (conversations) {
          _conversations = conversations;
          notifyListeners();
        },
        onError: (error) {
          _setError('Failed to load conversations: $error');
        },
      );
    } catch (e) {
      _setError('Failed to load conversations: $e');
    }
  }

  /// Create or get existing conversation with another user
  Future<String?> createOrGetConversation(String otherUserId) async {
    if (_currentUserId == null) return null;

    try {
      _setLoading(true);
      _setError(null);

      final conversationId = await _databaseService.createConversation(
        _currentUserId!,
        otherUserId,
      );

      return conversationId;
    } catch (e) {
      _setError('Failed to create conversation: $e');
      return null;
    } finally {
      _setLoading(false);
    }
  }

  /// Load messages for a specific conversation
  Future<void> loadMessages(String conversationId) async {
    try {
      _setLoading(true);
      _setError(null);

      // Get conversation details
      final conversation = await _databaseService.getConversation(conversationId);
      _currentConversation = conversation;

      // Listen to messages stream
      _databaseService.getMessages(conversationId).listen(
        (messages) {
          _currentMessages = messages.reversed.toList(); // Reverse for chat display
          notifyListeners();
        },
        onError: (error) {
          _setError('Failed to load messages: $error');
        },
      );

      // Mark messages as read
      if (_currentUserId != null) {
        await _databaseService.markMessagesAsRead(conversationId, _currentUserId!);
      }
    } catch (e) {
      _setError('Failed to load messages: $e');
    } finally {
      _setLoading(false);
    }
  }

  /// Send a message in the current conversation
  Future<bool> sendMessage(String conversationId, String text) async {
    if (_currentUserId == null || text.trim().isEmpty) return false;

    try {
      _setError(null);

      // Validate message length
      final trimmedText = text.trim();
      if (trimmedText.length > AppConstants.maxMessageLength) {
        _setError('Message is too long (max ${AppConstants.maxMessageLength} characters)');
        return false;
      }

      if (trimmedText.isEmpty) {
        _setError('Message cannot be empty');
        return false;
      }

      final message = MessageModel(
        id: '', // Will be set by Firestore
        conversationId: conversationId,
        senderId: _currentUserId!,
        text: trimmedText,
        timestamp: DateTime.now(),
        isRead: false,
      );

      // Validate message model
      if (!message.isValid()) {
        _setError('Invalid message data');
        return false;
      }

      await _databaseService.sendMessage(conversationId, message);
      return true;
    } catch (e) {
      _setError('Failed to send message: $e');
      return false;
    }
  }

  /// Mark messages as read for a conversation
  Future<void> markMessagesAsRead(String conversationId) async {
    if (_currentUserId == null) return;

    try {
      await _databaseService.markMessagesAsRead(conversationId, _currentUserId!);
    } catch (e) {
      _setError('Failed to mark messages as read: $e');
    }
  }

  /// Get the other participant in a conversation
  UserModel? getOtherParticipant(ConversationModel conversation) {
    // This would need to be implemented with user caching or fetching
    // For now, we'll use the participant names from the conversation
    return null;
  }

  /// Clear current conversation and messages
  void clearCurrentConversation() {
    _currentConversation = null;
    _currentMessages = [];
    notifyListeners();
  }

  /// Refresh conversations
  Future<void> refreshConversations() async {
    await loadConversations();
  }

  /// Get unread message count for a conversation
  int getUnreadCount(ConversationModel conversation) {
    if (_currentUserId == null) return 0;
    return conversation.hasUnreadMessages(_currentUserId!) ? 1 : 0;
  }

  /// Get total unread messages count
  int get totalUnreadCount {
    if (_currentUserId == null) return 0;
    return _conversations.where((conv) => conv.hasUnreadMessages(_currentUserId!)).length;
  }

  /// Validate message text and return validation result
  Map<String, dynamic> validateMessageText(String text) {
    final trimmedText = text.trim();
    final isValid = trimmedText.isNotEmpty && trimmedText.length <= AppConstants.maxMessageLength;
    final characterCount = trimmedText.length;
    final remainingCharacters = AppConstants.maxMessageLength - characterCount;
    
    String? errorMessage;
    if (trimmedText.isEmpty) {
      errorMessage = 'Message cannot be empty';
    } else if (trimmedText.length > AppConstants.maxMessageLength) {
      errorMessage = 'Message is too long';
    }

    return {
      'isValid': isValid,
      'characterCount': characterCount,
      'remainingCharacters': remainingCharacters,
      'errorMessage': errorMessage,
    };
  }

  /// Retry sending a message with exponential backoff
  Future<bool> retrySendMessage(String conversationId, String text, {int maxRetries = 3}) async {
    for (int attempt = 0; attempt < maxRetries; attempt++) {
      final success = await sendMessage(conversationId, text);
      if (success) return true;
      
      // Wait before retrying (exponential backoff)
      if (attempt < maxRetries - 1) {
        await Future.delayed(Duration(seconds: (attempt + 1) * 2));
      }
    }
    return false;
  }

  /// Check if user has any conversations
  bool get hasConversations => _conversations.isNotEmpty;

  /// Get conversation by ID from loaded conversations
  ConversationModel? getConversationById(String conversationId) {
    try {
      return _conversations.firstWhere((conv) => conv.id == conversationId);
    } catch (e) {
      return null;
    }
  }

  // Private helper methods
  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void _setError(String? error) {
    _error = error;
    notifyListeners();
  }

  // Methods for integration testing and state management
  
  /// Add a conversation (for testing)
  void addConversation(ConversationModel conversation) {
    _conversations.add(conversation);
    notifyListeners();
  }

  /// Add a message to a conversation (for testing)
  void addMessage(String conversationId, MessageModel message) {
    if (_currentConversation?.id == conversationId) {
      _currentMessages.add(message);
      notifyListeners();
    }
  }

  /// Get messages for a conversation (for testing)
  List<MessageModel> getMessages(String conversationId) {
    if (_currentConversation?.id == conversationId) {
      return List.from(_currentMessages);
    }
    return [];
  }

  /// Mark a message as read (for testing)
  void markMessageAsRead(String conversationId, String messageId) {
    if (_currentConversation?.id == conversationId) {
      final messageIndex = _currentMessages.indexWhere((m) => m.id == messageId);
      if (messageIndex != -1) {
        _currentMessages[messageIndex] = _currentMessages[messageIndex].copyWith(isRead: true);
        notifyListeners();
      }
    }
  }

  /// Check if provider has active listeners
  bool get hasActiveListeners => hasListeners;

  /// Start listeners (for state management integration)
  void startListeners(String userId) {
    _currentUserId = userId;
    // In a real implementation, this would start Firestore listeners
  }

  /// Pause listeners (for state management integration)
  void pauseListeners() {
    // In a real implementation, this would pause Firestore listeners
  }

  /// Refresh listeners (for state management integration)
  void refreshListeners() {
    // In a real implementation, this would refresh Firestore listeners
  }

  /// Cleanup resources (for state management integration)
  void cleanup() {
    _conversations.clear();
    _currentMessages.clear();
    _currentConversation = null;
    _error = null;
    notifyListeners();
  }

  /// Reset provider state (for state management integration)
  Future<void> reset() async {
    cleanup();
  }

  /// Set error state (for testing)
  void setError(String error) {
    _setError(error);
  }

  /// Clear error state (for testing)
  void clearError() {
    _setError(null);
  }

  /// Check if provider has error
  bool get hasError => _error != null;

  /// Get error message
  String? get errorMessage => _error;

  /// Check if provider is initialized
  bool get isInitialized => _currentUserId != null;

  @override
  void dispose() {
    super.dispose();
  }
}