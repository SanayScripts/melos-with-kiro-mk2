/// Enum for password strength levels
enum PasswordStrength { weak, fair, good, strong }

class ValidationUtils {
  // Email validation
  static bool isValidEmail(String email) {
    if (email.isEmpty) return false;
    
    final emailRegex = RegExp(
      r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$'
    );
    return emailRegex.hasMatch(email);
  }

  // Password validation
  static bool isValidPassword(String password) {
    // At least 6 characters
    return password.length >= 6;
  }

  // Display name validation
  static bool isValidDisplayName(String displayName) {
    return displayName.isNotEmpty && 
           displayName.length <= 50 &&
           displayName.trim().isNotEmpty;
  }

  // Bio validation
  static bool isValidBio(String bio) {
    return bio.length <= 500;
  }

  // City validation
  static bool isValidCity(String city) {
    return city.isNotEmpty && 
           city.length <= 100 &&
           city.trim().isNotEmpty;
  }

  // Genre validation (exactly 3 genres required)
  static bool isValidGenreSelection(List<String> genres) {
    return genres.length == 3 && 
           genres.every((genre) => genre.isNotEmpty);
  }

  // Community name validation
  static bool isValidCommunityName(String name) {
    return name.isNotEmpty && 
           name.length <= 50 &&
           name.trim().isNotEmpty;
  }

  // Community description validation
  static bool isValidCommunityDescription(String description) {
    return description.isNotEmpty && 
           description.length <= 300 &&
           description.trim().isNotEmpty;
  }

  // Community genre validation (exactly 2 genres required)
  static bool isValidCommunityGenres(List<String> genres) {
    return genres.length == 2 && 
           genres.every((genre) => genre.isNotEmpty);
  }

  // Message text validation
  static bool isValidMessageText(String text) {
    return text.isNotEmpty && 
           text.length <= 500 &&
           text.trim().isNotEmpty;
  }

  // Post text validation
  static bool isValidPostText(String text) {
    return text.isNotEmpty && 
           text.length <= 300 &&
           text.trim().isNotEmpty;
  }

  // Get validation error message for email
  static String? getEmailError(String? email) {
    if (email == null || email.isEmpty) return 'Email is required';
    if (!isValidEmail(email)) return 'Please enter a valid email address';
    return null;
  }

  // Get validation error message for password
  static String? getPasswordError(String? password) {
    if (password == null || password.isEmpty) return 'Password is required';
    if (!isValidPassword(password)) return 'Password must be at least 6 characters';
    return null;
  }

  // Get validation error message for display name
  static String? getDisplayNameError(String? displayName) {
    if (displayName == null || displayName.isEmpty) return 'Name is required';
    if (displayName.length > 50) return 'Name must be 50 characters or less';
    if (displayName.trim().isEmpty) return 'Name cannot be only spaces';
    return null;
  }

  // Get validation error message for bio
  static String? getBioError(String? bio) {
    if (bio == null || bio.isEmpty) return null; // Bio is optional
    if (bio.length > 500) return 'Bio must be 500 characters or less';
    return null;
  }

  // Get validation error message for city
  static String? getCityError(String? city) {
    if (city == null || city.isEmpty) return 'City is required';
    if (city.length > 100) return 'City name must be 100 characters or less';
    if (city.trim().isEmpty) return 'City cannot be only spaces';
    return null;
  }

  // Get validation error message for genre selection
  static String? getGenreSelectionError(List<String> genres) {
    if (genres.length < 3) return 'Please select exactly 3 genres';
    if (genres.length > 3) return 'Please select only 3 genres';
    return null;
  }

  // Get validation error message for community name
  static String? getCommunityNameError(String name) {
    if (name.isEmpty) return 'Community name is required';
    if (name.length > 50) return 'Community name must be 50 characters or less';
    if (name.trim().isEmpty) return 'Community name cannot be only spaces';
    return null;
  }

  // Get validation error message for community description
  static String? getCommunityDescriptionError(String description) {
    if (description.isEmpty) return 'Description is required';
    if (description.length > 300) return 'Description must be 300 characters or less';
    if (description.trim().isEmpty) return 'Description cannot be only spaces';
    return null;
  }

  // Get validation error message for community genres
  static String? getCommunityGenresError(List<String> genres) {
    if (genres.length < 2) return 'Please select exactly 2 genres';
    if (genres.length > 2) return 'Please select only 2 genres';
    return null;
  }

  // Get validation error message for message text
  static String? getMessageTextError(String text) {
    if (text.isEmpty) return 'Message cannot be empty';
    if (text.length > 500) return 'Message must be 500 characters or less';
    if (text.trim().isEmpty) return 'Message cannot be only spaces';
    return null;
  }

  // Get validation error message for post text
  static String? getPostTextError(String text) {
    if (text.isEmpty) return 'Post cannot be empty';
    if (text.length > 300) return 'Post must be 300 characters or less';
    if (text.trim().isEmpty) return 'Post cannot be only spaces';
    return null;
  }

  // Get password strength
  static PasswordStrength getPasswordStrength(String password) {
    if (password.length < 6) return PasswordStrength.weak;
    
    int score = 0;
    
    // Length check
    if (password.length >= 8) score++;
    if (password.length >= 12) score++;
    
    // Character variety checks
    if (password.contains(RegExp(r'[a-z]'))) score++; // lowercase
    if (password.contains(RegExp(r'[A-Z]'))) score++; // uppercase
    if (password.contains(RegExp(r'[0-9]'))) score++; // numbers
    if (password.contains(RegExp(r'[!@#$%^&*(),.?":{}|<>]'))) score++; // symbols
    
    // Return strength based on score
    if (score <= 2) return PasswordStrength.weak;
    if (score <= 3) return PasswordStrength.fair;
    if (score <= 4) return PasswordStrength.good;
    return PasswordStrength.strong;
  }

  // Enhanced password validation with strength requirement
  static String? getEnhancedPasswordError(String password, {PasswordStrength minStrength = PasswordStrength.fair}) {
    if (password.isEmpty) return 'Password is required';
    if (password.length < 6) return 'Password must be at least 6 characters';
    
    final strength = getPasswordStrength(password);
    final strengthIndex = PasswordStrength.values.indexOf(strength);
    final minStrengthIndex = PasswordStrength.values.indexOf(minStrength);
    
    if (strengthIndex < minStrengthIndex) {
      switch (minStrength) {
        case PasswordStrength.fair:
          return 'Password is too weak. Add more characters or variety.';
        case PasswordStrength.good:
          return 'Password needs to be stronger. Use uppercase, lowercase, numbers, and symbols.';
        case PasswordStrength.strong:
          return 'Password must be very strong. Use 12+ characters with variety.';
        case PasswordStrength.weak:
          break;
      }
    }
    
    return null;
  }
}