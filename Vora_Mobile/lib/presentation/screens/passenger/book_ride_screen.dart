import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_styles.dart';
import '../../../core/utils/fare_calculator.dart';
import '../../../data/models/enums.dart';
import '../../../logic/auth_bloc/auth_bloc.dart';
import '../../../logic/trip_bloc/trip_bloc.dart';
import '../../../logic/trip_bloc/trip_event.dart';
import '../../../logic/trip_bloc/trip_state.dart';
import '../../common_widgets/custom_button.dart';
import '../../common_widgets/glass_card.dart';
import 'widgets/active_trip_panel.dart';
import 'widgets/landmark_location_field.dart';

final _fareFormat = NumberFormat.decimalPattern('en_US');

/// spec §5B.2 "Book Ride Screen".
class BookRideScreen extends StatefulWidget {
  const BookRideScreen({super.key});

  @override
  State<BookRideScreen> createState() => _BookRideScreenState();
}

class _BookRideScreenState extends State<BookRideScreen> {
  final _formKey = GlobalKey<FormState>();

  VehicleType _vehicleType = VehicleType.moto;
  PaymentMethod _paymentMethod = PaymentMethod.mtnMomo;
  ResolvedLocation? _pickup;
  ResolvedLocation? _destination;

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    if (_pickup == null || _destination == null) return;

    final userId = context.read<AuthBloc>().state.user?.id;
    if (userId == null) return;

    context.read<TripBloc>().add(
      TripRequested(
        passengerId: userId,
        pickupLatitude: _pickup!.coordinates.latitude,
        pickupLongitude: _pickup!.coordinates.longitude,
        pickupAddress: _pickup!.address,
        destinationLatitude: _destination!.coordinates.latitude,
        destinationLongitude: _destination!.coordinates.longitude,
        destinationAddress: _destination!.address,
        paymentMethod: _paymentMethod,
        requestedVehicleType: _vehicleType,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Book a Ride')),
      body: BlocConsumer<TripBloc, TripState>(
        listener: (context, state) {
          if (state.errorMessage != null) {
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(SnackBar(content: Text(state.errorMessage!)));
          }
        },
        builder: (context, state) {
          if (state.trip != null) {
            return SingleChildScrollView(
              padding: AppStyles.screenPadding,
              child: ActiveTripPanel(trip: state.trip!, phase: state.phase),
            );
          }
          return _buildForm(context, state);
        },
      ),
    );
  }

  Widget _buildForm(BuildContext context, TripState state) {
    final isRequesting = state.phase == TripPhase.requesting;
    final estimate = (_pickup != null && _destination != null)
        ? FareCalculator.estimate(
            pickup: _pickup!.coordinates,
            destination: _destination!.coordinates,
            vehicleType: _vehicleType,
          )
        : null;

    return SingleChildScrollView(
      padding: AppStyles.screenPadding,
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            GlassCard(
              child: SegmentedButton<VehicleType>(
                segments: const [
                  ButtonSegment(
                    value: VehicleType.moto,
                    label: Text('🏍️ Moto Rider'),
                  ),
                  ButtonSegment(
                    value: VehicleType.car,
                    label: Text('🚗 Car Owner'),
                  ),
                ],
                selected: {_vehicleType},
                onSelectionChanged: (selection) =>
                    setState(() => _vehicleType = selection.first),
              ),
            ),
            const SizedBox(height: 16),
            GlassCard(
              child: Column(
                children: [
                  LandmarkLocationField(
                    label: 'Pickup Location',
                    icon: Icons.my_location,
                    value: _pickup,
                    onChanged: (value) => setState(() => _pickup = value),
                  ),
                  const SizedBox(height: 14),
                  LandmarkLocationField(
                    label: 'Destination',
                    icon: Icons.flag_outlined,
                    value: _destination,
                    onChanged: (value) => setState(() => _destination = value),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            GlassCard(
              child: DropdownButtonFormField<PaymentMethod>(
                initialValue: _paymentMethod,
                decoration: const InputDecoration(
                  labelText: 'Payment Method',
                  border: InputBorder.none,
                ),
                items: const [
                  DropdownMenuItem(
                    value: PaymentMethod.mtnMomo,
                    child: Text('MTN MoMo'),
                  ),
                  DropdownMenuItem(
                    value: PaymentMethod.airtelMoney,
                    child: Text('Airtel Money'),
                  ),
                  DropdownMenuItem(
                    value: PaymentMethod.cash,
                    child: Text('Cash'),
                  ),
                ],
                onChanged: (value) =>
                    setState(() => _paymentMethod = value ?? _paymentMethod),
              ),
            ),
            if (estimate != null) ...[
              const SizedBox(height: 16),
              GlassCard(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Estimated Fare',
                          style: AppStyles.body(color: AppColors.textSecondary),
                        ),
                        Text(
                          'RWF ${_fareFormat.format(estimate.fareRwf)}',
                          style: AppStyles.heading(size: 22),
                        ),
                      ],
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          'ETA',
                          style: AppStyles.body(color: AppColors.textSecondary),
                        ),
                        Text(
                          '${estimate.eta.inMinutes} min',
                          style: AppStyles.heading(size: 22),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 24),
            CustomButton(
              label: 'Request Ride',
              isLoading: isRequesting,
              onPressed: (_pickup == null || _destination == null)
                  ? null
                  : _submit,
            ),
          ],
        ),
      ),
    );
  }
}
