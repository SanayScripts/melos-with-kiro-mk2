import 'package:flutter/foundation.dart';
import '../models/community_model.dart';
import '../models/post_model.dart';
import '../models/user_model.dart';
import '../services/database_service.dart';
import '../services/sample_data_service.dart';

/// Provider for managing community state and operations
class CommunityProvider extends ChangeNotifier {
  final DatabaseService _databaseService = DatabaseService();

  // State variables
  List<CommunityModel> _communities = [];
  List<CommunityModel> _userCommunities = [];
  List<PostModel> _currentCommunityPosts = [];
  List<UserModel> _currentCommunityMembers = [];
  Map<String, List<PostModel>> _communityPosts = {};
  CommunityModel? _currentCommunity;
  bool _isLoading = false;
  bool _isLoadingPosts = false;
  bool _isLoadingMembers = false;
  String? _error;
  String _searchQuery = '';

  // Getters
  List<CommunityModel> get communities => _communities;
  List<CommunityModel> get userCommunities => _userCommunities;
  List<PostModel> get currentCommunityPosts => _currentCommunityPosts;
  List<UserModel> get currentCommunityMembers => _currentCommunityMembers;
  CommunityModel? get currentCommunity => _currentCommunity;
  bool get isLoading => _isLoading;
  bool get isLoadingPosts => _isLoadingPosts;
  bool get isLoadingMembers => _isLoadingMembers;
  String? get error => _error;
  String get searchQuery => _searchQuery;

  // Filtered communities based on search query
  List<CommunityModel> get filteredCommunities {
    if (_searchQuery.isEmpty) {
      return _communities;
    }
    return _communities.where((community) {
      final nameMatch = community.name.toLowerCase().contains(_searchQuery.toLowerCase());
      final genreMatch = community.genres.any(
        (genre) => genre.toLowerCase().contains(_searchQuery.toLowerCase())
      );
      return nameMatch || genreMatch;
    }).toList();
  }

  /// Load all communities
  Future<void> loadCommunities() async {
    _setLoading(true);
    _clearError();

    try {
      _communities = await _databaseService.getCommunities();
      notifyListeners();
    } catch (e) {
      _setError('Failed to load communities: $e');
    } finally {
      _setLoading(false);
    }
  }

  /// Load user's communities
  Future<void> loadUserCommunities(String userId) async {
    try {
      _userCommunities = await _databaseService.getUserCommunities(userId);
      notifyListeners();
    } catch (e) {
      _setError('Failed to load user communities: $e');
    }
  }

  /// Search communities
  Future<void> searchCommunities(String query) async {
    _searchQuery = query;
    
    if (query.isEmpty) {
      notifyListeners();
      return;
    }

    _setLoading(true);
    _clearError();

    try {
      _communities = await _databaseService.searchCommunities(query);
      notifyListeners();
    } catch (e) {
      _setError('Failed to search communities: $e');
    } finally {
      _setLoading(false);
    }
  }

  /// Clear search and reload all communities
  Future<void> clearSearch() async {
    _searchQuery = '';
    await loadCommunities();
  }

  /// Create a new community
  Future<bool> createCommunity(CommunityModel community) async {
    _setLoading(true);
    _clearError();

    try {
      final communityId = await _databaseService.createCommunity(community);
      
      // Add the new community to the list with the generated ID
      final newCommunity = community.copyWith(id: communityId);
      _communities.insert(0, newCommunity);
      _userCommunities.insert(0, newCommunity);
      
      notifyListeners();
      return true;
    } catch (e) {
      _setError('Failed to create community: $e');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /// Join a community
  Future<bool> joinCommunity(String communityId, String userId) async {
    _clearError();

    try {
      await _databaseService.joinCommunity(communityId, userId);
      
      // Update local state
      final communityIndex = _communities.indexWhere((c) => c.id == communityId);
      if (communityIndex != -1) {
        final community = _communities[communityIndex];
        final updatedCommunity = community.copyWith(
          memberIds: [...community.memberIds, userId],
          memberCount: community.memberCount + 1,
        );
        _communities[communityIndex] = updatedCommunity;
        _userCommunities.add(updatedCommunity);
        
        // Update current community if it's the same
        if (_currentCommunity?.id == communityId) {
          _currentCommunity = updatedCommunity;
        }
      }
      
      notifyListeners();
      return true;
    } catch (e) {
      _setError('Failed to join community: $e');
      return false;
    }
  }

  /// Leave a community
  Future<bool> leaveCommunity(String communityId, String userId) async {
    _clearError();

    try {
      await _databaseService.leaveCommunity(communityId, userId);
      
      // Update local state
      final communityIndex = _communities.indexWhere((c) => c.id == communityId);
      if (communityIndex != -1) {
        final community = _communities[communityIndex];
        final updatedMemberIds = community.memberIds.where((id) => id != userId).toList();
        final updatedCommunity = community.copyWith(
          memberIds: updatedMemberIds,
          memberCount: community.memberCount - 1,
        );
        _communities[communityIndex] = updatedCommunity;
        _userCommunities.removeWhere((c) => c.id == communityId);
        
        // Update current community if it's the same
        if (_currentCommunity?.id == communityId) {
          _currentCommunity = updatedCommunity;
        }
      }
      
      notifyListeners();
      return true;
    } catch (e) {
      _setError('Failed to leave community: $e');
      return false;
    }
  }

  /// Set current community and load its details
  Future<void> setCurrentCommunity(String communityId) async {
    _clearError();

    try {
      _currentCommunity = await _databaseService.getCommunity(communityId);
      notifyListeners();
    } catch (e) {
      _setError('Failed to load community details: $e');
    }
  }

  /// Load community posts with real-time updates
  void loadCommunityPosts(String communityId) {
    _isLoadingPosts = true;
    _currentCommunityPosts.clear();
    notifyListeners();

    _databaseService.getCommunityPosts(communityId).listen(
      (posts) {
        _currentCommunityPosts = posts;
        _isLoadingPosts = false;
        notifyListeners();
      },
      onError: (error) {
        _setError('Failed to load posts: $error');
        _isLoadingPosts = false;
      },
    );
  }

  /// Load community members
  Future<void> loadCommunityMembers(List<String> memberIds) async {
    _isLoadingMembers = true;
    _currentCommunityMembers.clear();
    notifyListeners();

    try {
      final List<UserModel> members = [];
      for (final memberId in memberIds) {
        final user = await _databaseService.getUser(memberId);
        if (user != null) {
          members.add(user);
        }
      }
      _currentCommunityMembers = members;
    } catch (e) {
      _setError('Failed to load community members: $e');
    } finally {
      _isLoadingMembers = false;
      notifyListeners();
    }
  }

  /// Create a post in the current community
  Future<bool> createPost(String communityId, PostModel post) async {
    _clearError();

    try {
      await _databaseService.createCommunityPost(communityId, post);
      // Post will be automatically added via the real-time stream
      return true;
    } catch (e) {
      _setError('Failed to create post: $e');
      return false;
    }
  }

  /// Check if user is member of a community
  bool isUserMember(String communityId, String userId) {
    final community = _communities.firstWhere(
      (c) => c.id == communityId,
      orElse: () => _currentCommunity ?? CommunityModel(
        id: '',
        name: '',
        description: '',
        genres: [],
        city: '',
        creatorId: '',
        memberIds: [],
        memberCount: 0,
        createdAt: DateTime.now(),
      ),
    );
    return community.memberIds.contains(userId);
  }

  /// Clear current community data
  void clearCurrentCommunity() {
    _currentCommunity = null;
    _currentCommunityPosts.clear();
    _currentCommunityMembers.clear();
    notifyListeners();
  }

  /// Refresh communities data
  Future<void> refresh() async {
    await loadCommunities();
  }

  // Private helper methods
  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void _setError(String error) {
    _error = error;
    notifyListeners();
  }

  void _clearError() {
    _error = null;
  }

  // Methods for integration testing and state management
  
  /// Add a community (for testing)
  void addCommunity(CommunityModel community) {
    _communities.add(community);
    notifyListeners();
  }

  /// Add a post to a community (for testing)
  void addPost(String communityId, PostModel post) {
    if (!_communityPosts.containsKey(communityId)) {
      _communityPosts[communityId] = [];
    }
    _communityPosts[communityId]!.insert(0, post); // Insert at beginning for newest first
    notifyListeners();
  }

  /// Get posts for a community (for testing)
  List<PostModel> getPosts(String communityId) {
    return List.from(_communityPosts[communityId] ?? []);
  }

  /// Add member to community (for testing)
  void addMemberToCommunity(String communityId, String userId) {
    final communityIndex = _communities.indexWhere((c) => c.id == communityId);
    if (communityIndex != -1) {
      final community = _communities[communityIndex];
      final updatedMemberIds = List<String>.from(community.memberIds)..add(userId);
      _communities[communityIndex] = community.copyWith(
        memberIds: updatedMemberIds,
        memberCount: updatedMemberIds.length,
      );
      notifyListeners();
    }
  }

  /// Check if provider has active listeners
  bool get hasActiveListeners => hasListeners;

  /// Start listeners (for state management integration)
  void startListeners() {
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

  /// Initialize provider (for state management integration)
  void initialize() {
    // In a real implementation, this would initialize Firestore listeners
  }

  /// Cleanup resources (for state management integration)
  void cleanup() {
    _communities.clear();
    _communityPosts.clear();
    _error = null;
    notifyListeners();
  }

  /// Reset provider state (for state management integration)
  Future<void> reset() async {
    cleanup();
  }

  /// Set error state (for testing)
  void setError(String error) {
    _error = error;
    notifyListeners();
  }

  /// Clear error state (for testing)
  void clearError() {
    _clearError();
    notifyListeners();
  }

  /// Check if provider has error
  bool get hasError => _error != null;

  /// Get error message
  String? get errorMessage => _error;

  /// Check if provider is initialized
  bool get isInitialized => true; // Always initialized for now

  @override
  void dispose() {
    super.dispose();
  }
}