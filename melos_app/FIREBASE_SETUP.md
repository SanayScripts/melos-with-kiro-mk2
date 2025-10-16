# Firebase Setup Instructions

This document provides instructions for setting up Firebase Firestore security rules and indexes for the MELOS app.

## Prerequisites

1. Install Firebase CLI: `npm install -g firebase-tools`
2. Login to Firebase: `firebase login`
3. Initialize Firebase in your project: `firebase init`

## Security Rules Deployment

### Firestore Security Rules

The `firestore.rules` file contains comprehensive security rules that:

- **User Profiles**: Users can read all profiles but only write their own
- **Music Profiles**: Same access pattern as user profiles
- **Communities**: Readable by all, writable by creators and members (for joining/leaving)
- **Community Posts**: Readable by all, writable only by community members
- **Conversations**: Only accessible to participants
- **Messages**: Only accessible to conversation participants

To deploy Firestore rules:
```bash
firebase deploy --only firestore:rules
```

### Firestore Indexes

The `firestore.indexes.json` file contains optimized indexes for:

- User queries by city, map visibility, and activity
- Community queries by member count and creation date
- Conversation queries by participants and message time
- Message queries by conversation and timestamp

To deploy Firestore indexes:
```bash
firebase deploy --only firestore:indexes
```

### Firebase Storage Rules

The `storage.rules` file contains security rules for:

- **Profile Images**: Users can only upload their own profile images (5MB limit)
- **Community Images**: Only community creators can upload community images

To deploy Storage rules:
```bash
firebase deploy --only storage
```

## Complete Deployment

To deploy all Firebase configurations at once:
```bash
firebase deploy
```

## Security Rule Features

### Data Validation

All security rules include comprehensive data validation:

- **User Data**: Validates email, display name (≤50 chars), bio (≤500 chars), city (≤100 chars), genres (exactly 3), coordinates, and boolean flags
- **Community Data**: Validates name (≤50 chars), description (≤300 chars), genres (exactly 2), member management
- **Post Data**: Validates text (≤300 chars), author information, timestamps
- **Message Data**: Validates text (≤500 chars), conversation membership, timestamps

### Access Control

- **Read Access**: Most data is readable by authenticated users
- **Write Access**: Strictly controlled based on ownership and membership
- **Immutable Data**: Posts and messages cannot be updated or deleted once created
- **Membership Management**: Users can only add/remove themselves from communities

### Performance Optimization

- **Composite Indexes**: Optimized for common query patterns
- **Array Queries**: Efficient handling of participant and member arrays
- **Sorting**: Pre-configured indexes for chronological and popularity sorting

## Testing Security Rules

You can test the security rules locally using the Firebase Emulator:

```bash
firebase emulators:start --only firestore
```

Then run your Flutter app against the local emulator by configuring it to use `localhost:8080`.

## Monitoring and Maintenance

- Monitor Firebase Console for security rule violations
- Review query performance in Firebase Console
- Update indexes as new query patterns emerge
- Regularly audit access patterns and permissions

## Troubleshooting

### Common Issues

1. **Permission Denied**: Check if user is authenticated and has proper access rights
2. **Index Missing**: Deploy missing indexes or wait for automatic index creation
3. **Validation Errors**: Ensure data matches validation rules exactly
4. **Storage Upload Fails**: Check file size (≤5MB) and content type (image/*)

### Debug Commands

```bash
# Check current rules
firebase firestore:rules:get

# Validate rules syntax
firebase firestore:rules:validate

# List current indexes
firebase firestore:indexes

# Check storage rules
firebase storage:rules:get
```