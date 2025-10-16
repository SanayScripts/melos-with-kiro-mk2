import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/auth_service.dart';
import '../utils/constants.dart';
import '../utils/validation_utils.dart';
import '../widgets/loading_widgets.dart';

/// Forgot password screen for password reset functionality
class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _authService = AuthService();
  
  bool _isLoading = false;
  bool _emailSent = false;
  String? _errorMessage;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _sendPasswordResetEmail() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      await _authService.sendPasswordResetEmail(_emailController.text.trim());
      
      setState(() {
        _emailSent = true;
      });
    } on FirebaseAuthException catch (e) {
      setState(() {
        _errorMessage = _getErrorMessage(e.code);
      });
    } catch (e) {
      setState(() {
        _errorMessage = AppConstants.errorGeneral;
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  String _getErrorMessage(String errorCode) {
    switch (errorCode) {
      case 'user-not-found':
        return 'No account found with this email address';
      case 'invalid-email':
        return AppConstants.authErrorInvalidEmail;
      case 'network-request-failed':
        return AppConstants.authErrorNetworkError;
      default:
        return AppConstants.errorGeneral;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppConstants.backgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppConstants.paddingL),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: AppConstants.paddingXL),
              
              // Header
              _buildHeader(),
              
              const SizedBox(height: AppConstants.paddingXL),
              
              if (_emailSent) 
                _buildSuccessMessage()
              else
                _buildResetForm(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      children: [
        // Icon
        Container(
          width: 80,
          height: 80,
          decoration: BoxDecoration(
            color: AppConstants.primaryPurple.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(AppConstants.radiusL),
          ),
          child: Icon(
            _emailSent ? Icons.mark_email_read : Icons.lock_reset,
            size: 40,
            color: AppConstants.primaryPurple,
          ),
        ),
        
        const SizedBox(height: AppConstants.paddingL),
        
        Text(
          _emailSent ? 'Check Your Email' : 'Reset Password',
          style: AppConstants.headingLarge.copyWith(
            color: AppConstants.primaryPurple,
          ),
        ),
        
        const SizedBox(height: AppConstants.paddingS),
        
        Text(
          _emailSent 
              ? 'We\'ve sent password reset instructions to your email address'
              : 'Enter your email address and we\'ll send you instructions to reset your password',
          style: AppConstants.bodyMedium.copyWith(
            color: AppConstants.secondaryTextColor,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildResetForm() {
    return Column(
      children: [
        // Email form
        Form(
          key: _formKey,
          child: TextFormField(
            controller: _emailController,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.done,
            decoration: const InputDecoration(
              labelText: 'Email',
              hintText: 'Enter your email address',
              prefixIcon: Icon(Icons.email_outlined),
            ),
            validator: (value) => ValidationUtils.getEmailError(value),
            onFieldSubmitted: (_) => _sendPasswordResetEmail(),
          ),
        ),
        
        const SizedBox(height: AppConstants.paddingL),
        
        // Error message
        if (_errorMessage != null) _buildErrorMessage(),
        
        if (_errorMessage != null) const SizedBox(height: AppConstants.paddingL),
        
        // Send reset email button
        SizedBox(
          width: double.infinity,
          height: 50,
          child: ElevatedButton(
            onPressed: _isLoading ? null : _sendPasswordResetEmail,
            child: _isLoading
                ? const LoadingSpinner(size: 20, color: Colors.white)
                : const Text('Send Reset Instructions'),
          ),
        ),
        
        const SizedBox(height: AppConstants.paddingL),
        
        // Back to login link
        TextButton(
          onPressed: _isLoading ? null : () {
            Navigator.of(context).pop();
          },
          child: const Text('Back to Sign In'),
        ),
      ],
    );
  }

  Widget _buildSuccessMessage() {
    return Column(
      children: [
        // Success container
        Container(
          padding: const EdgeInsets.all(AppConstants.paddingL),
          decoration: BoxDecoration(
            color: AppConstants.successColor.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(AppConstants.radiusM),
            border: Border.all(
              color: AppConstants.successColor.withValues(alpha: 0.3),
            ),
          ),
          child: Column(
            children: [
              Icon(
                Icons.check_circle_outline,
                color: AppConstants.successColor,
                size: AppConstants.iconL,
              ),
              
              const SizedBox(height: AppConstants.paddingM),
              
              Text(
                'Reset instructions sent!',
                style: AppConstants.headingSmall.copyWith(
                  color: AppConstants.successColor,
                ),
              ),
              
              const SizedBox(height: AppConstants.paddingS),
              
              Text(
                'Please check your email (${_emailController.text.trim()}) and follow the instructions to reset your password.',
                style: AppConstants.bodyMedium.copyWith(
                  color: AppConstants.primaryTextColor,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
        
        const SizedBox(height: AppConstants.paddingXL),
        
        // Action buttons
        Column(
          children: [
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.of(context).pop();
                },
                child: const Text('Back to Sign In'),
              ),
            ),
            
            const SizedBox(height: AppConstants.paddingM),
            
            TextButton(
              onPressed: () {
                setState(() {
                  _emailSent = false;
                  _errorMessage = null;
                });
              },
              child: const Text('Resend Email'),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildErrorMessage() {
    return Container(
      padding: const EdgeInsets.all(AppConstants.paddingM),
      decoration: BoxDecoration(
        color: AppConstants.errorColor.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(AppConstants.radiusM),
        border: Border.all(
          color: AppConstants.errorColor.withValues(alpha: 0.3),
        ),
      ),
      child: Row(
        children: [
          Icon(
            Icons.error_outline,
            color: AppConstants.errorColor,
            size: AppConstants.iconM,
          ),
          const SizedBox(width: AppConstants.paddingS),
          Expanded(
            child: Text(
              _errorMessage!,
              style: AppConstants.bodyMedium.copyWith(
                color: AppConstants.errorColor,
              ),
            ),
          ),
        ],
      ),
    );
  }
}