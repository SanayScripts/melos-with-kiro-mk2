import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/auth_service.dart';
import '../utils/constants.dart';
import '../utils/validation_utils.dart';
import '../widgets/loading_widgets.dart';

/// Login screen with email/password and Google Sign-In options
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _authService = AuthService();
  
  bool _isLoading = false;
  bool _obscurePassword = true;
  String? _errorMessage;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _signInWithEmail() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      // Check for hardcoded test credentials
      if (_emailController.text.trim() == 'test' && 
          _passwordController.text == 'test123') {
        // Simulate successful login for test credentials
        await Future.delayed(const Duration(milliseconds: 500));
        if (mounted) {
          Navigator.of(context).pushReplacementNamed('/onboarding');
        }
        return;
      }

      final user = await _authService.signInWithEmail(
        _emailController.text.trim(),
        _passwordController.text,
      );

      if (user != null && mounted) {
        Navigator.of(context).pushReplacementNamed('/home');
      }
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

  Future<void> _signInWithGoogle() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final user = await _authService.signInWithGoogle();
      
      if (user != null && mounted) {
        Navigator.of(context).pushReplacementNamed('/home');
      }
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
        return AppConstants.authErrorUserNotFound;
      case 'wrong-password':
        return AppConstants.authErrorWrongPassword;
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
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppConstants.paddingL),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: AppConstants.paddingXL),
              
              // Header
              _buildHeader(),
              
              const SizedBox(height: AppConstants.paddingXL * 2),
              
              // Login form
              _buildLoginForm(),
              
              const SizedBox(height: AppConstants.paddingL),
              
              // Error message
              if (_errorMessage != null) _buildErrorMessage(),
              
              const SizedBox(height: AppConstants.paddingL),
              
              // Login button
              _buildLoginButton(),
              
              const SizedBox(height: AppConstants.paddingM),
              
              // Divider
              _buildDivider(),
              
              const SizedBox(height: AppConstants.paddingM),
              
              // Google Sign-In button
              _buildGoogleSignInButton(),
              
              const SizedBox(height: AppConstants.paddingL),
              
              // Forgot password
              _buildForgotPasswordButton(),
              
              const SizedBox(height: AppConstants.paddingL),
              
              // Sign up link
              _buildSignUpLink(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      children: [
        // App icon
        Container(
          width: 80,
          height: 80,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                AppConstants.primaryPurple,
                AppConstants.lightPurple,
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(AppConstants.radiusL),
          ),
          child: const Icon(
            Icons.music_note,
            size: 40,
            color: Colors.white,
          ),
        ),
        
        const SizedBox(height: AppConstants.paddingL),
        
        Text(
          'Welcome back',
          style: AppConstants.headingLarge.copyWith(
            color: AppConstants.primaryPurple,
          ),
        ),
        
        const SizedBox(height: AppConstants.paddingS),
        
        Text(
          'Sign in to continue your music journey',
          style: AppConstants.bodyMedium.copyWith(
            color: AppConstants.secondaryTextColor,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildLoginForm() {
    return Form(
      key: _formKey,
      child: Column(
        children: [
          // Email field
          TextFormField(
            controller: _emailController,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            decoration: const InputDecoration(
              labelText: 'Email or Username',
              hintText: 'Enter your email or "test" for demo',
              prefixIcon: Icon(Icons.email_outlined),
            ),
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Email is required';
              }
              // Allow "test" as valid input for demo
              if (value.trim() == 'test') {
                return null;
              }
              return ValidationUtils.getEmailError(value);
            },
          ),
          
          const SizedBox(height: AppConstants.paddingM),
          
          // Password field
          TextFormField(
            controller: _passwordController,
            obscureText: _obscurePassword,
            textInputAction: TextInputAction.done,
            decoration: InputDecoration(
              labelText: 'Password',
              hintText: 'Enter your password or "test123" for demo',
              prefixIcon: const Icon(Icons.lock_outlined),
              suffixIcon: IconButton(
                icon: Icon(
                  _obscurePassword ? Icons.visibility : Icons.visibility_off,
                ),
                onPressed: () {
                  setState(() {
                    _obscurePassword = !_obscurePassword;
                  });
                },
              ),
            ),
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Password is required';
              }
              // Allow "test123" as valid input for demo
              if (value == 'test123') {
                return null;
              }
              return ValidationUtils.getPasswordError(value);
            },
            onFieldSubmitted: (_) => _signInWithEmail(),
          ),
        ],
      ),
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

  Widget _buildLoginButton() {
    return SizedBox(
      width: double.infinity,
      height: 50,
      child: ElevatedButton(
        onPressed: _isLoading ? null : _signInWithEmail,
        child: _isLoading
            ? const LoadingSpinner(size: 20, color: Colors.white)
            : const Text('Sign In'),
      ),
    );
  }

  Widget _buildDivider() {
    return Row(
      children: [
        const Expanded(child: Divider()),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppConstants.paddingM),
          child: Text(
            'OR',
            style: AppConstants.bodySmall.copyWith(
              color: AppConstants.lightTextColor,
            ),
          ),
        ),
        const Expanded(child: Divider()),
      ],
    );
  }

  Widget _buildGoogleSignInButton() {
    return SizedBox(
      width: double.infinity,
      height: 50,
      child: OutlinedButton.icon(
        onPressed: _isLoading ? null : _signInWithGoogle,
        icon: _isLoading
            ? const LoadingSpinner(size: 20)
            : Image.asset(
                'assets/images/google_logo.png',
                width: 20,
                height: 20,
                errorBuilder: (context, error, stackTrace) {
                  return const Icon(Icons.login, size: 20);
                },
              ),
        label: const Text('Continue with Google'),
      ),
    );
  }

  Widget _buildForgotPasswordButton() {
    return TextButton(
      onPressed: _isLoading ? null : () {
        Navigator.of(context).pushNamed('/forgot-password');
      },
      child: const Text('Forgot Password?'),
    );
  }

  Widget _buildSignUpLink() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          "Don't have an account? ",
          style: AppConstants.bodyMedium.copyWith(
            color: AppConstants.secondaryTextColor,
          ),
        ),
        TextButton(
          onPressed: _isLoading ? null : () {
            Navigator.of(context).pushNamed('/signup');
          },
          child: const Text('Sign Up'),
        ),
      ],
    );
  }
}