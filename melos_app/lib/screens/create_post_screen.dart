import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/community_provider.dart';
import '../providers/auth_provider.dart';
import '../models/community_model.dart';
import '../models/post_model.dart';
import '../utils/constants.dart';

/// Screen for creating a new post in a community
class CreatePostScreen extends StatefulWidget {
  final CommunityModel community;

  const CreatePostScreen({
    super.key,
    required this.community,
  });

  @override
  State<CreatePostScreen> createState() => _CreatePostScreenState();
}

class _CreatePostScreenState extends State<CreatePostScreen> {
  final _formKey = GlobalKey<FormState>();
  final _textController = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppConstants.backgroundColor,
      appBar: _buildAppBar(),
      body: _buildBody(),
    );
  }

  /// Build the app bar
  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      title: Text('Post in ${widget.community.name}'),
      backgroundColor: AppConstants.backgroundColor,
      elevation: 0,
      actions: [
        TextButton(
          onPressed: _isLoading ? null : _handleCreatePost,
          child: _isLoading
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Text('Post'),
        ),
      ],
    );
  }

  /// Build the main body
  Widget _buildBody() {
    return Padding(
      padding: const EdgeInsets.all(AppConstants.paddingM),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildCommunityInfo(),
            const SizedBox(height: AppConstants.paddingM),
            _buildTextField(),
            const SizedBox(height: AppConstants.paddingM),
            _buildCharacterCount(),
            const Spacer(),
            _buildPostButton(),
          ],
        ),
      ),
    );
  }

  /// Build community info header
  Widget _buildCommunityInfo() {
    return Container(
      padding: const EdgeInsets.all(AppConstants.paddingM),
      decoration: BoxDecoration(
        color: AppConstants.cardColor,
        borderRadius: BorderRadius.circular(AppConstants.radiusM),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppConstants.primaryPurple,
              borderRadius: BorderRadius.circular(AppConstants.radiusS),
            ),
            child: const Icon(
              Icons.groups,
              color: Colors.white,
              size: 20,
            ),
          ),
          const SizedBox(width: AppConstants.paddingM),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.community.name,
                  style: AppConstants.label,
                ),
                Text(
                  '${widget.community.memberCount} members',
                  style: AppConstants.caption,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Build text input field
  Widget _buildTextField() {
    return Expanded(
      child: TextFormField(
        controller: _textController,
        decoration: const InputDecoration(
          hintText: 'Share something with the community...',
          border: OutlineInputBorder(),
          alignLabelWithHint: true,
        ),
        maxLines: null,
        expands: true,
        textAlignVertical: TextAlignVertical.top,
        maxLength: 300,
        buildCounter: (context, {required currentLength, required isFocused, maxLength}) {
          return null; // Hide default counter, we'll show custom one
        },
        validator: (value) {
          if (value == null || value.trim().isEmpty) {
            return 'Post content cannot be empty';
          }
          if (value.trim().length < 3) {
            return 'Post must be at least 3 characters long';
          }
          return null;
        },
        onChanged: (value) {
          setState(() {}); // Update character count
        },
      ),
    );
  }

  /// Build character count display
  Widget _buildCharacterCount() {
    final currentLength = _textController.text.length;
    final isOverLimit = currentLength > 300;
    
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Text(
          '$currentLength/300',
          style: AppConstants.caption.copyWith(
            color: isOverLimit ? AppConstants.errorColor : AppConstants.lightTextColor,
          ),
        ),
      ],
    );
  }

  /// Build post button
  Widget _buildPostButton() {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: _isLoading ? null : _handleCreatePost,
        style: ElevatedButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: AppConstants.paddingM),
        ),
        child: _isLoading
            ? const CircularProgressIndicator()
            : const Text('Share Post'),
      ),
    );
  }

  /// Handle post creation
  void _handleCreatePost() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final text = _textController.text.trim();
    if (text.length > 300) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Post cannot exceed 300 characters'),
          backgroundColor: AppConstants.errorColor,
        ),
      );
      return;
    }

    final currentUser = context.read<AuthProvider>().currentUser;
    if (currentUser == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('You must be logged in to create a post'),
          backgroundColor: AppConstants.errorColor,
        ),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final post = PostModel(
        id: '', // Will be set by Firestore
        authorId: currentUser.uid,
        authorName: currentUser.displayName ?? 'Anonymous',
        text: text,
        timestamp: DateTime.now(),
      );

      final communityProvider = context.read<CommunityProvider>();
      final success = await communityProvider.createPost(widget.community.id, post);

      if (success && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Post shared successfully!'),
            backgroundColor: AppConstants.successColor,
          ),
        );
        Navigator.of(context).pop();
      } else if (mounted && communityProvider.error != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(communityProvider.error!),
            backgroundColor: AppConstants.errorColor,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to create post: $e'),
            backgroundColor: AppConstants.errorColor,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }
}