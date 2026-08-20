import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_styles.dart';
import '../../../../core/utils/location_helper.dart';
import '../../../../data/models/enums.dart';
import '../../../../data/models/trip_model.dart';
import '../../../../logic/trip_bloc/trip_bloc.dart';
import '../../../../logic/trip_bloc/trip_event.dart';
import '../../../../logic/trip_bloc/trip_state.dart';
import '../../../common_widgets/custom_button.dart';
import '../../../common_widgets/glass_card.dart';

final _fareFormat = NumberFormat.decimalPattern('en_US');

/// spec §5B.2 "Active Ride Panel": live status tracker, driver ETA, plate
/// number, SOS button, and a star rating module once the trip completes.
class ActiveTripPanel extends StatelessWidget {
  final TripModel trip;
  final TripPhase phase;

  const ActiveTripPanel({super.key, required this.trip, required this.phase});

  @override
  Widget build(BuildContext context) {
    final isBusy = phase == TripPhase.submittingAction;

    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _StatusTracker(status: trip.status),
          const SizedBox(height: 16),
          if (trip.etaMessage != null) ...[
            Row(
              children: [
                const Icon(Icons.schedule, size: 18, color: AppColors.emerald),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(trip.etaMessage!, style: AppStyles.body()),
                ),
              ],
            ),
            const SizedBox(height: 8),
          ],
          if (trip.vehiclePlate != null) ...[
            Row(
              children: [
                const Icon(
                  Icons.pin_outlined,
                  size: 18,
                  color: AppColors.textSecondary,
                ),
                const SizedBox(width: 8),
                Text(
                  '${trip.driverName ?? 'Your driver'} · ${trip.vehiclePlate}',
                  style: AppStyles.body(),
                ),
              ],
            ),
            const SizedBox(height: 8),
          ],
          if (trip.estimatedFareRwf != null || trip.finalFareRwf != null)
            Text(
              'Fare: RWF ${_fareFormat.format(trip.finalFareRwf ?? trip.estimatedFareRwf)}',
              style: AppStyles.heading(size: 16),
            ),
          const SizedBox(height: 16),
          if (trip.status == TripStatus.completed)
            _RatingModule(tripId: trip.id, isBusy: isBusy)
          else if (trip.status == TripStatus.cancelled)
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'This trip was cancelled.',
                  style: AppStyles.body(color: AppColors.textSecondary),
                ),
                const SizedBox(height: 12),
                CustomButton(
                  label: 'Book Another Ride',
                  onPressed: () =>
                      context.read<TripBloc>().add(const TripReset()),
                ),
              ],
            )
          else
            Row(
              children: [
                Expanded(
                  child: CustomButton(
                    label: 'SOS',
                    isDanger: true,
                    icon: Icons.sos_rounded,
                    isLoading: isBusy,
                    onPressed: () => _confirmSos(context),
                  ),
                ),
                const SizedBox(width: 12),
                if (trip.status == TripStatus.requested ||
                    trip.status == TripStatus.accepted)
                  Expanded(
                    child: OutlinedButton(
                      onPressed: isBusy
                          ? null
                          : () => context.read<TripBloc>().add(
                              const TripCancelRequested(),
                            ),
                      child: const Text('Cancel'),
                    ),
                  ),
              ],
            ),
        ],
      ),
    );
  }

  Future<void> _confirmSos(BuildContext context) async {
    final tripBloc = context.read<TripBloc>();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Trigger SOS Emergency?'),
        content: const Text(
          'This immediately alerts Kigali local authorities to your trip '
          'and current location. Only use this in a real emergency.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.danger),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Send SOS'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    final position = await LocationHelper.getCurrentPosition();
    tripBloc.add(
      TripEmergencyTriggered(
        latitude: position?.latitude,
        longitude: position?.longitude,
      ),
    );
  }
}

class _StatusTracker extends StatelessWidget {
  final TripStatus status;

  const _StatusTracker({required this.status});

  static const _steps = [
    TripStatus.requested,
    TripStatus.accepted,
    TripStatus.arrived,
    TripStatus.inProgress,
    TripStatus.completed,
  ];

  static const _labels = {
    TripStatus.requested: 'Requested',
    TripStatus.accepted: 'Matched',
    TripStatus.arrived: 'Arrived',
    TripStatus.inProgress: 'In Progress',
    TripStatus.completed: 'Completed',
  };

  @override
  Widget build(BuildContext context) {
    if (status == TripStatus.cancelled) {
      return Text(
        'Cancelled',
        style: AppStyles.heading(size: 16, color: AppColors.danger),
      );
    }

    final activeIndex = _steps.indexOf(status);
    return Row(
      children: [
        for (var i = 0; i < _steps.length; i++) ...[
          if (i > 0)
            Expanded(
              child: Divider(
                thickness: 2,
                color: i <= activeIndex
                    ? AppColors.emerald
                    : AppColors.divider,
              ),
            ),
          Column(
            children: [
              Icon(
                i <= activeIndex
                    ? Icons.check_circle
                    : Icons.circle_outlined,
                size: 18,
                color: i <= activeIndex
                    ? AppColors.emerald
                    : AppColors.textSecondary,
              ),
              const SizedBox(height: 4),
              Text(
                _labels[_steps[i]]!,
                style: AppStyles.body(size: 10),
              ),
            ],
          ),
        ],
      ],
    );
  }
}

class _RatingModule extends StatefulWidget {
  final int tripId;
  final bool isBusy;

  const _RatingModule({required this.tripId, required this.isBusy});

  @override
  State<_RatingModule> createState() => _RatingModuleState();
}

class _RatingModuleState extends State<_RatingModule> {
  int _rating = 5;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Rate your driver', style: AppStyles.heading(size: 16)),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (var star = 1; star <= 5; star++)
              IconButton(
                onPressed: widget.isBusy
                    ? null
                    : () => setState(() => _rating = star),
                icon: Icon(
                  star <= _rating ? Icons.star : Icons.star_border,
                  color: AppColors.emerald,
                ),
              ),
          ],
        ),
        const SizedBox(height: 8),
        CustomButton(
          label: 'Submit Rating',
          isLoading: widget.isBusy,
          onPressed: () => context.read<TripBloc>().add(
            TripRatingSubmitted(rating: _rating),
          ),
        ),
      ],
    );
  }
}
