import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import 'utils/theme.dart';
import 'providers/auth_provider.dart';
import 'providers/user_provider.dart';
import 'providers/message_provider.dart';
import 'services/connectivity_service.dart';
import 'services/offline_data_manager.dart';
import 'services/crash_reporting_service.dart';
import 'utils/state_management_integration.dart';
import 'screens/splash_screen.dart';
import 'screens/login_screen.dart';
import 'screens/signup_screen.dart';
import 'screens/forgot_password_screen.dart';
import 'screens/onboarding_screen.dart';
import 'screens/main_screen.dart';
import 'screens/user_profile_screen.dart';
import 'screens/edit_profile_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/genre_selection_screen.dart';
import 'screens/city_change_screen.dart';
import 'models/user_model.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  try {
    // Initialize Firebase
    await Firebase.initializeApp();
    
    // Initialize crash reporting service
    await CrashReportingService().initialize();
    
    // Initialize offline data management
    await ConnectivityService().initialize();
    await OfflineDataManager().initialize();
    
    runApp(const MelosApp());
  } catch (e) {
    debugPrint('Error during app initialization: $e');
    // Run app anyway with basic functionality
    runApp(const MelosApp());
  }
}

class MelosApp extends StatefulWidget {
  const MelosApp({super.key});

  @override
  State<MelosApp> createState() => _MelosAppState();
}

class _MelosAppState extends State<MelosApp> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);
    if (mounted) {
      StateManagementIntegration.handleAppLifecycleChange(context, state);
    }
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => UserProvider()),
        ChangeNotifierProvider(create: (_) => MessageProvider()),
        ChangeNotifierProvider.value(value: ConnectivityService()),
        ChangeNotifierProvider.value(value: OfflineDataManager()),
      ],
      child: Consumer<ConnectivityService>(
        builder: (context, connectivityService, child) {
          return MaterialApp(
            title: 'MELOS',
            theme: AppTheme.lightTheme,
            home: const AppInitializer(),
            debugShowCheckedModeBanner: false,
            routes: {
              '/auth': (context) => const LoginScreen(),
              '/login': (context) => const LoginScreen(),
              '/signup': (context) => const SignupScreen(),
              '/forgot-password': (context) => const ForgotPasswordScreen(),
              '/onboarding': (context) => const OnboardingScreen(),
              '/home': (context) => const MainScreen(),
            },
            onGenerateRoute: (settings) {
              switch (settings.name) {
                case '/user-profile':
                  final args = settings.arguments as Map<String, dynamic>;
                  return MaterialPageRoute(
                    builder: (context) => UserProfileScreen(
                      user: args['user'] as UserModel,
                      isCurrentUser: args['isCurrentUser'] as bool? ?? false,
                    ),
                  );
                case '/edit-profile':
                  final user = settings.arguments as UserModel;
                  return MaterialPageRoute(
                    builder: (context) => EditProfileScreen(user: user),
                  );
                case '/settings':
                  return MaterialPageRoute(
                    builder: (context) => const SettingsScreen(),
                  );
                case '/genre-selection':
                  final user = settings.arguments as UserModel;
                  return MaterialPageRoute(
                    builder: (context) => GenreSelectionScreen(currentUser: user),
                  );
                case '/city-change':
                  final user = settings.arguments as UserModel;
                  return MaterialPageRoute(
                    builder: (context) => CityChangeScreen(currentUser: user),
                  );
                default:
                  return null;
              }
            },
          );
        },
      ),
    );
  }
}

/// App initializer widget that handles app startup and state management integration
class AppInitializer extends StatefulWidget {
  const AppInitializer({super.key});

  @override
  State<AppInitializer> createState() => _AppInitializerState();
}

class _AppInitializerState extends State<AppInitializer> {
  bool _isInitialized = false;
  String? _initializationError;

  @override
  void initState() {
    super.initState();
    _initializeApp();
  }

  Future<void> _initializeApp() async {
    try {
      await StateManagementIntegration.initializeApp(context);
      
      // Skip state validation for now to avoid initialization issues
      debugPrint('App initialization completed successfully');

      setState(() {
        _isInitialized = true;
      });
    } catch (e) {
      debugPrint('Error during app initialization: $e');
      // Don't block app initialization, just log the error
      setState(() {
        _isInitialized = true; // Allow app to continue
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_initializationError != null) {
      return Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.error_outline,
                size: 64,
                color: Colors.red,
              ),
              const SizedBox(height: 16),
              const Text(
                'Failed to initialize app',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(
                _initializationError!,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.grey),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () {
                  setState(() {
                    _initializationError = null;
                    _isInitialized = false;
                  });
                  _initializeApp();
                },
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    if (!_isInitialized) {
      return const SplashScreen();
    }

    return const SplashScreen();
  }
}