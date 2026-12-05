import 'package:material_ui/material_ui.dart';

class SessionGate extends StatefulWidget {
  const SessionGate({super.key, required this.check, required this.onResolved});

  final Future<bool> Function() check;
  final void Function(bool authenticated) onResolved;

  @override
  State<SessionGate> createState() => _SessionGateState();
}

class _SessionGateState extends State<SessionGate> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final authenticated = await widget.check();
      if (mounted) widget.onResolved(authenticated);
    });
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: CircularProgressIndicator(semanticsLabel: 'Validando sesión'),
      ),
    );
  }
}
