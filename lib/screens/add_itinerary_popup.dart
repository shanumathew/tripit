import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:tripit/models/index.dart';
import 'package:tripit/services/trip_provider.dart';
import 'package:tripit/utils/index.dart';
import 'package:tripit/widgets/common_widgets.dart';

class AddItineraryPopup extends StatefulWidget {
  final String tripId;

  const AddItineraryPopup({Key? key, required this.tripId}) : super(key: key);

  @override
  State<AddItineraryPopup> createState() => _AddItineraryPopupState();
}

class _AddItineraryPopupState extends State<AddItineraryPopup> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _notesController = TextEditingController();
  late DateTime _selectedDate = DateTime.now();
  late TimeOfDay _selectedTime = TimeOfDay.now();
  String _selectedCategory = 'travel';
  bool _hasReminder = false;
  String _reminderType = '1hour';
  bool _isLoading = false;

  final List<String> categories = [
    'travel',
    'stay',
    'food',
    'activity',
    'shopping',
  ];

  @override
  void dispose() {
    _nameController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _selectDateTime() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );

    if (date != null && mounted) {
      final time = await showTimePicker(
        context: context,
        initialTime: _selectedTime,
      );

      if (time != null) {
        setState(() {
          _selectedDate = date;
          _selectedTime = time;
        });
      }
    }
  }

  Future<void> _addItinerary() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final dateTime = DateTime(
        _selectedDate.year,
        _selectedDate.month,
        _selectedDate.day,
        _selectedTime.hour,
        _selectedTime.minute,
      );

      final item = ItineraryItem(
        tripId: widget.tripId,
        name: _nameController.text,
        dateTime: dateTime,
        category: _selectedCategory,
        notes: _notesController.text,
        hasReminder: _hasReminder,
        reminderType: _reminderType,
      );

      await context.read<TripProvider>().addItineraryItem(item);

      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Itinerary item added successfully'),
            backgroundColor: AppColors.accent,
          ),
        );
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

  @override
  Widget build(BuildContext context) {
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
                      'Add Itinerary Item',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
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
                  label: 'Place/Event Name',
                  hintText: 'e.g., Eiffel Tower Visit',
                  controller: _nameController,
                  validator: (value) {
                    if (value?.isEmpty ?? true) return 'Name is required';
                    return null;
                  },
                ),
                const SizedBox(height: AppSpacing.lg),

                Text(
                  'Date & Time',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                InkWell(
                  onTap: _selectDateTime,
                  child: Container(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    decoration: BoxDecoration(
                      border: Border.all(color: AppColors.divider),
                      borderRadius: BorderRadius.circular(AppRadii.md),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.calendar_today, color: AppColors.primary),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                DateTimeUtils.formatDateTime(
                                  DateTime(
                                    _selectedDate.year,
                                    _selectedDate.month,
                                    _selectedDate.day,
                                    _selectedTime.hour,
                                    _selectedTime.minute,
                                  ),
                                ),
                                style: const TextStyle(
                                  color: AppColors.textPrimary,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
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

                AppTextField(
                  label: 'Notes',
                  hintText: 'Add any notes...',
                  controller: _notesController,
                  maxLines: 3,
                  minLines: 2,
                ),
                const SizedBox(height: AppSpacing.lg),

                CheckboxListTile(
                  value: _hasReminder,
                  onChanged: (value) {
                    setState(() => _hasReminder = value ?? false);
                  },
                  title: const Text('Add Reminder'),
                  controlAffinity: ListTileControlAffinity.leading,
                ),

                if (_hasReminder) ...[
                  const SizedBox(height: AppSpacing.md),
                  AppDropdown<String>(
                    label: 'Reminder Time',
                    value: _reminderType,
                    items: const ['1hour', '1day'],
                    itemLabel: (item) =>
                        item == '1hour' ? '1 Hour Before' : '1 Day Before',
                    onChanged: (value) {
                      if (value != null) {
                        setState(() => _reminderType = value);
                      }
                    },
                  ),
                ],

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
                        onPressed: _addItinerary,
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
  }
}
