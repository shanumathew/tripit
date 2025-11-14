import 'package:tripit/models/index.dart';

class Settlement {
  final String fromMemberId;
  final String toMemberId;
  final double amount;

  Settlement({
    required this.fromMemberId,
    required this.toMemberId,
    required this.amount,
  });

  @override
  String toString() => '$fromMemberId owes $toMemberId: \$$amount';
}

class ExpenseSplittingService {
  /// Calculate settlements for all expenses in a trip
  static List<Settlement> calculateSettlements({
    required List<Expense> expenses,
    required List<Member> members,
    required List<SplitRecord> splitRecords,
  }) {
    // Initialize balance map: positive = member is owed, negative = member owes
    Map<String, double> balances = {};
    for (var member in members) {
      balances[member.id] = 0;
    }

    // Process each expense
    for (var expense in expenses) {
      // Add to payer's balance (they will be reimbursed)
      balances[expense.paidBy] =
          (balances[expense.paidBy] ?? 0) + expense.amount;

      // Get split records for this expense
      var splits = splitRecords
          .where((s) => s.expenseId == expense.id)
          .toList();

      // Subtract each person's share
      for (var split in splits) {
        balances[split.memberId] =
            (balances[split.memberId] ?? 0) - split.amount;
      }
    }

    // Convert balances to settlements
    List<Settlement> settlements = [];
    List<String> debtors = [];
    List<String> creditors = [];

    balances.forEach((memberId, balance) {
      if (balance < 0) {
        debtors.add(memberId);
      } else if (balance > 0) {
        creditors.add(memberId);
      }
    });

    // Match debtors with creditors using greedy algorithm
    for (var debtor in debtors) {
      double amountOwed = -balances[debtor]!;

      for (var creditor in creditors) {
        double amountToReceive = balances[creditor]!;

        if (amountToReceive <= 0) continue;

        double settlement = amountOwed < amountToReceive
            ? amountOwed
            : amountToReceive;

        settlements.add(
          Settlement(
            fromMemberId: debtor,
            toMemberId: creditor,
            amount: settlement,
          ),
        );

        balances[debtor] = balances[debtor]! + settlement;
        balances[creditor] = balances[creditor]! - settlement;
        amountOwed -= settlement;

        if (amountOwed <= 0) break;
      }
    }

    // Remove settlements with amount 0 (due to floating point precision)
    settlements.removeWhere((s) => (s.amount - 0).abs() < 0.01);

    return settlements;
  }

  /// Calculate member balance summary
  static Map<String, double> getMemberBalances({
    required List<Expense> expenses,
    required List<Member> members,
    required List<SplitRecord> splitRecords,
  }) {
    Map<String, double> balances = {};
    for (var member in members) {
      balances[member.id] = 0;
    }

    for (var expense in expenses) {
      balances[expense.paidBy] =
          (balances[expense.paidBy] ?? 0) + expense.amount;

      var splits = splitRecords
          .where((s) => s.expenseId == expense.id)
          .toList();
      for (var split in splits) {
        balances[split.memberId] =
            (balances[split.memberId] ?? 0) - split.amount;
      }
    }

    return balances;
  }

  /// Calculate total expense by category
  static Map<String, double> getExpenseByCategory({
    required List<Expense> expenses,
  }) {
    Map<String, double> categoryExpense = {};

    for (var expense in expenses) {
      categoryExpense[expense.category] =
          (categoryExpense[expense.category] ?? 0) + expense.amount;
    }

    return categoryExpense;
  }

  /// Get total trip cost
  static double getTotalCost({required List<Expense> expenses}) {
    return expenses.fold(0.0, (sum, expense) => sum + expense.amount);
  }

  /// Calculate per-person share for equal split
  static double calculateEqualShare({
    required double totalAmount,
    required int memberCount,
  }) {
    return totalAmount / memberCount;
  }

  /// Get member info map for display
  static Map<String, String> getMemberMap({required List<Member> members}) {
    Map<String, String> memberMap = {};
    for (var member in members) {
      memberMap[member.id] = member.name;
    }
    return memberMap;
  }
}
