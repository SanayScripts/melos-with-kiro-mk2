import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/models.dart';
import '../utils/app_utils.dart';
import '../utils/error_handler.dart';
import 'crash_reporting_service.dart';

class DatabaseService {
  static final DatabaseService _instance = DatabaseService._internal();
  factory DatabaseService() => _instance;
  DatabaseService._internal();

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Collection references
  CollectionReference get _usersCollection => _firestore.collection('users');
  CollectionReference get _musicProfilesCollection => _firestore.collection('musicProfiles');
  CollectionReference get _communitiesCollection => _firestore.collection('communities');
  CollectionReference get _conversationsCollection => _firestore.collection('conversations');

  // ========== USER OPERATIONS ==========

  /// Create a new user profile in Firestore
  Future<void> createUser(UserModel user) async {
    return await ErrorHandler.withRetryAndTimeout(
      () async {
        if (!user.isValid()) {
          throw AppException(
            type: AppExceptionType.validation,
            message: 'Invalid user data provided',
            context: 'DatabaseService.createUser',
          );
        }
        
        await _usersCollection.doc(user.id).set(user.toFirestore());
        
        CrashReportingService().recordMessage(
          'User profile created successfully',
          level: 'info',
          metadata: {'user_id': user.id},
        );
      },
      context: 'DatabaseService.createUser',
    );
  }

  /// Get a user by ID
  Future<UserModel?> getUser(String userId) async {
    return await ErrorHandler.withRetryAndTimeout(
      () async {
        if (userId.isEmpty) {
          throw AppException(
            type: AppExceptionType.validation,
            message: 'User ID cannot be empty',
            context: 'DatabaseService.getUser',
          );
        }
        
        final doc = await _usersCollection.doc(userId).get();
        if (doc.exists) {
          return UserModel.fromFirestore(doc);
        }
        return null;
      },
      context: 'DatabaseService.getUser',
    );
  }

  /// Update user profile
  Future<void> updateUser(UserModel user) async {
    return await ErrorHandler.withRetryAndTimeout(
      () async {
        if (!user.isValid()) {
          throw AppException(
            type: AppExceptionType.validation,
            message: 'Invalid user data provided',
            context: 'DatabaseService.updateUser',
          );
        }
        
        await _usersCollection.doc(user.id).update(user.toFirestore());
        
        CrashReportingService().recordMessage(
          'User profile updated successfully',
          level: 'info',
          metadata: {'user_id': user.id},
        );
      },
      context: 'DatabaseService.updateUser',
    );
  }

  /// Update user's map visibility setting
  Future<void> updateMapVisibility(String userId, bool showOnMap) async {
    return await ErrorHandler.withRetryAndTimeout(
      () async {
        if (userId.isEmpty) {
          throw AppException(
            type: AppExceptionType.validation,
            message: 'User ID cannot be empty',
            context: 'DatabaseService.updateMapVisibility',
          );
        }
        
        await _usersCollection.doc(userId).update({
          'showOnMap': showOnMap,
          'lastActive': Timestamp.now(),
        });
      },
      context: 'DatabaseService.updateMapVisibility',
    );
  }

  /// Update user's location and city
  Future<void> updateUserLocation(String userId, String city, double latitude, double longitude) async {
    return await ErrorHandler.withRetryAndTimeout(
      () async {
        if (userId.isEmpty || city.isEmpty) {
          throw AppException(
            type: AppExceptionType.validation,
            message: 'User ID and city cannot be empty',
            context: 'DatabaseService.updateUserLocation',
          );
        }
        
        await _usersCollection.doc(userId).update({
          'city': city,
          'latitude': latitude,
          'longitude': longitude,
          'lastActive': Timestamp.now(),
        });
      },
      context: 'DatabaseService.updateUserLocation',
    );
  }

  /// Get nearby users within specified radius and city
  Future<List<UserModel>> getNearbyUsers(
    String currentUserId,
    String userCity,
    double userLat, 
    double userLng, 
    {double radiusKm = 50.0, int limit = 20}
  ) async {
    return await ErrorHandler.withRetryAndTimeout(
      () async {
        if (currentUserId.isEmpty || userCity.isEmpty) {
          throw AppException(
            type: AppExceptionType.validation,
            message: 'User ID and city cannot be empty',
            context: 'DatabaseService.getNearbyUsers',
          );
        }
        
        // Get all users except current user
        final querySnapshot = await _usersCollection
            .where(FieldPath.documentId, isNotEqualTo: currentUserId)
            .get();

        final List<UserModel> nearbyUsers = [];

        for (final doc in querySnapshot.docs) {
          try {
            final user = UserModel.fromFirestore(doc);
            
            // Check if user is in range (same city or within radius)
            if (AppUtils.isUserInRange(
              userCity, userLat, userLng,
              user.city, user.latitude, user.longitude,
              radiusKm: radiusKm,
            )) {
              nearbyUsers.add(user);
            }
          } catch (e) {
            // Log but don't fail the entire operation for one bad document
            CrashReportingService().recordError(
              e,
              null,
              context: 'DatabaseService.getNearbyUsers - parsing user document',
              metadata: {'document_id': doc.id},
            );
          }
        }

        // Sort by distance (closest first) and limit results
        nearbyUsers.sort((a, b) {
          final distanceA = AppUtils.calculateDistance(userLat, userLng, a.latitude, a.longitude);
          final distanceB = AppUtils.calculateDistance(userLat, userLng, b.latitude, b.longitude);
          return distanceA.compareTo(distanceB);
        });

        return nearbyUsers.take(limit).toList();
      },
      context: 'DatabaseService.getNearbyUsers',
      timeout: const Duration(seconds: 15),
    );
  }

  /// Get all users (for map functionality)
  Future<List<UserModel>> getAllUsers() async {
    return await ErrorHandler.withRetryAndTimeout(
      () async {
        final querySnapshot = await _usersCollection.get();
        final users = <UserModel>[];
        
        for (final doc in querySnapshot.docs) {
          try {
            users.add(UserModel.fromFirestore(doc));
          } catch (e) {
            // Log but don't fail the entire operation for one bad document
            CrashReportingService().recordError(
              e,
              null,
              context: 'DatabaseService.getAllUsers - parsing user document',
              metadata: {'document_id': doc.id},
            );
          }
        }
        
        return users;
      },
      context: 'DatabaseService.getAllUsers',
      timeout: const Duration(seconds: 15),
    );
  }

  /// Get users stream for real-time updates
  Stream<List<UserModel>> getUsersStream() {
    return _usersCollection.snapshots().map((snapshot) {
      return snapshot.docs.map((doc) => UserModel.fromFirestore(doc)).toList();
    });
  }

  /// Delete user profile
  Future<void> deleteUser(String userId) async {
    return await ErrorHandler.withRetryAndTimeout(
      () async {
        if (userId.isEmpty) {
          throw AppException(
            type: AppExceptionType.validation,
            message: 'User ID cannot be empty',
            context: 'DatabaseService.deleteUser',
          );
        }
        
        await _usersCollection.doc(userId).delete();
        
        // Also delete music profile if exists
        await _musicProfilesCollection.doc(userId).delete();
        
        CrashReportingService().recordMessage(
          'User profile deleted successfully',
          level: 'info',
          metadata: {'user_id': userId},
        );
      },
      context: 'DatabaseService.deleteUser',
    );
  }

  // ========== COMMUNITY OPERATIONS ==========

  /// Create a new community
  Future<String> createCommunity(CommunityModel community) async {
    return await ErrorHandler.withRetryAndTimeout(
      () async {
        if (!community.isValid()) {
          throw AppException(
            type: AppExceptionType.validation,
            message: 'Invalid community data provided',
            context: 'DatabaseService.createCommunity',
          );
        }

        final docRef = await _communitiesCollection.add(community.toFirestore());
        
        CrashReportingService().recordMessage(
          'Community created successfully',
          level: 'info',
          metadata: {'community_id': docRef.id, 'community_name': community.name},
        );
        
        return docRef.id;
      },
      context: 'DatabaseService.createCommunity',
    );
  }

  /// Get all communities
  Future<List<CommunityModel>> getCommunities() async {
    return await ErrorHandler.withRetryAndTimeout(
      () async {
        final querySnapshot = await _communitiesCollection
            .orderBy('memberCount', descending: true)
            .get();

        final communities = <CommunityModel>[];
        
        for (final doc in querySnapshot.docs) {
          try {
            communities.add(CommunityModel.fromFirestore(doc));
          } catch (e) {
            // Log but don't fail the entire operation for one bad document
            CrashReportingService().recordError(
              e,
              null,
              context: 'DatabaseService.getCommunities - parsing community document',
              metadata: {'document_id': doc.id},
            );
          }
        }
        
        return communities;
      },
      context: 'DatabaseService.getCommunities',
      timeout: const Duration(seconds: 15),
    );
  }

  /// Search communities by name or genre
  Future<List<CommunityModel>> searchCommunities(String query) async {
    return await ErrorHandler.withRetryAndTimeout(
      () async {
        if (query.trim().isEmpty) {
          return await getCommunities(); // Return all communities if query is empty
        }
        
        final querySnapshot = await _communitiesCollection.get();
        
        final allCommunities = <CommunityModel>[];
        
        for (final doc in querySnapshot.docs) {
          try {
            allCommunities.add(CommunityModel.fromFirestore(doc));
          } catch (e) {
            // Log but don't fail the entire operation for one bad document
            CrashReportingService().recordError(
              e,
              null,
              context: 'DatabaseService.searchCommunities - parsing community document',
              metadata: {'document_id': doc.id},
            );
          }
        }

        // Filter communities by name or genres containing the query
        final filteredCommunities = allCommunities.where((community) {
          final nameMatch = community.name.toLowerCase().contains(query.toLowerCase());
          final genreMatch = community.genres.any(
            (genre) => genre.toLowerCase().contains(query.toLowerCase())
          );
          return nameMatch || genreMatch;
        }).toList();

        return filteredCommunities;
      },
      context: 'DatabaseService.searchCommunities',
    );
  }

  /// Get a specific community by ID
  Future<CommunityModel?> getCommunity(String communityId) async {
    try {
      final doc = await _communitiesCollection.doc(communityId).get();
      if (doc.exists) {
        return CommunityModel.fromFirestore(doc);
      }
      return null;
    } catch (e) {
      throw Exception('Failed to get community: $e');
    }
  }

  /// Join a community
  Future<void> joinCommunity(String communityId, String userId) async {
    try {
      await _firestore.runTransaction((transaction) async {
        final communityRef = _communitiesCollection.doc(communityId);
        final communityDoc = await transaction.get(communityRef);
        
        if (!communityDoc.exists) {
          throw Exception('Community not found');
        }

        final community = CommunityModel.fromFirestore(communityDoc);
        
        // Check if user is already a member
        if (community.memberIds.contains(userId)) {
          throw Exception('User is already a member');
        }

        // Add user to memberIds and increment memberCount
        final updatedMemberIds = [...community.memberIds, userId];
        transaction.update(communityRef, {
          'memberIds': updatedMemberIds,
          'memberCount': updatedMemberIds.length,
        });
      });
    } catch (e) {
      throw Exception('Failed to join community: $e');
    }
  }

  /// Leave a community
  Future<void> leaveCommunity(String communityId, String userId) async {
    try {
      await _firestore.runTransaction((transaction) async {
        final communityRef = _communitiesCollection.doc(communityId);
        final communityDoc = await transaction.get(communityRef);
        
        if (!communityDoc.exists) {
          throw Exception('Community not found');
        }

        final community = CommunityModel.fromFirestore(communityDoc);
        
        // Check if user is a member
        if (!community.memberIds.contains(userId)) {
          throw Exception('User is not a member');
        }

        // Remove user from memberIds and decrement memberCount
        final updatedMemberIds = community.memberIds.where((id) => id != userId).toList();
        transaction.update(communityRef, {
          'memberIds': updatedMemberIds,
          'memberCount': updatedMemberIds.length,
        });
      });
    } catch (e) {
      throw Exception('Failed to leave community: $e');
    }
  }

  /// Get communities stream for real-time updates
  Stream<List<CommunityModel>> getCommunitiesStream() {
    return _communitiesCollection
        .orderBy('memberCount', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => CommunityModel.fromFirestore(doc))
          .toList();
    });
  }

  /// Create a post in a community
  Future<String> createCommunityPost(String communityId, PostModel post) async {
    try {
      if (!post.isValid()) {
        throw Exception('Invalid post data');
      }

      final docRef = await _communitiesCollection
          .doc(communityId)
          .collection('posts')
          .add(post.toFirestore());
      
      return docRef.id;
    } catch (e) {
      throw Exception('Failed to create post: $e');
    }
  }

  /// Get posts from a community
  Stream<List<PostModel>> getCommunityPosts(String communityId) {
    return _communitiesCollection
        .doc(communityId)
        .collection('posts')
        .orderBy('timestamp', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => PostModel.fromFirestore(doc))
          .toList();
    });
  }

  // ========== MESSAGING OPERATIONS ==========

  /// Create a new conversation between two users
  Future<String> createConversation(String user1Id, String user2Id) async {
    try {
      // Check if conversation already exists
      final existingConversation = await findExistingConversation(user1Id, user2Id);
      if (existingConversation != null) {
        return existingConversation.id;
      }

      // Get user names
      final user1 = await getUser(user1Id);
      final user2 = await getUser(user2Id);
      
      if (user1 == null || user2 == null) {
        throw Exception('One or both users not found');
      }

      final conversation = ConversationModel(
        id: '', // Will be set by Firestore
        participantIds: [user1Id, user2Id],
        participantNames: [user1.displayName, user2.displayName],
        lastMessage: '',
        lastMessageTime: DateTime.now(),
        lastReadTimes: {
          user1Id: DateTime.now(),
          user2Id: DateTime.now(),
        },
      );

      final docRef = await _conversationsCollection.add(conversation.toFirestore());
      return docRef.id;
    } catch (e) {
      throw Exception('Failed to create conversation: $e');
    }
  }

  /// Find existing conversation between two users
  Future<ConversationModel?> findExistingConversation(String user1Id, String user2Id) async {
    try {
      final querySnapshot = await _conversationsCollection
          .where('participantIds', arrayContains: user1Id)
          .get();

      for (final doc in querySnapshot.docs) {
        final conversation = ConversationModel.fromFirestore(doc);
        if (conversation.participantIds.contains(user2Id)) {
          return conversation;
        }
      }
      return null;
    } catch (e) {
      throw Exception('Failed to find existing conversation: $e');
    }
  }

  /// Get conversations for a user
  Stream<List<ConversationModel>> getConversations(String userId) {
    return _conversationsCollection
        .where('participantIds', arrayContains: userId)
        .orderBy('lastMessageTime', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => ConversationModel.fromFirestore(doc))
          .toList();
    });
  }

  /// Send a message in a conversation
  Future<void> sendMessage(String conversationId, MessageModel message) async {
    try {
      if (!message.isValid()) {
        throw Exception('Invalid message data');
      }

      await _firestore.runTransaction((transaction) async {
        // Add message to conversation's messages subcollection
        final messageRef = _conversationsCollection
            .doc(conversationId)
            .collection('messages')
            .doc();
        
        transaction.set(messageRef, message.toFirestore());

        // Update conversation's last message info
        final conversationRef = _conversationsCollection.doc(conversationId);
        transaction.update(conversationRef, {
          'lastMessage': message.text,
          'lastMessageTime': Timestamp.fromDate(message.timestamp),
        });
      });
    } catch (e) {
      throw Exception('Failed to send message: $e');
    }
  }

  /// Get messages from a conversation
  Stream<List<MessageModel>> getMessages(String conversationId) {
    return _conversationsCollection
        .doc(conversationId)
        .collection('messages')
        .orderBy('timestamp', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => MessageModel.fromFirestore(doc))
          .toList();
    });
  }

  /// Mark messages as read
  Future<void> markMessagesAsRead(String conversationId, String userId) async {
    try {
      await _conversationsCollection.doc(conversationId).update({
        'lastReadTimes.$userId': Timestamp.fromDate(DateTime.now()),
      });
    } catch (e) {
      throw Exception('Failed to mark messages as read: $e');
    }
  }

  /// Get conversation by ID
  Future<ConversationModel?> getConversation(String conversationId) async {
    try {
      final doc = await _conversationsCollection.doc(conversationId).get();
      if (doc.exists) {
        return ConversationModel.fromFirestore(doc);
      }
      return null;
    } catch (e) {
      throw Exception('Failed to get conversation: $e');
    }
  }

  // ========== MUSIC PROFILE OPERATIONS ==========

  /// Create or update music profile
  Future<void> createOrUpdateMusicProfile(MusicProfileModel musicProfile) async {
    try {
      await _musicProfilesCollection
          .doc(musicProfile.userId)
          .set(musicProfile.toFirestore());
    } catch (e) {
      throw Exception('Failed to create/update music profile: $e');
    }
  }

  /// Get music profile by user ID
  Future<MusicProfileModel?> getMusicProfile(String userId) async {
    try {
      final doc = await _musicProfilesCollection.doc(userId).get();
      if (doc.exists) {
        return MusicProfileModel.fromFirestore(doc);
      }
      return null;
    } catch (e) {
      throw Exception('Failed to get music profile: $e');
    }
  }

  // ========== UTILITY METHODS ==========

  /// Check if user is member of community
  Future<bool> isUserMemberOfCommunity(String userId, String communityId) async {
    try {
      final community = await getCommunity(communityId);
      return community?.memberIds.contains(userId) ?? false;
    } catch (e) {
      return false;
    }
  }

  /// Get user's communities
  Future<List<CommunityModel>> getUserCommunities(String userId) async {
    try {
      final querySnapshot = await _communitiesCollection
          .where('memberIds', arrayContains: userId)
          .get();

      return querySnapshot.docs
          .map((doc) => CommunityModel.fromFirestore(doc))
          .toList();
    } catch (e) {
      throw Exception('Failed to get user communities: $e');
    }
  }

  /// Get filtered users for feed (nearby + match percentage)
  Future<List<UserModel>> getFeedUsers(
    String currentUserId,
    List<String> currentUserGenres,
    String userCity,
    double userLat,
    double userLng,
    {double radiusKm = 50.0, int limit = 20}
  ) async {
    try {
      final nearbyUsers = await getNearbyUsers(
        currentUserId, userCity, userLat, userLng,
        radiusKm: radiusKm, limit: 100, // Get more users for filtering
      );

      // Calculate match percentage and sort by it
      final usersWithMatches = nearbyUsers.map((user) {
        final matchPercentage = AppUtils.calculateMatchPercentage(
          currentUserGenres, user.genres
        );
        return {'user': user, 'match': matchPercentage};
      }).toList();

      // Sort by match percentage (highest first)
      usersWithMatches.sort((a, b) => (b['match'] as int).compareTo(a['match'] as int));

      // Return top matches
      return usersWithMatches
          .take(limit)
          .map((item) => item['user'] as UserModel)
          .toList();
    } catch (e) {
      throw Exception('Failed to get feed users: $e');
    }
  }

  /// Get users for map (within radius and showOnMap = true)
  Future<List<UserModel>> getMapUsers(
    String currentUserId,
    double userLat,
    double userLng,
    {double radiusKm = 50.0}
  ) async {
    try {
      final querySnapshot = await _usersCollection
          .where(FieldPath.documentId, isNotEqualTo: currentUserId)
          .where('showOnMap', isEqualTo: true)
          .get();

      final List<UserModel> mapUsers = [];

      for (final doc in querySnapshot.docs) {
        final user = UserModel.fromFirestore(doc);
        
        // Check if user is within radius
        if (AppUtils.areUsersNearby(
          userLat, userLng, user.latitude, user.longitude, radiusKm
        )) {
          mapUsers.add(user);
        }
      }

      return mapUsers;
    } catch (e) {
      throw Exception('Failed to get map users: $e');
    }
  }
}