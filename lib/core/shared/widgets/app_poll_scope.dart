import 'package:material_ui/material_ui.dart';

/// Llama a [onStart] mientras la pantalla esté activa y la app en primer plano,
/// y a [onStop] al salir o al pasar a segundo plano.
class AppPollScope extends StatefulWidget {
  const AppPollScope({
    super.key,
    required this.active,
    required this.onStart,
    required this.onStop,
    required this.child,
  });

  final bool active;
  final VoidCallback onStart;
  final VoidCallback onStop;
  final Widget child;

  @override
  State<AppPollScope> createState() => _AppPollScopeState();
}

class _AppPollScopeState extends State<AppPollScope> {
  late final AppLifecycleListener _lifecycle;
  bool _foreground = true;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onShow: () => _setForeground(true),
      onResume: () => _setForeground(true),
      onHide: () => _setForeground(false),
      onPause: () => _setForeground(false),
    );
    WidgetsBinding.instance.addPostFrameCallback((_) => _sync());
  }

  @override
  void didUpdateWidget(AppPollScope oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.active != widget.active) {
      // Arrancar la consulta notifica a los oyentes: nunca durante el build.
      WidgetsBinding.instance.addPostFrameCallback((_) => _sync());
    }
  }

  void _setForeground(bool value) {
    if (_foreground == value) return;
    _foreground = value;
    _sync();
  }

  void _sync() {
    if (!mounted) return;
    if (widget.active && _foreground) {
      widget.onStart();
    } else {
      widget.onStop();
    }
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    widget.onStop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
