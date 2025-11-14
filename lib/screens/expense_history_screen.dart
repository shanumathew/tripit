import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:tripit/services/trip_provider.dart';
import 'package:tripit/utils/index.dart';
import 'package:tripit/widgets/common_widgets.dart';

class ExpenseHistoryScreen extends StatefulWidget {
  final String tripId;

  const ExpenseHistoryScreen({Key? key, required this.tripId})
    : super(key: key);

  @override
  State<ExpenseHistoryScreen> createState() => _ExpenseHistoryScreenState();
}

class _ExpenseHistoryScreenState extends State<ExpenseHistoryScreen> {
  String _filterCategory = 'all';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<TripProvider>().loadExpenses();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<TripProvider>(
      builder: (context, tripProvider, _) {
        var expenses = tripProvider.expenses;

        // Filter by category
        if (_filterCategory != 'all') {
          expenses = expenses
              .where((e) => e.category == _filterCategory)
              .toList();
        }

        if (expenses.isEmpty) {
          return EmptyState(
            title: 'No Expenses',
            message: _filterCategory == 'all'
                ? 'Add expenses to track your spending'
                : 'No expenses in this category',
            icon: Icons.receipt,
          );
        }

        return SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Filter chips
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _buildFilterChip('all', 'All'),
                    const SizedBox(width: AppSpacing.md),
                    _buildFilterChip('travel', 'Travel'),
                    const SizedBox(width: AppSpacing.md),
                    _buildFilterChip('accommodation', 'Accommodation'),
                    const SizedBox(width: AppSpacing.md),
                    _buildFilterChip('food', 'Food'),
                    const SizedBox(width: AppSpacing.md),
                    _buildFilterChip('entertainment', 'Entertainment'),
                    const SizedBox(width: AppSpacing.md),
                    _buildFilterChip('shopping', 'Shopping'),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),

              // Expenses list
              ...expenses.map((expense) {
                final paidByMember = tripProvider.members.firstWhere(
                  (m) => m.id == expense.paidBy,
                );
                final splits = tripProvider.splitRecords
                    .where((s) => s.expenseId == expense.id)
                    .toList();

                return Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.md),
                  child: Container(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(AppRadii.md),
                      border: Border.all(color: AppColors.divider),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color:
                                    AppColors.categoryColors[expense
                                        .category] ??
                                    AppColors.primary,
                                borderRadius: BorderRadius.circular(
                                  AppRadii.md,
                                ),
                              ),
                              child: Center(
                                child: _getCategoryIcon(expense.category),
                              ),
                            ),
                            const SizedBox(width: AppSpacing.md),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    expense.description,
                                    style: const TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    'Paid by ${paidByMember.name}',
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  CurrencyUtils.formatCurrency(expense.amount),
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  DateTimeUtils.formatDate(expense.createdAt),
                                  style: const TextStyle(
                                    fontSize: 11,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                            PopupMenuButton(
                              itemBuilder: (context) => [
                                PopupMenuItem(
                                  child: const Text('Delete'),
                                  onTap: () {
                                    tripProvider.deleteExpense(expense.id);
                                  },
                                ),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.md),
                        Container(
                          padding: const EdgeInsets.all(AppSpacing.sm),
                          decoration: BoxDecoration(
                            color: AppColors.background,
                            borderRadius: BorderRadius.circular(AppRadii.sm),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Split (${expense.splitType})',
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                              const SizedBox(height: AppSpacing.sm),
                              ...splits.map((split) {
                                final member = tripProvider.members.firstWhere(
                                  (m) => m.id == split.memberId,
                                );
                                return Padding(
                                  padding: const EdgeInsets.only(bottom: 4.0),
                                  child: Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        member.name,
                                        style: const TextStyle(
                                          fontSize: 11,
                                          color: AppColors.textSecondary,
                                        ),
                                      ),
                                      Text(
                                        CurrencyUtils.formatCurrency(
                                          split.amount,
                                        ),
                                        style: const TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w600,
                                          color: AppColors.textSecondary,
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              }).toList(),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ],
          ),
        );
      },
    );
  }

  Widget _buildFilterChip(String value, String label) {
    return FilterChip(
      label: Text(label),
      selected: _filterCategory == value,
      onSelected: (selected) {
        setState(() => _filterCategory = value);
      },
      backgroundColor: AppColors.surface,
      selectedColor: AppColors.primary,
      side: BorderSide(
        color: _filterCategory == value ? AppColors.primary : AppColors.divider,
      ),
      labelStyle: TextStyle(
        color: _filterCategory == value ? Colors.white : AppColors.textPrimary,
      ),
    );
  }

  Widget _getCategoryIcon(String category) {
    switch (category) {
      case 'travel':
        return const Icon(Icons.flight, color: Colors.white, size: 18);
      case 'accommodation':
        return const Icon(Icons.hotel, color: Colors.white, size: 18);
      case 'food':
        return const Icon(Icons.restaurant, color: Colors.white, size: 18);
      case 'entertainment':
        return const Icon(Icons.movie, color: Colors.white, size: 18);
      case 'shopping':
        return const Icon(Icons.shopping_bag, color: Colors.white, size: 18);
      default:
        return const Icon(Icons.receipt, color: Colors.white, size: 18);
    }
  }
}
