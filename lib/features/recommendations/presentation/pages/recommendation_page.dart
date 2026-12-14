import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../core/shared/widgets/app_list_row.dart';
import '../../../../core/utils/formatters.dart';
import '../components/recommendation_form.dart';
import '../viewmodels/recommendation_status.dart';
import '../viewmodels/recommendation_view_model.dart';

class RecommendationPage extends StatelessWidget {
  const RecommendationPage({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<RecommendationViewModel>();
    final result = vm.recommendation;
    return Scaffold(
      appBar: AppBar(title: const Text('Recomendación')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          RecommendationForm(
            isLoading: vm.status == RecommendationStatus.loading,
            onSubmit: vm.ask,
          ),
          const SizedBox(height: 24),
          if (vm.status == RecommendationStatus.error)
            Semantics(
              liveRegion: true,
              child: Text(
                vm.errorMessage!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ),
          if (vm.status == RecommendationStatus.loaded && result != null)
            Semantics(
              liveRegion: true,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(result.message, style: Theme.of(context).textTheme.titleMedium),
                  AppListRow(
                    icon: Icons.local_offer_outlined,
                    title: result.productName,
                    subtitle: Text(
                      'Carril ${result.laneNumber} · '
                      '${result.fromAi ? 'Sugerido por IA' : 'Sugerido por ventas'}',
                    ),
                    trailing: Text(Formatters.money(result.price)),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
