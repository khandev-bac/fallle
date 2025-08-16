import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

enum ButtonSize { small, medium, large }

class Custombutton extends StatefulWidget {
  final VoidCallback onPressed;
  final double borderRedius;
  final String text;
  final Color textColor;
  final double? width;
  final double? height;
  final Duration animationDuration;
  final ButtonSize size;
  final Color backgroundColor;
  final bool enabled;
  const Custombutton({
    super.key,
    required this.onPressed,
    required this.borderRedius,
    required this.text,
    required this.textColor,
    this.width,
    this.height,

    required this.size,
    required this.animationDuration,
    required this.enabled,
    required this.backgroundColor,
  });

  @override
  State<Custombutton> createState() => _CustombuttonState();
}

class _CustombuttonState extends State<Custombutton>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _elevationAnimation;
  late Animation<double> _scaleAnimation;
  bool isPresssed = false;
  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: widget.animationDuration,
    );
    _elevationAnimation = Tween<double>(begin: 4.0, end: 16.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.elasticOut),
    );

    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.95).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _handleTapDown(TapDownDetails details) {
    if (widget.enabled) {
      HapticFeedback.heavyImpact(); // ✅ optional immediate feedback
      _animationController.forward(); // Start shrink animation
      widget.onPressed(); // ✅ run callback immediately
    }
  }

  void _handleTapUp(TapUpDetails details) {
    if (widget.enabled) {
      _animationController.reverse();
    }
  }

  void _handleTapCancel() {
    if (widget.enabled) {
      _animationController.reverse();
    }
  }

  void _handleTapEnd() {
    setState(() {
      isPresssed = false;
    });
    _animationController.reverse();
    widget.onPressed();
  }

  EdgeInsetsGeometry _getPadding() {
    switch (widget.size) {
      case ButtonSize.small:
        return EdgeInsets.symmetric(horizontal: 16, vertical: 8);
      case ButtonSize.medium:
        return EdgeInsets.symmetric(horizontal: 24, vertical: 12);
      case ButtonSize.large:
        return EdgeInsets.symmetric(horizontal: 32, vertical: 16);
    }
  }

  double _getFontSize() {
    switch (widget.size) {
      case ButtonSize.small:
        return 12;
      case ButtonSize.medium:
        return 16;
      case ButtonSize.large:
        return 18;
    }
  }

  double _getBorderRadius() {
    return widget.borderRedius;

    switch (widget.size) {
      case ButtonSize.small:
        return 8;
      case ButtonSize.medium:
        return 12;
      case ButtonSize.large:
        return 16;
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: _handleTapDown,
      onTapUp: _handleTapUp,
      onTapCancel: _handleTapCancel,
      child: AnimatedBuilder(
        animation: _animationController,
        builder: (context, child) {
          return Transform.scale(
            scale: _scaleAnimation.value,
            child: SizedBox(
              width: widget.width ?? MediaQuery.of(context).size.width * 0.8,
              height: widget.height ?? 50,
              child: Material(
                elevation: _elevationAnimation.value,
                borderRadius: BorderRadius.circular(_getBorderRadius()),
                color: widget.enabled
                    ? widget.backgroundColor
                    : widget.backgroundColor.withOpacity(0.5),
                child: Container(
                  padding: _getPadding(),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(_getBorderRadius()),
                  ),
                  child: Center(
                    child: Text(
                      widget.text,
                      style: TextStyle(
                        color: widget.enabled
                            ? widget.textColor
                            : widget.textColor.withOpacity(0.5),
                        fontSize: _getFontSize(),
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
