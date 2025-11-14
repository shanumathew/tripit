import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:tripit/services/trip_provider.dart';
import 'package:tripit/utils/index.dart';
import 'package:tripit/widgets/common_widgets.dart';

class ItineraryTimelineScreen extends StatefulWidget {
  final String tripId;

  const ItineraryTimelineScreen({Key? key, required this.tripId})
    : super(key: key);

  @override
  State<ItineraryTimelineScreen> createState() =>
      _ItineraryTimelineScreenState();
}

class _ItineraryTimelineScreenState extends State<ItineraryTimelineScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<TripProvider>().loadItineraryItems();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<TripProvider>(
      builder: (context, tripProvider, _) {
        final items = tripProvider.itineraryItems;

        if (items.isEmpty) {
          return EmptyState(
            title: 'No Itinerary Items',
            message: 'Add activities, flights, and reservations to your trip',
            icon: Icons.event_note,
          );
        }

        return SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            children: List.generate(items.length, (index) {
              final item = items[index];
              final isLast = index == items.length - 1;
              final nextItem = !isLast ? items[index + 1] : null;
              final isNewDay =
                  nextItem == null ||
                  !DateTimeUtils.isSameDay(item.dateTime, nextItem.dateTime);

              return Column(
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Column(
                        children: [
                          Container(
                            width: 50,
                            height: 50,
                            decoration: BoxDecoration(
                              color:
                                  AppColors.categoryColors[item.category] ??
                                  AppColors.primary,
                              shape: BoxShape.circle,
                            ),
                            child: Center(
                              child: _getCategoryIcon(item.category),
                            ),
                          ),
                          if (!isLast)
                            Container(
                              width: 2,
                              height: 40,
                              color: AppColors.divider,
                            ),
                        ],
                      ),
                      const SizedBox(width: AppSpacing.lg),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.name,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            Text(
                              DateTimeUtils.formatDateTime(item.dateTime),
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppColors.textSecondary,
                              ),
                            ),
                            if (item.notes.isNotEmpty) ...[
                              const SizedBox(height: AppSpacing.sm),
                              Text(
                                item.notes,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                            if (item.hasReminder) ...[
                              const SizedBox(height: AppSpacing.sm),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: AppSpacing.sm,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.warning.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(
                                    AppRadii.sm,
                                  ),
                                ),
                                child: Text(
                                  'Reminder: ${item.reminderType == '1hour' ? '1 hour' : '1 day'} before',
                                  style: const TextStyle(
                                    fontSize: 11,
                                    color: AppColors.warning,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      PopupMenuButton(
                        itemBuilder: (context) => [
                          PopupMenuItem(
                            child: const Text('Delete'),
                            onTap: () {
                              tripProvider.deleteItineraryItem(item.id);
                            },
                          ),
                        ],
                      ),
                    ],
                  ),
                  if (isNewDay && !isLast) ...[
                    const SizedBox(height: AppSpacing.xl),
                    Divider(color: AppColors.divider, height: 1),
                    const SizedBox(height: AppSpacing.xl),
                  ] else if (!isLast) ...[
                    const SizedBox(height: AppSpacing.lg),
                  ],
                ],
              );
            }),
          ),
        );
      },
    );
  }

  Widget _getCategoryIcon(String category) {
    switch (category) {
      case 'travel':
        return const Icon(Icons.flight, color: Colors.white, size: 24);
      case 'stay':
        return const Icon(Icons.hotel, color: Colors.white, size: 24);
      case 'food':
        return const Icon(Icons.restaurant, color: Colors.white, size: 24);
      case 'activity':
        return const Icon(Icons.landscape, color: Colors.white, size: 24);
      case 'shopping':
        return const Icon(Icons.shopping_bag, color: Colors.white, size: 24);
      default:
        return const Icon(Icons.event, color: Colors.white, size: 24);
    }
  }
}
