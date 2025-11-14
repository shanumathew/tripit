import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:tripit/models/index.dart';
import 'package:tripit/services/trip_provider.dart';
import 'package:tripit/utils/index.dart';
import 'package:tripit/widgets/common_widgets.dart';

class CreateTripScreen extends StatefulWidget {
  const CreateTripScreen({Key? key}) : super(key: key);

  @override
  State<CreateTripScreen> createState() => _CreateTripScreenState();
}

class _CreateTripScreenState extends State<CreateTripScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _destinationController = TextEditingController();
  final _budgetController = TextEditingController();
  late DateTime _startDate = DateTime.now();
  late DateTime _endDate = DateTime.now().add(const Duration(days: 7));
  final List<String> _memberNames = [];
  final _memberController = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _nameController.dispose();
    _destinationController.dispose();
    _budgetController.dispose();
    _memberController.dispose();
    super.dispose();
  }

  Future<void> _selectDate(BuildContext context, bool isStart) async {
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: isStart ? _startDate : _endDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );

    if (pickedDate != null) {
      setState(() {
        if (isStart) {
          _startDate = pickedDate;
          // Ensure end date is after start date
          if (_endDate.isBefore(_startDate)) {
            _endDate = _startDate.add(const Duration(days: 1));
          }
        } else {
          _endDate = pickedDate;
        }
      });
    }
  }

  void _addMember() {
    if (_memberController.text.isNotEmpty) {
      setState(() {
        _memberNames.add(_memberController.text);
        _memberController.clear();
      });
    }
  }

  void _removeMember(int index) {
    setState(() {
      _memberNames.removeAt(index);
    });
  }

  Future<void> _createTrip() async {
    if (!_formKey.currentState!.validate() || _memberNames.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please fill all fields and add at least one member'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final trip = Trip(
        name: _nameController.text,
        startDate: _startDate,
        endDate: _endDate,
        destination: _destinationController.text,
        budget: double.tryParse(_budgetController.text) ?? 0,
      );

      // Create trip
      await context.read<TripProvider>().createTrip(trip);

      // Add members
      final tripProvider = context.read<TripProvider>();
      for (var name in _memberNames) {
        final member = Member(name: name, tripId: trip.id);
        await tripProvider.addMember(member);
      }

      // Navigate to trip details
      if (mounted) {
        await tripProvider.setCurrentTrip(trip.id);
        if (mounted) {
          Navigator.pop(context, trip.id);
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error creating trip: $e'),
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
    return Scaffold(
      appBar: AppBar(
        title: const Text('Create Trip'),
        backgroundColor: AppColors.primary,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Trip Info Section
              Text(
                'Trip Information',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: AppSpacing.lg),

              AppTextField(
                label: 'Trip Name',
                hintText: 'e.g., Summer Vacation 2024',
                controller: _nameController,
                validator: (value) {
                  if (value?.isEmpty ?? true) return 'Trip name is required';
                  return null;
                },
              ),
              const SizedBox(height: AppSpacing.lg),

              AppTextField(
                label: 'Destination',
                hintText: 'e.g., Paris, France',
                controller: _destinationController,
              ),
              const SizedBox(height: AppSpacing.lg),

              AppTextField(
                label: 'Budget (Optional)',
                hintText: 'e.g., 5000',
                controller: _budgetController,
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: AppSpacing.lg),

              // Date Selection
              Text(
                'Dates',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: AppSpacing.md),

              Row(
                children: [
                  Expanded(
                    child: InkWell(
                      onTap: () => _selectDate(context, true),
                      child: Container(
                        padding: const EdgeInsets.all(AppSpacing.md),
                        decoration: BoxDecoration(
                          border: Border.all(color: AppColors.divider),
                          borderRadius: BorderRadius.circular(AppRadii.md),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Start Date',
                              style: TextStyle(
                                fontSize: 12,
                                color: AppColors.textSecondary,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            Text(
                              DateTimeUtils.formatDate(_startDate),
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.lg),
                  Expanded(
                    child: InkWell(
                      onTap: () => _selectDate(context, false),
                      child: Container(
                        padding: const EdgeInsets.all(AppSpacing.md),
                        decoration: BoxDecoration(
                          border: Border.all(color: AppColors.divider),
                          borderRadius: BorderRadius.circular(AppRadii.md),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'End Date',
                              style: TextStyle(
                                fontSize: 12,
                                color: AppColors.textSecondary,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            Text(
                              DateTimeUtils.formatDate(_endDate),
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.xl),

              // Members Section
              Text(
                'Trip Members',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: AppSpacing.lg),

              Row(
                children: [
                  Expanded(
                    child: AppTextField(
                      label: 'Member Name',
                      hintText: 'Enter member name',
                      controller: _memberController,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Padding(
                    padding: const EdgeInsets.only(top: AppSpacing.xl),
                    child: IconButton(
                      onPressed: _addMember,
                      icon: const Icon(Icons.add_circle),
                      color: AppColors.primary,
                      iconSize: 32,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),

              // Display added members
              if (_memberNames.isNotEmpty) ...[
                Container(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  decoration: BoxDecoration(
                    color: AppColors.background,
                    borderRadius: BorderRadius.circular(AppRadii.md),
                  ),
                  child: ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: _memberNames.length,
                    separatorBuilder: (_, __) =>
                        const Divider(height: AppSpacing.md),
                    itemBuilder: (context, index) {
                      return Row(
                        children: [
                          Expanded(
                            child: Text(
                              _memberNames[index],
                              style: const TextStyle(
                                fontSize: 16,
                                color: AppColors.textPrimary,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                          IconButton(
                            onPressed: () => _removeMember(index),
                            icon: const Icon(Icons.delete_outline),
                            color: AppColors.error,
                          ),
                        ],
                      );
                    },
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),
              ],

              // Create Button
              AppButton(
                label: 'Create Trip',
                onPressed: _createTrip,
                isLoading: _isLoading,
                width: double.infinity,
              ),
              const SizedBox(height: AppSpacing.xl),
            ],
          ),
        ),
      ),
    );
  }
}
