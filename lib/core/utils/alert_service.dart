import 'package:flutter/material.dart';
import 'dart:ui';

enum AlertType { success, error, warning, info, loading }

class AlertService {
  static OverlayEntry? _currentOverlay;
  static bool _isShowing = false;

  /// Show a modern alert with blur effect and smooth animations
  static void showAlert(
    BuildContext context, {
    required AlertType type,
    required String message,
    String? title,
    Duration? duration,
    VoidCallback? onTap,
    List<AlertAction>? actions,
  }) {
    if (_isShowing) {
      hideCurrentAlert();
    }

    _isShowing = true;

    final overlay = Overlay.of(context);
    _currentOverlay = OverlayEntry(
      builder:
          (context) => _ModernAlert(
            type: type,
            message: message,
            title: title,
            duration: duration,
            onTap: onTap,
            actions: actions,
            onDismiss: hideCurrentAlert,
          ),
    );

    overlay.insert(_currentOverlay!);

    // Auto-dismiss after duration (if specified)
    if (duration != null && type != AlertType.loading) {
      Future.delayed(duration, () {
        hideCurrentAlert();
      });
    }
  }

  /// Show success message
  static void showSuccess(
    BuildContext context, {
    required String message,
    String? title,
    Duration duration = const Duration(seconds: 4),
    VoidCallback? onTap,
  }) {
    showAlert(
      context,
      type: AlertType.success,
      message: message,
      title: title ?? 'Éxito',
      duration: duration,
      onTap: onTap,
    );
  }

  /// Show error message
  static void showError(
    BuildContext context, {
    required String message,
    String? title,
    Duration duration = const Duration(seconds: 6),
    VoidCallback? onTap,
    List<AlertAction>? actions,
  }) {
    showAlert(
      context,
      type: AlertType.error,
      message: message,
      title: title ?? 'Error',
      duration: duration,
      onTap: onTap,
      actions: actions,
    );
  }

  /// Show warning message
  static void showWarning(
    BuildContext context, {
    required String message,
    String? title,
    Duration duration = const Duration(seconds: 5),
    VoidCallback? onTap,
  }) {
    showAlert(
      context,
      type: AlertType.warning,
      message: message,
      title: title ?? 'Advertencia',
      duration: duration,
      onTap: onTap,
    );
  }

  /// Show info message
  static void showInfo(
    BuildContext context, {
    required String message,
    String? title,
    Duration duration = const Duration(seconds: 4),
    VoidCallback? onTap,
  }) {
    showAlert(
      context,
      type: AlertType.info,
      message: message,
      title: title ?? 'Información',
      duration: duration,
      onTap: onTap,
    );
  }

  /// Show loading message
  static void showLoading(
    BuildContext context, {
    required String message,
    String? title,
  }) {
    showAlert(
      context,
      type: AlertType.loading,
      message: message,
      title: title ?? 'Cargando...',
    );
  }

  /// Show confirmation dialog
  static void showConfirmation(
    BuildContext context, {
    required String message,
    String? title,
    required VoidCallback onConfirm,
    VoidCallback? onCancel,
    String confirmText = 'Confirmar',
    String cancelText = 'Cancelar',
  }) {
    showAlert(
      context,
      type: AlertType.warning,
      message: message,
      title: title ?? 'Confirmación',
      actions: [
        AlertAction(
          text: cancelText,
          onPressed: onCancel ?? hideCurrentAlert,
          isDestructive: false,
        ),
        AlertAction(
          text: confirmText,
          onPressed: () {
            hideCurrentAlert();
            onConfirm();
          },
          isDestructive: true,
        ),
      ],
    );
  }

  /// Hide current alert
  static void hideCurrentAlert() {
    if (_currentOverlay != null && _isShowing) {
      _currentOverlay!.remove();
      _currentOverlay = null;
      _isShowing = false;
    }
  }
}

class AlertAction {
  final String text;
  final VoidCallback onPressed;
  final bool isDestructive;

  const AlertAction({
    required this.text,
    required this.onPressed,
    this.isDestructive = false,
  });
}

class _ModernAlert extends StatefulWidget {
  final AlertType type;
  final String message;
  final String? title;
  final Duration? duration;
  final VoidCallback? onTap;
  final List<AlertAction>? actions;
  final VoidCallback onDismiss;

  const _ModernAlert({
    required this.type,
    required this.message,
    this.title,
    this.duration,
    this.onTap,
    this.actions,
    required this.onDismiss,
  });

  @override
  State<_ModernAlert> createState() => _ModernAlertState();
}

class _ModernAlertState extends State<_ModernAlert>
    with TickerProviderStateMixin {
  late AnimationController _fadeController;
  late AnimationController _slideController;
  late AnimationController _scaleController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();

    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );

    _slideController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );

    _scaleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 350),
    );

    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _fadeController, curve: Curves.easeOut));

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, -1),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(parent: _slideController, curve: Curves.elasticOut),
    );

    _scaleAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _scaleController, curve: Curves.elasticOut),
    );

    // Start animations
    _fadeController.forward();
    _slideController.forward();
    _scaleController.forward();
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _slideController.dispose();
    _scaleController.dispose();
    super.dispose();
  }

  Future<void> _dismiss() async {
    await Future.wait([
      _fadeController.reverse(),
      _slideController.reverse(),
      _scaleController.reverse(),
    ]);
    widget.onDismiss();
  }

  Color _getColor() {
    switch (widget.type) {
      case AlertType.success:
        return Colors.green;
      case AlertType.error:
        return Colors.red;
      case AlertType.warning:
        return Colors.orange;
      case AlertType.info:
        return Colors.blue;
      case AlertType.loading:
        return const Color(0xFF413D60);
    }
  }

  IconData _getIcon() {
    switch (widget.type) {
      case AlertType.success:
        return Icons.check_circle;
      case AlertType.error:
        return Icons.error;
      case AlertType.warning:
        return Icons.warning;
      case AlertType.info:
        return Icons.info;
      case AlertType.loading:
        return Icons.hourglass_empty;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDialog = widget.actions != null && widget.actions!.isNotEmpty;

    return AnimatedBuilder(
      animation: _fadeAnimation,
      builder: (context, child) {
        return Stack(
          children: [
            // Blur background
            Positioned.fill(
              child: BackdropFilter(
                filter: ImageFilter.blur(
                  sigmaX: _fadeAnimation.value * 10,
                  sigmaY: _fadeAnimation.value * 10,
                ),
                child: Container(
                  color: Colors.black.withOpacity(_fadeAnimation.value * 0.3),
                ),
              ),
            ),

            // Alert content
            if (isDialog) _buildDialog() else _buildToast(),
          ],
        );
      },
    );
  }

  Widget _buildToast() {
    return SafeArea(
      child: Align(
        alignment: Alignment.topCenter,
        child: SlideTransition(
          position: _slideAnimation,
          child: ScaleTransition(
            scale: _scaleAnimation,
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              constraints: const BoxConstraints(maxWidth: 500),
              child: Material(
                color: Colors.transparent,
                child: GestureDetector(
                  onTap: widget.onTap ?? _dismiss,
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: _getColor().withOpacity(0.3),
                        width: 1,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: _getColor().withOpacity(0.2),
                          blurRadius: 20,
                          offset: const Offset(0, 8),
                          spreadRadius: 0,
                        ),
                        BoxShadow(
                          color: Colors.black.withOpacity(0.1),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                          spreadRadius: 0,
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        // Icon with animated background
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: _getColor().withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child:
                              widget.type == AlertType.loading
                                  ? SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      valueColor: AlwaysStoppedAnimation<Color>(
                                        _getColor(),
                                      ),
                                    ),
                                  )
                                  : Icon(
                                    _getIcon(),
                                    color: _getColor(),
                                    size: 20,
                                  ),
                        ),
                        const SizedBox(width: 12),

                        // Content
                        Expanded(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (widget.title != null) ...[
                                Text(
                                  widget.title!,
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: _getColor(),
                                  ),
                                ),
                                const SizedBox(height: 2),
                              ],
                              Text(
                                widget.message,
                                style: const TextStyle(
                                  fontSize: 13,
                                  color: Color(0xFF666666),
                                  height: 1.3,
                                ),
                              ),
                            ],
                          ),
                        ),

                        // Dismiss button (only if not loading)
                        if (widget.type != AlertType.loading) ...[
                          const SizedBox(width: 8),
                          GestureDetector(
                            onTap: _dismiss,
                            child: Container(
                              padding: const EdgeInsets.all(4),
                              decoration: BoxDecoration(
                                color: Colors.grey.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Icon(
                                Icons.close,
                                color: Colors.grey[600],
                                size: 16,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDialog() {
    return Center(
      child: ScaleTransition(
        scale: _scaleAnimation,
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 24),
          constraints: const BoxConstraints(maxWidth: 400),
          child: Material(
            color: Colors.transparent,
            child: Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.2),
                    blurRadius: 30,
                    offset: const Offset(0, 16),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Icon
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: _getColor().withOpacity(0.1),
                      borderRadius: BorderRadius.circular(50),
                    ),
                    child: Icon(_getIcon(), color: _getColor(), size: 32),
                  ),
                  const SizedBox(height: 16),

                  // Title
                  if (widget.title != null) ...[
                    Text(
                      widget.title!,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: _getColor(),
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                  ],

                  // Message
                  Text(
                    widget.message,
                    style: const TextStyle(
                      fontSize: 14,
                      color: Color(0xFF666666),
                      height: 1.4,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 24),

                  // Actions
                  if (widget.actions != null && widget.actions!.isNotEmpty) ...[
                    Row(
                      children:
                          widget.actions!.asMap().entries.map((entry) {
                            final index = entry.key;
                            final action = entry.value;

                            return Expanded(
                              child: Container(
                                margin: EdgeInsets.only(
                                  left: index > 0 ? 8 : 0,
                                ),
                                child: ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor:
                                        action.isDestructive
                                            ? _getColor()
                                            : Colors.grey[100],
                                    foregroundColor:
                                        action.isDestructive
                                            ? Colors.white
                                            : Colors.grey[700],
                                    elevation: 0,
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 12,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                  ),
                                  onPressed: action.onPressed,
                                  child: Text(
                                    action.text,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
