import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:tripit/services/trip_provider.dart';
import 'package:tripit/utils/index.dart';
import 'package:tripit/widgets/common_widgets.dart';
import 'add_expense_popup.dart';
import 'add_itinerary_popup.dart';
import 'trip_dashboard_screen.dart';
import 'itinerary_timeline_screen.dart';
import 'expense_history_screen.dart';

class TripDetailScreen extends StatefulWidget {
  final String tripId;

  const TripDetailScreen({Key? key, required this.tripId}) : super(key: key);

  @override
  State<TripDetailScreen> createState() => _TripDetailScreenState();
}

class _TripDetailScreenState extends State<TripDetailScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Consumer<TripProvider>(
          builder: (context, tripProvider, _) {
            return Text(tripProvider.currentTrip?.name ?? 'Trip');
          },
        ),
        backgroundColor: AppColors.primary,
        elevation: 0,
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          indicatorWeight: 3,
          tabs: const [
            Tab(icon: Icon(Icons.dashboard), text: 'Dashboard'),
            Tab(icon: Icon(Icons.timeline), text: 'Itinerary'),
            Tab(icon: Icon(Icons.receipt), text: 'Expenses'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          TripDashboardScreen(tripId: widget.tripId),
          ItineraryTimelineScreen(tripId: widget.tripId),
          ExpenseHistoryScreen(tripId: widget.tripId),
        ],
      ),
      floatingActionButton: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          FloatingActionButton(
            heroTag: 'add_itinerary',
            backgroundColor: AppColors.accent,
            onPressed: () {
              showDialog(
                context: context,
                builder: (context) => AddItineraryPopup(tripId: widget.tripId),
              );
            },
            child: const Icon(Icons.event),
          ),
          const SizedBox(height: AppSpacing.md),
          FloatingActionButton(
            heroTag: 'add_expense',
            backgroundColor: AppColors.primary,
            onPressed: () {
              showDialog(
                context: context,
                builder: (context) => AddExpensePopup(tripId: widget.tripId),
              );
            },
            child: const Icon(Icons.attach_money),
          ),
        ],
      ),
    );
  }
}
