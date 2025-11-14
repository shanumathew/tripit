import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:tripit/models/index.dart';
import 'package:tripit/services/trip_provider.dart';
import 'package:tripit/services/expense_splitting_service.dart';
import 'package:tripit/utils/index.dart';
import 'package:tripit/widgets/common_widgets.dart';

class AddExpensePopup extends StatefulWidget {
  final String tripId;

  const AddExpensePopup({Key? key, required this.tripId}) : super(key: key);

  @override
  State<AddExpensePopup> createState() => _AddExpensePopupState();
}

class _AddExpensePopupState extends State<AddExpensePopup> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _descriptionController = TextEditingController();
  String? _selectedPaidBy;
  String _selectedSplitType = 'equal';
  String _selectedCategory = 'food';
  bool _isLoading = false;
  Map<String, double> _exactSplits = {};
  Map<String, double> _percentSplits = {};

  final List<String> categories = [
    'travel',
    'accommodation',
    'food',
    'entertainment',
    'shopping',
    'other',
  ];
  final List<String> splitTypes = ['equal', 'exact', 'percentage'];

  @override
  void dispose() {
    _amountController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _addExpense() async {
    if (!_formKey.currentState!.validate() || _selectedPaidBy == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please fill all required fields'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final tripProvider = context.read<TripProvider>();
      final amount = double.parse(_amountController.text);

      // Create expense
      final expense = Expense(
        tripId: widget.tripId,
        amount: amount,
        paidBy: _selectedPaidBy!,
        splitType: _selectedSplitType,
        description: _descriptionController.text,
        category: _selectedCategory,
      );

      await tripProvider.addExpense(expense);

      // Create split records based on split type
      List<String> memberIds = tripProvider.members.map((m) => m.id).toList();

      if (_selectedSplitType == 'equal') {
        final share = amount / memberIds.length;
        for (var memberId in memberIds) {
          final split = SplitRecord(
            expenseId: expense.id,
            memberId: memberId,
            amount: share,
          );
          await tripProvider.addSplitRecord(split);
        }
      } else if (_selectedSplitType == 'exact') {
        for (var memberId in memberIds) {
          final exactAmount = _exactSplits[memberId] ?? 0;
          if (exactAmount > 0) {
            final split = SplitRecord(
              expenseId: expense.id,
              memberId: memberId,
              amount: exactAmount,
            );
            await tripProvider.addSplitRecord(split);
          }
        }
      } else if (_selectedSplitType == 'percentage') {
        for (var memberId in memberIds) {
          final percentage = _percentSplits[memberId] ?? 0;
          final shareAmount = (percentage / 100) * amount;
          if (shareAmount > 0) {
            final split = SplitRecord(
              expenseId: expense.id,
              memberId: memberId,
              amount: shareAmount,
            );
            await tripProvider.addSplitRecord(split);
          }
        }
      }

      // Show split summary
      if (mounted) {
        await _showSplitSummary(tripProvider, expense);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _showSplitSummary(
    TripProvider tripProvider,
    Expense expense,
  ) async {
    await tripProvider.loadSplitRecords();
    final splits = tripProvider.splitRecords
        .where((s) => s.expenseId == expense.id)
        .toList();
    final settlements = ExpenseSplittingService.calculateSettlements(
      expenses: [expense],
      members: tripProvider.members,
      splitRecords: splits,
    );

    if (mounted) {
      showDialog(
        context: context,
        builder: (context) => SplitSummaryDialog(
          settlements: settlements,
          members: tripProvider.members,
          amount: expense.amount,
          description: expense.description,
          onClose: () {
            Navigator.pop(context); // Close summary
            Navigator.pop(context); // Close add expense dialog
          },
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<TripProvider>(
      builder: (context, tripProvider, _) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadii.lg),
          ),
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Form(
                key: _formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Add Expense',
                          style: Theme.of(context).textTheme.titleLarge
                              ?.copyWith(
                                fontWeight: FontWeight.w700,
                                color: AppColors.textPrimary,
                              ),
                        ),
                        IconButton(
                          onPressed: () => Navigator.pop(context),
                          icon: const Icon(Icons.close),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    AppTextField(
                      label: 'Amount',
                      hintText: 'e.g., 100.00',
                      controller: _amountController,
                      keyboardType: TextInputType.number,
                      validator: (value) {
                        if (value?.isEmpty ?? true) return 'Amount is required';
                        if (double.tryParse(value!) == null) {
                          return 'Enter a valid amount';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    AppDropdown<String>(
                      label: 'Paid By',
                      value: _selectedPaidBy,
                      items: tripProvider.members.map((m) => m.id).toList(),
                      itemLabel: (memberId) {
                        final member = tripProvider.members.firstWhere(
                          (m) => m.id == memberId,
                        );
                        return member.name;
                      },
                      onChanged: (value) {
                        setState(() => _selectedPaidBy = value);
                      },
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    AppDropdown<String>(
                      label: 'Category',
                      value: _selectedCategory,
                      items: categories,
                      itemLabel: (item) =>
                          item[0].toUpperCase() + item.substring(1),
                      onChanged: (value) {
                        if (value != null) {
                          setState(() => _selectedCategory = value);
                        }
                      },
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    AppDropdown<String>(
                      label: 'Split Type',
                      value: _selectedSplitType,
                      items: splitTypes,
                      itemLabel: (item) =>
                          item[0].toUpperCase() + item.substring(1),
                      onChanged: (value) {
                        if (value != null) {
                          setState(() => _selectedSplitType = value);
                        }
                      },
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    if (_selectedSplitType == 'exact') ...[
                      Text(
                        'Enter exact amounts for each person',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      ...tripProvider.members.map((member) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: AppSpacing.md),
                          child: Row(
                            children: [
                              Expanded(
                                flex: 2,
                                child: Text(
                                  member.name,
                                  style: const TextStyle(
                                    fontSize: 14,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                              ),
                              Expanded(
                                flex: 1,
                                child: TextField(
                                  keyboardType: TextInputType.number,
                                  onChanged: (value) {
                                    _exactSplits[member.id] =
                                        double.tryParse(value) ?? 0;
                                  },
                                  decoration: InputDecoration(
                                    hintText: '0.00',
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(
                                        AppRadii.sm,
                                      ),
                                    ),
                                    contentPadding: const EdgeInsets.symmetric(
                                      horizontal: AppSpacing.sm,
                                      vertical: AppSpacing.sm,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                      const SizedBox(height: AppSpacing.lg),
                    ],
                    if (_selectedSplitType == 'percentage') ...[
                      Text(
                        'Enter percentage for each person',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      ...tripProvider.members.map((member) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: AppSpacing.md),
                          child: Row(
                            children: [
                              Expanded(
                                flex: 2,
                                child: Text(
                                  member.name,
                                  style: const TextStyle(
                                    fontSize: 14,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                              ),
                              Expanded(
                                flex: 1,
                                child: TextField(
                                  keyboardType: TextInputType.number,
                                  onChanged: (value) {
                                    _percentSplits[member.id] =
                                        double.tryParse(value) ?? 0;
                                  },
                                  decoration: InputDecoration(
                                    hintText: '0%',
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(
                                        AppRadii.sm,
                                      ),
                                    ),
                                    contentPadding: const EdgeInsets.symmetric(
                                      horizontal: AppSpacing.sm,
                                      vertical: AppSpacing.sm,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                      const SizedBox(height: AppSpacing.lg),
                    ],
                    AppTextField(
                      label: 'Description',
                      hintText: 'e.g., Dinner at restaurant',
                      controller: _descriptionController,
                      maxLines: 2,
                      minLines: 1,
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    Row(
                      children: [
                        Expanded(
                          child: AppButton(
                            label: 'Cancel',
                            onPressed: () => Navigator.pop(context),
                            isPrimary: false,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: AppButton(
                            label: 'Add',
                            onPressed: _addExpense,
                            isLoading: _isLoading,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class SplitSummaryDialog extends StatelessWidget {
  final List<Settlement> settlements;
  final List<Member> members;
  final double amount;
  final String description;
  final VoidCallback onClose;

  const SplitSummaryDialog({
    Key? key,
    required this.settlements,
    required this.members,
    required this.amount,
    required this.description,
    required this.onClose,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadii.lg),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Split Summary',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Container(
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.circular(AppRadii.md),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    description,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    CurrencyUtils.formatCurrency(amount),
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(
              'Who Owes Whom',
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            ...settlements.map((settlement) {
              final fromMember = members.firstWhere(
                (m) => m.id == settlement.fromMemberId,
              );
              final toMember = members.firstWhere(
                (m) => m.id == settlement.toMemberId,
              );
              return Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.md),
                child: Container(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  decoration: BoxDecoration(
                    border: Border.all(color: AppColors.divider),
                    borderRadius: BorderRadius.circular(AppRadii.md),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            RichText(
                              text: TextSpan(
                                children: [
                                  TextSpan(
                                    text: fromMember.name,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                  const TextSpan(
                                    text: ' owes ',
                                    style: TextStyle(
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                  TextSpan(
                                    text: toMember.name,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        CurrencyUtils.formatCurrency(settlement.amount),
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          color: AppColors.accent,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
            const SizedBox(height: AppSpacing.xl),
            AppButton(
              label: 'Close',
              onPressed: onClose,
              width: double.infinity,
            ),
          ],
        ),
      ),
    );
  }
}
