import 'package:flutter/material.dart';

import 'package:myanmar_daily_app/domain/models/ledger_entry.dart';
import 'package:myanmar_daily_app/domain/models/loan_rental_item.dart';
import 'package:myanmar_daily_app/ui/core/theme/app_theme.dart';
import 'package:myanmar_daily_app/ui/core/utils/formatters.dart';
import 'package:myanmar_daily_app/ui/core/widgets/category_selector_chips.dart';
import 'package:myanmar_daily_app/ui/core/widgets/empty_state_card.dart';
import '../view_models/finance_calc_view_model.dart';
import 'calculator_hub_sections.dart';
import 'donation_su_mae_sections.dart';

/// Combined screen for Community Ledgers, Loans/Rentals, and Myanmar Calculators.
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

  Future<void> _showAddLedgerDialog() async {
    final titleCtrl = TextEditingController();
    final amountCtrl = TextEditingController();
    final noteCtrl = TextEditingController();
    var category = LedgerCategory.donation;
    var isIncome = true;

    await showDialog<void>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('စာရင်းအသစ် ထည့်ရန်'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                CategorySelectorChips<LedgerCategory>(
                  values: LedgerCategory.values,
                  selected: category,
                  labelBuilder: (c) => c.labelMm,
                  onSelected: (v) => setDialogState(() => category = v),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: titleCtrl,
                  decoration: const InputDecoration(labelText: 'ခေါင်းစဉ်'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: amountCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'ပမာဏ (ကျပ်)'),
                ),
                const SizedBox(height: 10),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(isIncome ? 'ဝင်ငွေ / လက်ခံ' : 'ထွက်ငွေ / ပေးသွင်း'),
                  value: isIncome,
                  onChanged: (v) => setDialogState(() => isIncome = v),
                ),
                TextField(
                  controller: noteCtrl,
                  decoration: const InputDecoration(labelText: 'မှတ်ချက် (မထည့်လည်းရ)'),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('မလုပ်တော့'),
            ),
            FilledButton(
              onPressed: () async {
                final title = titleCtrl.text.trim();
                final amount =
                    int.tryParse(normalizeAsciiDigits(amountCtrl.text)) ?? 0;
                if (title.isEmpty || amount <= 0) return;
                await widget.viewModel.addLedgerEntry(
                  LedgerEntry(
                    title: title,
                    category: category,
                    amountMmk: amount,
                    isIncome: isIncome,
                    note: noteCtrl.text.trim(),
                    createdAt: DateTime.now(),
                  ),
                );
                if (context.mounted) Navigator.of(context).pop();
              },
              child: const Text('သိမ်းမည်'),
            ),
          ],
        ),
      ),
    );

    titleCtrl.dispose();
    amountCtrl.dispose();
    noteCtrl.dispose();
  }

  Future<void> _showAddLoanDialog() async {
    final personCtrl = TextEditingController();
    final itemCtrl = TextEditingController();
    final amountCtrl = TextEditingController();
    var type = LoanRentalType.lent;
    var dueDate = DateTime.now().add(const Duration(days: 7));

    await showDialog<void>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('ငှားရမ်း / ပေးရန်-ရရန် ထည့်ရန်'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                CategorySelectorChips<LoanRentalType>(
                  values: LoanRentalType.values,
                  selected: type,
                  labelBuilder: (t) => t.labelMm,
                  onSelected: (v) => setDialogState(() => type = v),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: personCtrl,
                  decoration: const InputDecoration(labelText: 'လူအမည် / အိမ်ငှား'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: itemCtrl,
                  decoration: const InputDecoration(labelText: 'ပစ္စည်း / အကြောင်းအရာ'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: amountCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'ငွေပမာဏ (ကျပ်)'),
                ),
                const SizedBox(height: 10),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('သတ်မှတ်ရက်စွဲ'),
                  subtitle: Text(formatDateShort(dueDate)),
                  trailing: const Icon(Icons.calendar_today),
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: dueDate,
                      firstDate: DateTime(2020),
                      lastDate: DateTime(2035),
                    );
                    if (picked != null) {
                      setDialogState(() => dueDate = picked);
                    }
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('မလုပ်တော့'),
            ),
            FilledButton(
              onPressed: () async {
                final person = personCtrl.text.trim();
                final item = itemCtrl.text.trim();
                final amount =
                    int.tryParse(normalizeAsciiDigits(amountCtrl.text)) ?? 0;
                if (person.isEmpty && item.isEmpty) return;
                await widget.viewModel.addLoanRental(
                  LoanRentalItem(
                    personName: person.isEmpty ? '-' : person,
                    itemName: item.isEmpty ? '-' : item,
                    type: type,
                    amountMmk: amount,
                    dueDate: dueDate,
                  ),
                );
                if (context.mounted) Navigator.of(context).pop();
              },
              child: const Text('သိမ်းမည်'),
            ),
          ],
        ),
      ),
    );

    personCtrl.dispose();
    itemCtrl.dispose();
    amountCtrl.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final vm = widget.viewModel;

    return ListenableBuilder(
      listenable: vm,
      builder: (context, _) {
        final showFab = vm.activeSection != FinanceSection.calculators;

        VoidCallback fabAction;
        String fabLabel;
        if (vm.activeSection == FinanceSection.loansRentals) {
          fabAction = _showAddLoanDialog;
          fabLabel = 'မှတ်တမ်းထည့်';
        } else {
          switch (vm.activeCommunityTab) {
            case CommunitySubTab.donations:
              fabAction = () => showCreateDonationCampaignDialog(context, vm);
              fabLabel = 'အလှူဖွင့်မည်';
              break;
            case CommunitySubTab.suMae:
              fabAction = () => showCreateSuMaeGroupDialog(context, vm);
              fabLabel = 'စုမဲဖွင့်မည်';
              break;
            case CommunitySubTab.generalLedger:
              fabAction = _showAddLedgerDialog;
              fabLabel = 'စာရင်းထည့်';
              break;
          }
        }

        return Scaffold(
          appBar: AppBar(title: const Text('စာရင်းနဲ့ တွက်စက်')),
          floatingActionButton: showFab
              ? FloatingActionButton.extended(
                  onPressed: fabAction,
                  icon: const Icon(Icons.add),
                  label: Text(fabLabel),
                )
              : null,
          body: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                child: SizedBox(
                  width: double.infinity,
                  child: SegmentedButton<FinanceSection>(
                    segments: const [
                      ButtonSegment(
                        value: FinanceSection.ledger,
                        label: Text('အလှူ/စုမဲ'),
                      ),
                      ButtonSegment(
                        value: FinanceSection.loansRentals,
                        label: Text('ငှား/အကြွေး'),
                      ),
                      ButtonSegment(
                        value: FinanceSection.calculators,
                        label: Text('တွက်စက်'),
                      ),
                    ],
                    selected: {vm.activeSection},
                    onSelectionChanged: (set) =>
                        vm.setActiveSection(set.first),
                  ),
                ),
              ),
              Expanded(
                child: switch (vm.activeSection) {
                  FinanceSection.ledger => CommunityHubSection(
                      viewModel: vm,
                      generalLedgerView: _LedgerSection(viewModel: vm),
                    ),
                  FinanceSection.loansRentals => _LoansSection(viewModel: vm),
                  FinanceSection.calculators =>
                    CalculatorHubSection(viewModel: vm),
                },
              ),
            ],
          ),
        );
      },
    );
  }
}

class _LedgerSection extends StatelessWidget {
  const _LedgerSection({required this.viewModel});

  final FinanceCalcViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          color: const Color(0xFF171E10),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
            side: const BorderSide(color: AppTheme.neonLime600, width: 1.3),
          ),
          child: ListTile(
            leading: const Icon(
              Icons.volunteer_activism_rounded,
              color: AppTheme.neonLime600,
            ),
            title: const Text(
              'စုစုပေါင်း လက်ကျန်',
              style: TextStyle(
                fontWeight: FontWeight.w700,
                color: AppTheme.white100,
              ),
            ),
            trailing: Text(
              formatMmk(viewModel.netLedgerMmk),
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: AppTheme.neonLime600,
                  ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        if (viewModel.ledgerEntries.isEmpty)
          const EmptyStateCard(
            icon: Icons.receipt_long_outlined,
            title: 'အလှူ / စုမဲ စာရင်း မရှိသေးပါ',
            subtitle: 'ညာဘက်အောက် ခလုတ်မှ ဝင်ငွေ/ထွက်ငွေ မှတ်တမ်းထည့်နိုင်ပါသည်။',
          )
        else
          ...viewModel.ledgerEntries.map(
            (entry) => Card(
              child: ListTile(
                title: Text(entry.title),
                subtitle: Text(
                  '${entry.category.labelMm} • ${formatDateShort(entry.createdAt)}'
                  '${entry.note.isEmpty ? '' : ' • ${entry.note}'}',
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '${entry.isIncome ? '+' : '-'}${formatMmk(entry.amountMmk)}',
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        color: entry.isIncome
                            ? AppTheme.neonLime600
                            : Theme.of(context).colorScheme.error,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete_outline),
                      onPressed: entry.id == null
                          ? null
                          : () => viewModel.deleteLedgerEntry(entry.id!),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _LoansSection extends StatelessWidget {
  const _LoansSection({required this.viewModel});

  final FinanceCalcViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          color: const Color(0xFF151A22),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
            side: const BorderSide(color: Color(0xFF38BDF8), width: 1.3),
          ),
          child: ListTile(
            leading: const Icon(
              Icons.handshake_rounded,
              color: Color(0xFF38BDF8),
            ),
            title: const Text(
              'ရရန်ကျန် စုစုပေါင်း',
              style: TextStyle(
                fontWeight: FontWeight.w700,
                color: AppTheme.white100,
              ),
            ),
            trailing: Text(
              formatMmk(viewModel.pendingToReceiveMmk),
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: const Color(0xFF38BDF8),
                  ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        if (viewModel.loansRentals.isEmpty)
          const EmptyStateCard(
            icon: Icons.handshake_outlined,
            title: 'ပစ္စည်းငှား / အကြွေးစာရင်း မရှိသေးပါ',
            subtitle: 'ပေးချေး/ငှားထားတာနဲ့ အိမ်လခ ကောက်ရမယ့်ရက်များကို မှတ်ထားနိုင်ပါသည်။',
          )
        else
          ...viewModel.loansRentals.map(
            (item) => Card(
              child: ListTile(
                leading: Checkbox(
                  value: item.isSettled,
                  onChanged: (_) => viewModel.toggleLoanSettled(item),
                ),
                title: Text(
                  '${item.personName} — ${item.itemName}',
                  style: TextStyle(
                    decoration:
                        item.isSettled ? TextDecoration.lineThrough : null,
                  ),
                ),
                subtitle: Text(
                  '${item.type.labelMm} • ${formatDateShort(item.dueDate)}',
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(formatMmk(item.amountMmk)),
                    IconButton(
                      icon: const Icon(Icons.delete_outline),
                      onPressed: item.id == null
                          ? null
                          : () => viewModel.deleteLoanRental(item.id!),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}
