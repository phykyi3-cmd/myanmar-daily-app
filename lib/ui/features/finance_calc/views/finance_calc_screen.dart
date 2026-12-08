import 'package:flutter/material.dart';

import '../view_models/finance_calc_view_model.dart';
import 'calculator_hub_sections.dart';

/// Dedicated standalone Calculators screen featuring 3 separate modules:
/// 1. Gold Calculator (`ရွှေတွက်စက်`)
/// 2. Installment & Long-Term Interest Calculator (`အရစ်ကျ/အတိုး`)
/// 3. Live Foreign Exchange Calculator (`ငွေလဲနှုန်း`)
class FinanceCalcScreen extends StatefulWidget {
  const FinanceCalcScreen({super.key, required this.viewModel});

  final FinanceCalcViewModel viewModel;

  @override
  State<FinanceCalcScreen> createState() => _FinanceCalcScreenState();
}

class _FinanceCalcScreenState extends State<FinanceCalcScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      widget.viewModel.loadAll(forceNetworkSync: false);
    });
  }

  @override
  Widget build(BuildContext context) {
    final vm = widget.viewModel;

    return ListenableBuilder(
      listenable: vm,
      builder: (context, _) {
        return Scaffold(
          appBar: AppBar(title: const Text('တွက်စက်')),
          body: CalculatorHubSection(viewModel: vm),
        );
      },
    );
  }
}
