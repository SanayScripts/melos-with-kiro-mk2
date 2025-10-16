import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../utils/constants.dart';
import '../utils/validation_utils.dart';
import '../utils/animation_utils.dart';

/// Enhanced text field with real-time validation and animations
class ValidatedTextField extends StatefulWidget {
  final String label;
  final String? hint;
  final TextEditingController controller;
  final String? Function(String?)? validator;
  final TextInputType keyboardType;
  final bool obscureText;
  final Widget? prefixIcon;
  final Widget? suffixIcon;
  final int? maxLength;
  final int maxLines;
  final bool enabled;
  final VoidCallback? onTap;
  final Function(String)? onChanged;
  final bool showValidationIcon;
  final bool validateOnChange;
  final List<TextInputFormatter>? inputFormatters;
  final FocusNode? focusNode;

  const ValidatedTextField({
    super.key,
    required this.label,
    this.hint,
    required this.controller,
    this.validator,
    this.keyboardType = TextInputType.text,
    this.obscureText = false,
    this.prefixIcon,
    this.suffixIcon,
    this.maxLength,
    this.maxLines = 1,
    this.enabled = true,
    this.onTap,
    this.onChanged,
    this.showValidationIcon = true,
    this.validateOnChange = true,
    this.inputFormatters,
    this.focusNode,
  });

  @override
  State<ValidatedTextField> createState() => _ValidatedTextFieldState();
}

class _ValidatedTextFieldState extends State<ValidatedTextField>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _shakeAnimation;
  late Animation<Color?> _borderColorAnimation;
  
  String? _errorMessage;
  bool _isValid = true;
  bool _hasBeenFocused = false;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );
    
    _shakeAnimation = Tween<double>(
      begin: 0,
      end: 10,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.elasticIn,
    ));

    _borderColorAnimation = ColorTween(
      begin: AppConstants.borderColor,
      end: AppConstants.errorColor,
    ).animate(_animationController);

    widget.controller.addListener(_onTextChanged);
  }

  @override
  void dispose() {
    _animationController.dispose();
    widget.controller.removeListener(_onTextChanged);
    super.dispose();
  }

  void _onTextChanged() {
    if (widget.validateOnChange && _hasBeenFocused) {
      _validateField();
    }
    widget.onChanged?.call(widget.controller.text);
  }

  void _validateField() {
    if (widget.validator != null) {
      final error = widget.validator!(widget.controller.text);
      setState(() {
        _errorMessage = error;
        _isValid = error == null;
      });

      if (!_isValid) {
        _animationController.forward().then((_) {
          _animationController.reverse();
        });
      }
    }
  }

  void _onFocusChange(bool hasFocus) {
    if (hasFocus) {
      _hasBeenFocused = true;
    } else if (_hasBeenFocused) {
      _validateField();
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _shakeAnimation,
      builder: (context, child) {
        return Transform.translate(
          offset: Offset(_shakeAnimation.value, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Focus(
                onFocusChange: _onFocusChange,
                child: TextFormField(
                  controller: widget.controller,
                  focusNode: widget.focusNode,
                  validator: widget.validator,
                  keyboardType: widget.keyboardType,
                  obscureText: widget.obscureText,
                  maxLength: widget.maxLength,
                  maxLines: widget.maxLines,
                  enabled: widget.enabled,
                  onTap: widget.onTap,
                  inputFormatters: widget.inputFormatters,
                  decoration: InputDecoration(
                    labelText: widget.label,
                    hintText: widget.hint,
                    prefixIcon: widget.prefixIcon,
                    suffixIcon: _buildSuffixIcon(),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppConstants.radiusM),
                      borderSide: BorderSide(
                        color: _isValid ? AppConstants.borderColor : AppConstants.errorColor,
                      ),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppConstants.radiusM),
                      borderSide: BorderSide(
                        color: _isValid ? AppConstants.borderColor : AppConstants.errorColor,
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppConstants.radiusM),
                      borderSide: BorderSide(
                        color: _isValid ? AppConstants.primaryPurple : AppConstants.errorColor,
                        width: 2,
                      ),
                    ),
                    errorBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppConstants.radiusM),
                      borderSide: const BorderSide(
                        color: AppConstants.errorColor,
                        width: 2,
                      ),
                    ),
                    focusedErrorBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppConstants.radiusM),
                      borderSide: const BorderSide(
                        color: AppConstants.errorColor,
                        width: 2,
                      ),
                    ),
                    counterText: '', // Hide character counter
                  ),
                ),
              ),
              
              // Error message with animation
              AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                height: _errorMessage != null ? 24 : 0,
                child: AnimatedOpacity(
                  duration: const Duration(milliseconds: 300),
                  opacity: _errorMessage != null ? 1.0 : 0.0,
                  child: _errorMessage != null
                      ? Padding(
                          padding: const EdgeInsets.only(
                            top: AppConstants.paddingXS,
                            left: AppConstants.paddingS,
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.error_outline,
                                size: 16,
                                color: AppConstants.errorColor,
                              ),
                              const SizedBox(width: AppConstants.paddingXS),
                              Expanded(
                                child: Text(
                                  _errorMessage!,
                                  style: AppConstants.caption.copyWith(
                                    color: AppConstants.errorColor,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        )
                      : const SizedBox.shrink(),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget? _buildSuffixIcon() {
    if (!widget.showValidationIcon) {
      return widget.suffixIcon;
    }

    Widget? validationIcon;
    if (_hasBeenFocused && widget.controller.text.isNotEmpty) {
      validationIcon = AnimatedSwitcher(
        duration: const Duration(milliseconds: 300),
        child: _isValid
            ? const Icon(
                Icons.check_circle,
                color: AppConstants.successColor,
                key: ValueKey('success'),
              )
            : const Icon(
                Icons.error,
                color: AppConstants.errorColor,
                key: ValueKey('error'),
              ),
      );
    }

    if (widget.suffixIcon != null && validationIcon != null) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          validationIcon,
          const SizedBox(width: AppConstants.paddingXS),
          widget.suffixIcon!,
        ],
      );
    }

    return validationIcon ?? widget.suffixIcon;
  }
}

/// Password field with strength indicator
class PasswordField extends StatefulWidget {
  final String label;
  final TextEditingController controller;
  final String? Function(String?)? validator;
  final bool showStrengthIndicator;
  final Function(String)? onChanged;

  const PasswordField({
    super.key,
    required this.label,
    required this.controller,
    this.validator,
    this.showStrengthIndicator = true,
    this.onChanged,
  });

  @override
  State<PasswordField> createState() => _PasswordFieldState();
}

class _PasswordFieldState extends State<PasswordField> {
  bool _obscureText = true;
  PasswordStrength _strength = PasswordStrength.weak;

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_onPasswordChanged);
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onPasswordChanged);
    super.dispose();
  }

  void _onPasswordChanged() {
    setState(() {
      _strength = ValidationUtils.getPasswordStrength(widget.controller.text);
    });
    widget.onChanged?.call(widget.controller.text);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ValidatedTextField(
          label: widget.label,
          controller: widget.controller,
          validator: widget.validator,
          obscureText: _obscureText,
          prefixIcon: const Icon(Icons.lock_outline),
          suffixIcon: IconButton(
            icon: Icon(
              _obscureText ? Icons.visibility : Icons.visibility_off,
            ),
            onPressed: () {
              setState(() {
                _obscureText = !_obscureText;
              });
            },
          ),
          showValidationIcon: false,
        ),
        
        if (widget.showStrengthIndicator && widget.controller.text.isNotEmpty) ...[
          const SizedBox(height: AppConstants.paddingS),
          _buildStrengthIndicator(),
        ],
      ],
    );
  }

  Widget _buildStrengthIndicator() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Password Strength',
          style: AppConstants.caption,
        ),
        const SizedBox(height: AppConstants.paddingXS),
        
        // Strength bars
        Row(
          children: List.generate(4, (index) {
            Color barColor;
            bool isActive = false;
            
            switch (_strength) {
              case PasswordStrength.weak:
                barColor = AppConstants.errorColor;
                isActive = index == 0;
                break;
              case PasswordStrength.fair:
                barColor = Colors.orange;
                isActive = index <= 1;
                break;
              case PasswordStrength.good:
                barColor = Colors.yellow[700]!;
                isActive = index <= 2;
                break;
              case PasswordStrength.strong:
                barColor = AppConstants.successColor;
                isActive = true;
                break;
            }
            
            return Expanded(
              child: Container(
                height: 4,
                margin: EdgeInsets.only(
                  right: index < 3 ? AppConstants.paddingXS : 0,
                ),
                decoration: BoxDecoration(
                  color: isActive ? barColor : AppConstants.surfaceColor,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            );
          }),
        ),
        
        const SizedBox(height: AppConstants.paddingXS),
        Text(
          _getStrengthText(),
          style: AppConstants.caption.copyWith(
            color: _getStrengthColor(),
          ),
        ),
      ],
    );
  }

  String _getStrengthText() {
    switch (_strength) {
      case PasswordStrength.weak:
        return 'Weak - Add more characters, numbers, and symbols';
      case PasswordStrength.fair:
        return 'Fair - Add symbols and mix case';
      case PasswordStrength.good:
        return 'Good - Almost there!';
      case PasswordStrength.strong:
        return 'Strong - Great password!';
    }
  }

  Color _getStrengthColor() {
    switch (_strength) {
      case PasswordStrength.weak:
        return AppConstants.errorColor;
      case PasswordStrength.fair:
        return Colors.orange;
      case PasswordStrength.good:
        return Colors.yellow[700]!;
      case PasswordStrength.strong:
        return AppConstants.successColor;
    }
  }
}

/// Form validation summary widget
class FormValidationSummary extends StatelessWidget {
  final List<String> errors;
  final VoidCallback? onDismiss;

  const FormValidationSummary({
    super.key,
    required this.errors,
    this.onDismiss,
  });

  @override
  Widget build(BuildContext context) {
    if (errors.isEmpty) return const SizedBox.shrink();

    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      margin: const EdgeInsets.only(bottom: AppConstants.paddingM),
      padding: const EdgeInsets.all(AppConstants.paddingM),
      decoration: BoxDecoration(
        color: AppConstants.errorColor.withOpacity(0.1),
        border: Border.all(color: AppConstants.errorColor),
        borderRadius: BorderRadius.circular(AppConstants.radiusM),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.error_outline,
                color: AppConstants.errorColor,
                size: 20,
              ),
              const SizedBox(width: AppConstants.paddingS),
              const Expanded(
                child: Text(
                  'Please fix the following errors:',
                  style: TextStyle(
                    color: AppConstants.errorColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              if (onDismiss != null)
                IconButton(
                  icon: const Icon(
                    Icons.close,
                    color: AppConstants.errorColor,
                    size: 20,
                  ),
                  onPressed: onDismiss,
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
            ],
          ),
          const SizedBox(height: AppConstants.paddingS),
          ...errors.map((error) => Padding(
            padding: const EdgeInsets.only(bottom: AppConstants.paddingXS),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  '• ',
                  style: TextStyle(color: AppConstants.errorColor),
                ),
                Expanded(
                  child: Text(
                    error,
                    style: const TextStyle(color: AppConstants.errorColor),
                  ),
                ),
              ],
            ),
          )),
        ],
      ),
    );
  }
}

/// Success feedback widget
class SuccessFeedback extends StatefulWidget {
  final String message;
  final VoidCallback? onDismiss;
  final Duration duration;

  const SuccessFeedback({
    super.key,
    required this.message,
    this.onDismiss,
    this.duration = const Duration(seconds: 3),
  });

  @override
  State<SuccessFeedback> createState() => _SuccessFeedbackState();
}

class _SuccessFeedbackState extends State<SuccessFeedback>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );
    _controller.forward();

    // Auto dismiss after duration
    Future.delayed(widget.duration, () {
      if (mounted) {
        widget.onDismiss?.call();
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimationUtils.fadeSlideIn(
      controller: _controller,
      child: Container(
        margin: const EdgeInsets.only(bottom: AppConstants.paddingM),
        padding: const EdgeInsets.all(AppConstants.paddingM),
        decoration: BoxDecoration(
          color: AppConstants.successColor.withOpacity(0.1),
          border: Border.all(color: AppConstants.successColor),
          borderRadius: BorderRadius.circular(AppConstants.radiusM),
        ),
        child: Row(
          children: [
            AnimationUtils.successAnimation(
              controller: _controller,
              color: AppConstants.successColor,
              size: 24,
            ),
            const SizedBox(width: AppConstants.paddingM),
            Expanded(
              child: Text(
                widget.message,
                style: const TextStyle(
                  color: AppConstants.successColor,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            if (widget.onDismiss != null)
              IconButton(
                icon: const Icon(
                  Icons.close,
                  color: AppConstants.successColor,
                  size: 20,
                ),
                onPressed: widget.onDismiss,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
              ),
          ],
        ),
      ),
    );
  }
}

/// Character counter with animation
class AnimatedCharacterCounter extends StatelessWidget {
  final int currentLength;
  final int maxLength;
  final TextStyle? style;

  const AnimatedCharacterCounter({
    super.key,
    required this.currentLength,
    required this.maxLength,
    this.style,
  });

  @override
  Widget build(BuildContext context) {
    final isNearLimit = currentLength > maxLength * 0.8;
    final isOverLimit = currentLength > maxLength;
    
    Color textColor;
    if (isOverLimit) {
      textColor = AppConstants.errorColor;
    } else if (isNearLimit) {
      textColor = Colors.orange;
    } else {
      textColor = AppConstants.secondaryTextColor;
    }

    return AnimatedDefaultTextStyle(
      duration: const Duration(milliseconds: 200),
      style: (style ?? AppConstants.caption).copyWith(color: textColor),
      child: Text('$currentLength/$maxLength'),
    );
  }
}