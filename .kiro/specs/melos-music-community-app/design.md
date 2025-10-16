# Design Document

## Overview

MELOS is architected as a modern Flutter mobile application leveraging Firebase as the backend-as-a-service platform. The application follows a layered architecture pattern with clear separation between presentation, business logic, and data layers. The design emphasizes real-time data synchronization, efficient caching strategies, and a responsive user interface that maintains the Hinge-inspired aesthetic while optimizing for music discovery workflows.

The core architectural principle is to create a scalable, maintainable system that can handle real-time messaging, location-based queries, and third-party API integrations while providing a smooth user experience across different device capabilities and network conditions.

## Architecture

### High-Level Architecture

```mermaid
graph TB
    subgraph "Flutter App"
        UI[Presentation Layer]
        BL[Business Logic Layer]
        DL[Data Layer]
    end
    
    subgraph "External Services"
        FB[Firebase Services]
        SP[Spotify Web API]
        GM[Google Maps API]
    end
    
    subgraph "Firebase Services"
        AUTH[Firebase Auth]
        FS[Firestore]
        STOR[Firebase Storage]
    end
    
    UI --> BL
    BL --> DL
    DL --> FB
    DL --> SP
    DL --> GM
    FB --> AUTH
    FB --> FS
    FB --> STOR
```

### Layer Responsibilities

**Presentation Layer (UI)**
- Flutter widgets and screens
- State management using Provider
- User input handling and validation
- Navigation and routing
- Animation and visual effects

**Business Logic Layer**
- Service classes for core functionality
- Data transformation and business rules
- Authentication state management
- Real-time data stream handling
- Error handling and recovery

**Data Layer**
- Repository pattern for data access
- API clients for external services
- Local caching and persistence
- Data models and serialization
- Network state management

## Components and Interfaces

### Core Services

#### AuthService
```dart
class AuthService {
  Future<User?> signInWithEmail(String email, String password);
  Future<User?> signInWithGoogle();
  Future<User?> createAccount(String email, String password);
  Future<void> signOut();
  Stream<User?> get authStateChanges;
  Future<void> deleteAccount();
}
```

#### DatabaseService
```dart
class DatabaseService {
  // User operations
  Future<void> createUser(UserModel user);
  Future<UserModel?> getUser(String userId);
  Future<List<UserModel>> getNearbyUsers(double lat, double lng, double radiusKm);
  Stream<List<UserModel>> getUsersStream();
  
  // Community operations
  Future<void> createCommunity(CommunityModel community);
  Future<List<CommunityModel>> getCommunities();
  Future<void> joinCommunity(String communityId, String userId);
  Future<void> leaveCommunity(String communityId, String userId);
  
  // Messaging operations
  Future<String> createConversation(String user1Id, String user2Id);
  Stream<List<MessageModel>> getMessages(String conversationId);
  Future<void> sendMessage(String conversationId, MessageModel message);
}
```

#### SpotifyService
```dart
class SpotifyService {
  Future<String> initiateOAuth();
  Future<SpotifyTokens> exchangeCodeForTokens(String code);
  Future<List<SpotifyArtist>> getTopArtists(String accessToken);
  Future<List<SpotifyTrack>> getRecentTracks(String accessToken);
  Future<SpotifyTokens> refreshTokens(String refreshToken);
  bool isTokenExpired(SpotifyTokens tokens);
}
```

#### LocationService
```dart
class LocationService {
  Future<Position> getCurrentPosition();
  Future<bool> requestPermission();
  double calculateDistance(double lat1, double lng1, double lat2, double lng2);
  Future<String> getCityFromCoordinates(double lat, double lng);
}
```

### State Management Architecture

Using Provider pattern for state management with the following structure:

```dart
// Main providers
- AuthProvider: Manages authentication state
- UserProvider: Manages current user profile and preferences  
- FeedProvider: Manages home feed data and filtering
- CommunityProvider: Manages community data and membership
- MessageProvider: Manages conversations and real-time messaging
- MapProvider: Manages map data and location services
```

### Navigation Structure

```mermaid
graph TD
    SPLASH[Splash Screen] --> AUTH{Authenticated?}
    AUTH -->|No| LOGIN[Login/Signup]
    AUTH -->|Yes| ONBOARD{Onboarded?}
    LOGIN --> ONBOARD
    ONBOARD -->|No| ONBOARD_FLOW[Onboarding Flow]
    ONBOARD -->|Yes| MAIN[Main App]
    ONBOARD_FLOW --> MAIN
    
    MAIN --> HOME[Home Feed]
    MAIN --> MAP[Map View]
    MAIN --> COMMUNITIES[Communities]
    MAIN --> MESSAGES[Messages]
    MAIN --> PROFILE[Profile]
    
    HOME --> USER_PROFILE[User Profile Detail]
    USER_PROFILE --> CHAT[Chat Screen]
    COMMUNITIES --> COMMUNITY_DETAIL[Community Detail]
    MESSAGES --> CHAT
```

## Data Models

### User Model
```dart
class UserModel {
  final String id;
  final String email;
  final String displayName;
  final String bio;
  final String profilePhotoUrl;
  final String city;
  final double latitude;
  final double longitude;
  final List<String> genres; // Exactly 3 genres
  final String? spotifyUserId;
  final String? spotifyAccessToken; // Encrypted
  final String? spotifyRefreshToken; // Encrypted
  final bool spotifyConnected;
  final bool showOnMap;
  final DateTime createdAt;
  final DateTime lastActive;
}
```

### Music Profile Model
```dart
class MusicProfileModel {
  final String userId;
  final List<SpotifyArtist> topArtists; // Max 10
  final List<SpotifyTrack> recentTracks; // Max 10
  final DateTime lastUpdated;
}
```

### Community Model
```dart
class CommunityModel {
  final String id;
  final String name;
  final String description;
  final List<String> genres; // Exactly 2 genres
  final String city;
  final String creatorId;
  final List<String> memberIds;
  final int memberCount;
  final DateTime createdAt;
}
```

### Message Model
```dart
class MessageModel {
  final String id;
  final String conversationId;
  final String senderId;
  final String text; // Max 500 characters
  final DateTime timestamp;
  final bool isRead;
}
```

### Conversation Model
```dart
class ConversationModel {
  final String id;
  final List<String> participantIds; // Always 2 participants
  final List<String> participantNames;
  final String lastMessage;
  final DateTime lastMessageTime;
  final Map<String, DateTime> lastReadTimes;
}
```

## Database Schema (Firestore)

### Collections Structure

```
users/{userId}
├── email: string
├── displayName: string
├── bio: string
├── profilePhotoUrl: string
├── city: string
├── latitude: number
├── longitude: number
├── genres: array[string] (size: 3)
├── spotifyUserId: string
├── spotifyAccessToken: string (encrypted)
├── spotifyRefreshToken: string (encrypted)
├── spotifyConnected: boolean
├── showOnMap: boolean
├── createdAt: timestamp
└── lastActive: timestamp

musicProfiles/{userId}
├── topArtists: array[object] (max: 10)
│   ├── artistId: string
│   ├── artistName: string
│   └── artistImageUrl: string
├── recentTracks: array[object] (max: 10)
│   ├── trackId: string
│   ├── trackName: string
│   ├── artistName: string
│   ├── albumArt: string
│   └── playedAt: timestamp
└── lastUpdated: timestamp

communities/{communityId}
├── name: string
├── description: string
├── genres: array[string] (size: 2)
├── city: string
├── creatorId: string
├── memberIds: array[string]
├── memberCount: number
└── createdAt: timestamp

communities/{communityId}/posts/{postId}
├── authorId: string
├── authorName: string
├── text: string (max: 300 chars)
└── timestamp: timestamp

conversations/{conversationId}
├── participantIds: array[string] (size: 2)
├── participantNames: array[string] (size: 2)
├── lastMessage: string
├── lastMessageTime: timestamp
└── lastReadTimes: map<string, timestamp>

conversations/{conversationId}/messages/{messageId}
├── senderId: string
├── text: string (max: 500 chars)
├── timestamp: timestamp
└── isRead: boolean
```

### Firestore Security Rules

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    // Users can read all user profiles but only write their own
    match /users/{userId} {
      allow read: if request.auth != null;
      allow write: if request.auth.uid == userId;
    }
    
    // Music profiles follow same pattern as users
    match /musicProfiles/{userId} {
      allow read: if request.auth != null;
      allow write: if request.auth.uid == userId;
    }
    
    // Communities are readable by all, writable by creator
    match /communities/{communityId} {
      allow read: if request.auth != null;
      allow create: if request.auth != null;
      allow update: if request.auth.uid == resource.data.creatorId 
                    || (request.auth.uid in resource.data.memberIds);
    }
    
    // Community posts can be created by members
    match /communities/{communityId}/posts/{postId} {
      allow read: if request.auth != null;
      allow create: if request.auth.uid in 
        get(/databases/$(database)/documents/communities/$(communityId)).data.memberIds;
    }
    
    // Conversations accessible only to participants
    match /conversations/{conversationId} {
      allow read, write: if request.auth.uid in resource.data.participantIds;
    }
    
    // Messages accessible only to conversation participants
    match /conversations/{conversationId}/messages/{messageId} {
      allow read, write: if request.auth.uid in 
        get(/databases/$(database)/documents/conversations/$(conversationId)).data.participantIds;
    }
  }
}
```

## Error Handling

### Error Categories and Strategies

**Network Errors**
- Implement exponential backoff for retries
- Cache data locally for offline access
- Show user-friendly offline indicators
- Queue operations for when connectivity returns

**Authentication Errors**
- Handle token expiration gracefully
- Provide clear re-authentication flows
- Maintain session state across app restarts
- Handle OAuth flow interruptions

**Spotify API Errors**
- Graceful degradation when Spotify is unavailable
- Token refresh automation with fallback prompts
- Rate limiting awareness and queuing
- Clear messaging for account disconnection

**Firestore Errors**
- Handle permission denied with appropriate messaging
- Implement optimistic updates with rollback
- Manage concurrent modification conflicts
- Provide retry mechanisms for failed operations

**Location Errors**
- Handle permission denied gracefully
- Provide fallback city-based matching
- Clear messaging about location requirements
- Graceful map feature degradation

### Error Recovery Patterns

```dart
class ErrorHandler {
  static Future<T> withRetry<T>(
    Future<T> Function() operation,
    {int maxRetries = 3, Duration delay = const Duration(seconds: 1)}
  ) async {
    for (int attempt = 0; attempt < maxRetries; attempt++) {
      try {
        return await operation();
      } catch (e) {
        if (attempt == maxRetries - 1) rethrow;
        await Future.delayed(delay * (attempt + 1));
      }
    }
    throw Exception('Max retries exceeded');
  }
  
  static void handleError(dynamic error, {String? context}) {
    // Log error with context
    // Show appropriate user message
    // Track error for analytics
  }
}
```

## Testing Strategy

### Unit Testing
- Service layer methods (AuthService, DatabaseService, SpotifyService)
- Data model serialization/deserialization
- Business logic functions (match calculation, distance calculation)
- Utility functions and helpers
- State management providers

### Integration Testing
- Firebase authentication flows
- Firestore CRUD operations
- Spotify OAuth and API calls
- Real-time messaging functionality
- Location services integration

### Widget Testing
- Individual widget components (UserCard, CommunityCard, etc.)
- Screen layouts and responsive behavior
- Form validation and user input handling
- Navigation flows between screens
- State changes and UI updates

### End-to-End Testing
- Complete user onboarding flow
- Profile creation and editing
- Community joining and posting
- Message sending and receiving
- Map functionality with location services

### Performance Testing
- App launch time measurement
- Screen transition performance
- Image loading and caching efficiency
- Database query performance
- Memory usage monitoring

### Testing Tools and Frameworks
```yaml
dev_dependencies:
  flutter_test:
    sdk: flutter
  integration_test:
    sdk: flutter
  mockito: ^5.4.2
  fake_cloud_firestore: ^2.4.1
  firebase_auth_mocks: ^0.13.0
  network_image_mock: ^2.1.1
```

## Performance Optimization

### Caching Strategy
- **Image Caching**: Use cached_network_image with 7-day cache duration
- **User Data Caching**: Cache user profiles locally with SharedPreferences
- **Music Data Caching**: Cache Spotify data for 7 days in Firestore
- **Community Data Caching**: Cache community lists with pull-to-refresh

### Database Optimization
- **Query Limits**: Limit Firestore queries to 20 items with pagination
- **Composite Indexes**: Create indexes for location + genre queries
- **Real-time Listeners**: Use targeted listeners to minimize data transfer
- **Offline Persistence**: Enable Firestore offline persistence

### UI Performance
- **Lazy Loading**: Implement lazy loading for image-heavy lists
- **Skeleton Screens**: Show loading placeholders instead of spinners
- **Animation Optimization**: Use const constructors and efficient animations
- **Memory Management**: Proper disposal of controllers and listeners

### Network Optimization
- **Image Compression**: Compress uploaded images to 800x800px at 85% quality
- **Request Batching**: Batch related API calls where possible
- **Connection Pooling**: Reuse HTTP connections for API calls
- **Data Minimization**: Only fetch required fields in queries

## Security Considerations

### Data Protection
- **Token Encryption**: Encrypt Spotify tokens before storing in Firestore
- **Input Validation**: Validate all user inputs on client and server side
- **SQL Injection Prevention**: Use parameterized queries (Firestore handles this)
- **XSS Prevention**: Sanitize user-generated content

### Privacy Protection
- **Location Privacy**: Store city-level location, not exact coordinates
- **Profile Visibility**: Respect user privacy settings for map visibility
- **Data Minimization**: Only collect necessary user data
- **Right to Deletion**: Implement complete account deletion

### Authentication Security
- **Secure Token Storage**: Use Flutter Secure Storage for sensitive tokens
- **Session Management**: Implement proper session timeout and renewal
- **OAuth Security**: Follow OAuth 2.0 best practices for Spotify integration
- **Multi-factor Options**: Support Google Sign-In as additional security layer

### API Security
- **Rate Limiting**: Implement client-side rate limiting for external APIs
- **API Key Protection**: Secure API keys using environment variables
- **HTTPS Only**: Ensure all API communications use HTTPS
- **Error Information**: Avoid exposing sensitive information in error messages