import 'package:flutter/material.dart';
import '../utils/constants.dart';
import 'onboarding/spotify_connection_screen.dart';
import 'onboarding/profile_setup_screen.dart';
import 'onboarding/genre_selection_screen.dart';
import 'onboarding/location_permission_screen.dart';

/// Main onboarding screen that manages the 4-step onboarding flow
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentStep = 0;
  
  final List<String> _stepTitles = [
    'Connect Spotify',
    'Set Up Profile',
    'Choose Genres',
    'Enable Location',
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _nextStep() {
    if (_currentStep < 3) {
      setState(() {
        _currentStep++;
      });
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    } else {
      // Onboarding complete, navigate to home
      Navigator.of(context).pushReplacementNamed('/home');
    }
  }

  void _previousStep() {
    if (_currentStep > 0) {
      setState(() {
        _currentStep--;
      });
      _pageController.previousPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  void _skipStep() {
    _nextStep();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppConstants.backgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: _currentStep > 0 
            ? IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: _previousStep,
              )
            : null,
        actions: [
          if (_currentStep < 3)
            TextButton(
              onPressed: _skipStep,
              child: const Text('Skip'),
            ),
        ],
      ),
      body: Column(
        children: [
          // Progress indicator
          _buildProgressIndicator(),
          
          const SizedBox(height: AppConstants.paddingL),
          
          // Step title
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppConstants.paddingL),
            child: Text(
              _stepTitles[_currentStep],
              style: AppConstants.headingLarge.copyWith(
                color: AppConstants.primaryPurple,
              ),
              textAlign: TextAlign.center,
            ),
          ),
          
          const SizedBox(height: AppConstants.paddingL),
          
          // Onboarding pages
          Expanded(
            child: PageView(
              controller: _pageController,
              physics: const NeverScrollableScrollPhysics(),
              children: [
                SpotifyConnectionScreen(onNext: _nextStep, onSkip: _skipStep),
                ProfileSetupScreen(onNext: _nextStep),
                GenreSelectionScreen(onNext: _nextStep),
                LocationPermissionScreen(onNext: _nextStep),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProgressIndicator() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppConstants.paddingL),
      child: Row(
        children: List.generate(4, (index) {
          final isActive = index <= _currentStep;
          final isCompleted = index < _currentStep;
          
          return Expanded(
            child: Container(
              margin: EdgeInsets.only(
                right: index < 3 ? AppConstants.paddingS : 0,
              ),
              child: Row(
                children: [
                  // Step circle
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: isCompleted 
                          ? AppConstants.primaryPurple
                          : isActive 
                              ? AppConstants.primaryPurple
                              : AppConstants.borderColor,
                      shape: BoxShape.circle,
                    ),
                    child: isCompleted
                        ? const Icon(
                            Icons.check,
                            color: Colors.white,
                            size: 18,
                          )
                        : Center(
                            child: Text(
                              '${index + 1}',
                              style: AppConstants.bodySmall.copyWith(
                                color: isActive ? Colors.white : AppConstants.lightTextColor,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                  ),
                  
                  // Progress line
                  if (index < 3)
                    Expanded(
                      child: Container(
                        height: 2,
                        margin: const EdgeInsets.symmetric(horizontal: AppConstants.paddingS),
                        decoration: BoxDecoration(
                          color: isCompleted 
                              ? AppConstants.primaryPurple
                              : AppConstants.borderColor,
                          borderRadius: BorderRadius.circular(1),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          );
        }),
      ),
    );
  }
}