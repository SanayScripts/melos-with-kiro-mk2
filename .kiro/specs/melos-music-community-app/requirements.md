# Requirements Document

## Introduction

MELOS is a Flutter mobile application that connects music lovers through shared musical taste and preferences. The app enables users to discover others with similar music preferences, join music-focused communities, view nearby users on an interactive map, and communicate through messaging. The application features a Hinge-inspired UI design with clean cards, vertical scrolling, and photo-forward aesthetics, but focuses on music community building rather than dating.

The core value proposition is creating meaningful connections between users based on their authentic music preferences, leveraging Spotify integration to provide rich musical context and enabling both local and community-based discovery mechanisms.

## Requirements

### Requirement 1: User Authentication and Onboarding

**User Story:** As a new user, I want to create an account and set up my music profile, so that I can connect with other music lovers based on my authentic musical preferences.

#### Acceptance Criteria

1. WHEN a user opens the app for the first time THEN the system SHALL display a splash screen followed by login/signup options
2. WHEN a user chooses to sign up THEN the system SHALL provide email/password registration AND Google Sign-In options
3. WHEN a user successfully authenticates THEN the system SHALL initiate a 4-step onboarding flow
4. WHEN in onboarding step 1 THEN the system SHALL prompt the user to connect their Spotify account via OAuth
5. WHEN in onboarding step 2 THEN the system SHALL allow the user to upload a profile photo, enter name, bio, and city
6. WHEN in onboarding step 3 THEN the system SHALL require the user to select exactly 3 music genres from a predefined list
7. WHEN in onboarding step 4 THEN the system SHALL request location permissions for map functionality
8. WHEN onboarding is complete THEN the system SHALL save the user profile to Firestore with encrypted Spotify tokens
9. IF Spotify connection fails THEN the system SHALL allow the user to skip and connect later from settings

### Requirement 2: Music Discovery Feed

**User Story:** As a user, I want to browse through profiles of other music lovers in my area, so that I can discover people with similar musical tastes and potentially connect with them.

#### Acceptance Criteria

1. WHEN a user accesses the home feed THEN the system SHALL display user profiles as vertical scrolling cards in Hinge-style format
2. WHEN displaying user cards THEN each card SHALL include large profile photo, name, city, match percentage badge, top 3 Spotify artists, genre tags, and "View Profile" button
3. WHEN calculating match percentage THEN the system SHALL use the formula (shared genres / 3) × 100
4. WHEN loading the feed THEN the system SHALL filter users within the same city and 50km radius
5. WHEN displaying results THEN the system SHALL show the top 20 matches sorted by match percentage
6. WHEN a user pulls down on the feed THEN the system SHALL refresh and reload user matches
7. WHEN no matches are found THEN the system SHALL display a friendly empty state with actionable suggestions
8. WHEN a user taps "View Profile" THEN the system SHALL navigate to the detailed user profile screen

### Requirement 3: User Profiles and Music Integration

**User Story:** As a user, I want to view detailed profiles of other users including their music preferences from Spotify, so that I can understand their musical taste before deciding to connect.

#### Acceptance Criteria

1. WHEN viewing a user profile THEN the system SHALL display a full-screen photo at the top with gradient overlay
2. WHEN displaying profile sections THEN the system SHALL show About (bio, join date), Music Taste (genres, top 10 Spotify artists, last 10 tracks), and Communities sections
3. WHEN displaying Spotify data THEN the system SHALL fetch and cache top artists using GET /me/top/artists?limit=10&time_range=medium_term
4. WHEN displaying recent activity THEN the system SHALL fetch recent tracks using GET /me/player/recently-played?limit=10
5. WHEN Spotify data is older than 7 days THEN the system SHALL refresh the data automatically
6. WHEN viewing another user's profile THEN the system SHALL display a "Send Message" button
7. WHEN "Send Message" is tapped THEN the system SHALL create or open an existing conversation
8. IF Spotify data is unavailable THEN the system SHALL show genre information and gracefully handle missing data

### Requirement 4: Interactive Map Discovery

**User Story:** As a user, I want to see nearby music lovers on a map, so that I can discover people in my local area and understand the geographic distribution of the music community.

#### Acceptance Criteria

1. WHEN accessing the map view THEN the system SHALL display a Google Maps interface with custom markers
2. WHEN displaying user markers THEN each marker SHALL show a circular profile photo (40px diameter)
3. WHEN loading map data THEN the system SHALL show users within 50km who have map visibility enabled
4. WHEN placing markers THEN the system SHALL position them at city center coordinates for privacy
5. WHEN a user taps a marker THEN the system SHALL display a bottom sheet with quick profile preview and "View Profile" button
6. WHEN location permissions are denied THEN the system SHALL show an appropriate message and disable map functionality
7. WHEN no nearby users are found THEN the system SHALL display an empty state message
8. WHEN users toggle map visibility off THEN their marker SHALL NOT appear on other users' maps

### Requirement 5: Music Communities

**User Story:** As a user, I want to join and participate in music communities based on genres or interests, so that I can engage with like-minded music enthusiasts in group discussions.

#### Acceptance Criteria

1. WHEN browsing communities THEN the system SHALL display a searchable list showing name, member count, 2 genres, and description
2. WHEN creating a community THEN the system SHALL require name, description, exactly 2 genres, and auto-fill the user's city
3. WHEN viewing a community page THEN the system SHALL display a header with community info and tabs for Members and Posts
4. WHEN viewing the Members tab THEN the system SHALL show a list of all community members with profile previews
5. WHEN viewing the Posts tab THEN the system SHALL display a chronological feed of text-only posts
6. WHEN creating a post THEN the system SHALL limit text to 300 characters maximum
7. WHEN a user joins a community THEN the system SHALL add them to the memberIds array and increment memberCount
8. WHEN a user leaves a community THEN the system SHALL remove them from memberIds and decrement memberCount
9. IF a user is not a member THEN they SHALL NOT be able to create posts in that community

### Requirement 6: Messaging System

**User Story:** As a user, I want to send and receive messages with other users, so that I can have private conversations and build connections based on our shared musical interests.

#### Acceptance Criteria

1. WHEN accessing messages THEN the system SHALL display a chat list with conversations sorted by most recent activity
2. WHEN displaying chat list items THEN each SHALL show the other participant's name, profile photo, and last message preview
3. WHEN opening a conversation THEN the system SHALL display message bubbles with purple for sent messages and gray for received
4. WHEN sending a message THEN the system SHALL limit text to 500 characters maximum
5. WHEN messages are received THEN the system SHALL update the conversation in real-time using Firestore listeners
6. WHEN creating a new conversation THEN the system SHALL initialize it with both participant IDs and names
7. WHEN no conversations exist THEN the system SHALL display an empty state encouraging the user to start messaging
8. WHEN messages fail to send THEN the system SHALL show an error indicator and retry option

### Requirement 7: Settings and Profile Management

**User Story:** As a user, I want to manage my profile settings and privacy preferences, so that I can control how I appear to other users and maintain my account security.

#### Acceptance Criteria

1. WHEN accessing settings THEN the system SHALL provide options to edit profile, change genres, toggle map visibility, reconnect Spotify, change city, logout, and delete account
2. WHEN editing profile THEN the system SHALL allow changes to name, bio, profile photo, and city
3. WHEN changing genres THEN the system SHALL require exactly 3 selections and update match calculations accordingly
4. WHEN toggling map visibility THEN the system SHALL immediately update the user's visibility on other users' maps
5. WHEN reconnecting Spotify THEN the system SHALL initiate OAuth flow and update stored tokens
6. WHEN changing city THEN the system SHALL update location data and affect feed matching
7. WHEN logging out THEN the system SHALL clear local authentication state and return to login screen
8. WHEN deleting account THEN the system SHALL remove all user data from Firestore and Firebase Auth after confirmation
9. IF Spotify tokens expire THEN the system SHALL automatically attempt refresh and prompt reconnection if refresh fails

### Requirement 8: Performance and User Experience

**User Story:** As a user, I want the app to be fast, responsive, and reliable, so that I can have a smooth experience while discovering music and connecting with others.

#### Acceptance Criteria

1. WHEN the app launches THEN it SHALL load within 3 seconds on average devices
2. WHEN navigating between screens THEN each screen SHALL load within 2 seconds
3. WHEN scrolling through feeds THEN the system SHALL maintain 60 FPS performance
4. WHEN loading images THEN the system SHALL use caching to improve subsequent load times
5. WHEN network is unavailable THEN the system SHALL display cached data where possible and show appropriate offline messages
6. WHEN loading states occur THEN the system SHALL show skeleton screens or loading indicators
7. WHEN errors occur THEN the system SHALL display user-friendly error messages with retry options
8. WHEN forms are submitted THEN the system SHALL validate input and show clear error messages for invalid data
9. WHEN images are uploaded THEN the system SHALL compress them to maximum 800x800px at 85% quality