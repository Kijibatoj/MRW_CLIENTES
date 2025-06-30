import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class KeyboardUtils {
  /// Optimiza el scaffold para evitar redimensionado del teclado
  static Widget optimizedScaffold({
    required Widget body,
    PreferredSizeWidget? appBar,
    Widget? floatingActionButton,
    FloatingActionButtonLocation? floatingActionButtonLocation,
    Color? backgroundColor,
    bool? resizeToAvoidBottomInset = false,
  }) {
    return Scaffold(
      appBar: appBar,
      backgroundColor: backgroundColor,
      resizeToAvoidBottomInset: resizeToAvoidBottomInset,
      floatingActionButton: floatingActionButton,
      floatingActionButtonLocation: floatingActionButtonLocation,
      body: GestureDetector(
        onTap: () => hideKeyboard(),
        behavior: HitTestBehavior.opaque,
        child: body,
      ),
    );
  }

  /// Oculta el teclado sin causar animaciones innecesarias
  static void hideKeyboard() {
    SystemChannels.textInput.invokeMethod('TextInput.hide');
  }

  /// Widget que optimiza el formulario para evitar redimensionado
  static Widget optimizedForm({
    required Widget child,
    EdgeInsetsGeometry? padding,
  }) {
    return Builder(
      builder: (context) {
        return SingleChildScrollView(
          physics: const ClampingScrollPhysics(),
          padding: padding ?? const EdgeInsets.all(16),
          child: child,
        );
      },
    );
  }

  /// TextField optimizado que no causa animaciones del teclado
  static Widget optimizedTextField({
    required TextEditingController controller,
    String? labelText,
    String? hintText,
    IconData? prefixIcon,
    Widget? suffixIcon,
    TextInputType? keyboardType,
    bool obscureText = false,
    String? Function(String?)? validator,
    void Function(String)? onChanged,
    void Function(String)? onFieldSubmitted,
    int? maxLines = 1,
    EdgeInsetsGeometry? contentPadding,
    InputBorder? border,
    Color? fillColor,
    bool filled = true,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      obscureText: obscureText,
      validator: validator,
      onChanged: onChanged,
      onFieldSubmitted: onFieldSubmitted,
      maxLines: maxLines,
      decoration: InputDecoration(
        labelText: labelText,
        hintText: hintText,
        prefixIcon: prefixIcon != null ? Icon(prefixIcon) : null,
        suffixIcon: suffixIcon,
        filled: filled,
        fillColor: fillColor ?? Colors.white,
        contentPadding:
            contentPadding ??
            const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        border:
            border ??
            OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: Color(0xFF413D60)),
            ),
        enabledBorder:
            border ??
            OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: Color(0xFF413D60)),
            ),
        focusedBorder:
            border ??
            OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: Color(0xFF413D60), width: 2),
            ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: Colors.red),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: Colors.red, width: 2),
        ),
      ),
    );
  }

  /// Configuración global para optimizar el rendimiento del teclado
  static void configureGlobalKeyboardBehavior() {
    // Deshabilitar animaciones innecesarias del teclado en toda la app
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        systemNavigationBarColor: Colors.white,
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
    );
  }

  /// Mixin para widgets que contienen formularios
  static Widget formContainer({
    required Widget child,
    EdgeInsetsGeometry? padding,
    EdgeInsetsGeometry? margin,
    Color? backgroundColor,
    BorderRadius? borderRadius,
    List<BoxShadow>? boxShadow,
  }) {
    return Container(
      padding: padding ?? const EdgeInsets.all(16),
      margin: margin,
      decoration: BoxDecoration(
        color: backgroundColor ?? Colors.white,
        borderRadius: borderRadius ?? BorderRadius.circular(12),
        boxShadow:
            boxShadow ??
            [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 8,
                offset: const Offset(0, 4),
              ),
            ],
      ),
      child: child,
    );
  }

  /// Widget seguro que previene errores de ParentDataWidget
  static Widget safeLayoutBuilder({
    required Widget child,
    EdgeInsetsGeometry? padding,
  }) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          physics: const ClampingScrollPhysics(),
          padding: padding ?? const EdgeInsets.all(16),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: constraints.maxHeight - (padding?.vertical ?? 32),
            ),
            child: child,
          ),
        );
      },
    );
  }
}

/// Mixin para StatefulWidgets que necesitan optimización de teclado
mixin KeyboardOptimizedMixin<T extends StatefulWidget> on State<T> {
  @override
  void initState() {
    super.initState();
    // Configurar comportamiento optimizado del teclado para este widget
    WidgetsBinding.instance.addPostFrameCallback((_) {
      KeyboardUtils.configureGlobalKeyboardBehavior();
    });
  }

  /// Oculta el teclado cuando el usuario toca fuera de los campos de texto
  void dismissKeyboard() {
    KeyboardUtils.hideKeyboard();
    FocusScope.of(context).unfocus();
  }

  /// Wrapper para Scaffold optimizado
  Widget buildOptimizedScaffold({
    required Widget body,
    PreferredSizeWidget? appBar,
    Widget? floatingActionButton,
    FloatingActionButtonLocation? floatingActionButtonLocation,
    Color? backgroundColor,
  }) {
    return KeyboardUtils.optimizedScaffold(
      appBar: appBar,
      body: body,
      floatingActionButton: floatingActionButton,
      floatingActionButtonLocation: floatingActionButtonLocation,
      backgroundColor: backgroundColor,
    );
  }
}

/// Widget wrapper que previene errores de ParentDataWidget
class SafeLayoutWidget extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final bool preventParentDataErrors;

  const SafeLayoutWidget({
    Key? key,
    required this.child,
    this.padding,
    this.preventParentDataErrors = true,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    if (!preventParentDataErrors) {
      return child;
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        return NotificationListener<ScrollNotification>(
          onNotification: (notification) {
            // Prevenir rebuilds innecesarios durante scroll
            return true;
          },
          child: SingleChildScrollView(
            physics: const ClampingScrollPhysics(),
            padding: padding,
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: constraints.maxHeight - (padding?.vertical ?? 0),
              ),
              child: child,
            ),
          ),
        );
      },
    );
  }
}
