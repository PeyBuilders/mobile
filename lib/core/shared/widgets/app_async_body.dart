import 'package:material_ui/material_ui.dart';

import '../viewmodels/load_status.dart';
import '../viewmodels/polling_view_model.dart';
import 'app_error_view.dart';
import 'app_loading_view.dart';
import 'app_stale_banner.dart';

/// Cargando, error con reintento, aviso de "sin conexión" y pull-to-refresh.
class AppAsyncBody<T> extends StatelessWidget {
  const AppAsyncBody({
    super.key,
    required this.viewModel,
    required this.builder,
    this.loadingLabel = 'Cargando',
    this.controller,
    this.header,
  });

  final PollingViewModel<T> viewModel;
  final List<Widget> Function(T data) builder;
  final String loadingLabel;
  final ScrollController? controller;

  /// Primer elemento de la lista, haya o no datos.
  final Widget? header;

  @override
  Widget build(BuildContext context) {
    final data = viewModel.data;
    if (data == null) {
      final state = viewModel.status == LoadStatus.error
          ? AppErrorView(
              message: viewModel.errorMessage ?? 'Sin conexión',
              onRetry: viewModel.retry,
            )
          : AppLoadingView(label: loadingLabel);
      if (header == null) return state;
      return ListView(controller: controller, children: [header!, state]);
    }
    return RefreshIndicator(
      onRefresh: viewModel.refresh,
      child: ListView(
        controller: controller,
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.fromLTRB(16, header == null ? 8 : 0, 16, 96),
        children: [
          ?header,
          if (viewModel.isStale) ...[
            AppStaleBanner(lastUpdated: viewModel.lastUpdated),
            const SizedBox(height: 12),
          ],
          ...builder(data),
        ],
      ),
    );
  }
}
