import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_styles.dart';
import '../../../data/models/enums.dart';
import '../../../logic/auth_bloc/auth_bloc.dart';
import '../../../logic/auth_bloc/auth_event.dart';
import '../../../logic/auth_bloc/auth_state.dart';
import '../../common_widgets/custom_button.dart';
import '../../common_widgets/custom_text_field.dart';
import '../../common_widgets/glass_card.dart';
import '../../navigation/app_router.dart';

/// spec §5A.2: Name, Email, Phone, Password, Account Role, and (for
/// drivers) Driver Type + Vehicle Type, plus an optional referral code.
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController(text: '+250');
  final _passwordController = TextEditingController();
  final _referralController = TextEditingController();

  UserMode _role = UserMode.passenger;
  DriverType _driverType = DriverType.casual;
  VehicleType _vehicleType = VehicleType.moto;
  bool _obscurePassword = true;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _referralController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    context.read<AuthBloc>().add(
      AuthRegisterRequested(
        name: _nameController.text.trim(),
        email: _emailController.text.trim(),
        phone: _phoneController.text.trim(),
        password: _passwordController.text,
        role: _role,
        driverType: _role == UserMode.driver ? _driverType : null,
        vehicleType: _role == UserMode.driver ? _vehicleType : null,
        referralCode: _referralController.text.trim().isEmpty
            ? null
            : _referralController.text.trim(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.lightMint,
      appBar: AppBar(title: const Text('Create Account')),
      body: BlocConsumer<AuthBloc, AuthState>(
        listener: (context, state) {
          if (state.status == AuthStatus.unauthenticated &&
              state.errorMessage != null) {
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(SnackBar(content: Text(state.errorMessage!)));
          }
        },
        builder: (context, state) {
          final isLoading = state.status == AuthStatus.authenticating;
          return SingleChildScrollView(
            padding: AppStyles.screenPadding,
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  GlassCard(
                    child: Column(
                      children: [
                        CustomTextField(
                          controller: _nameController,
                          label: 'Full Name',
                          prefixIcon: Icons.person_outline,
                          validator: (v) =>
                              (v == null || v.trim().isEmpty)
                              ? 'Name is required'
                              : null,
                        ),
                        const SizedBox(height: 14),
                        CustomTextField(
                          controller: _emailController,
                          label: 'Email',
                          prefixIcon: Icons.email_outlined,
                          keyboardType: TextInputType.emailAddress,
                          validator: (v) => (v == null || !v.contains('@'))
                              ? 'Enter a valid email'
                              : null,
                        ),
                        const SizedBox(height: 14),
                        CustomTextField(
                          controller: _phoneController,
                          label: 'Phone Number',
                          hint: '+250...',
                          prefixIcon: Icons.phone_outlined,
                          keyboardType: TextInputType.phone,
                          validator: (v) =>
                              (v == null || !v.trim().startsWith('+250'))
                              ? 'Use the +250... format'
                              : null,
                        ),
                        const SizedBox(height: 14),
                        CustomTextField(
                          controller: _passwordController,
                          label: 'Password',
                          prefixIcon: Icons.lock_outline,
                          obscureText: _obscurePassword,
                          suffixIcon: IconButton(
                            icon: Icon(
                              _obscurePassword
                                  ? Icons.visibility_outlined
                                  : Icons.visibility_off_outlined,
                            ),
                            onPressed: () => setState(
                              () => _obscurePassword = !_obscurePassword,
                            ),
                          ),
                          validator: (v) => (v == null || v.length < 6)
                              ? 'Password must be at least 6 characters'
                              : null,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  GlassCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Account Role', style: AppStyles.heading(size: 16)),
                        const SizedBox(height: 10),
                        SegmentedButton<UserMode>(
                          segments: const [
                            ButtonSegment(
                              value: UserMode.passenger,
                              label: Text('Passenger'),
                              icon: Icon(Icons.person),
                            ),
                            ButtonSegment(
                              value: UserMode.driver,
                              label: Text('Driver'),
                              icon: Icon(Icons.motorcycle),
                            ),
                          ],
                          selected: {_role},
                          onSelectionChanged: (selection) =>
                              setState(() => _role = selection.first),
                        ),
                        if (_role == UserMode.driver) ...[
                          const SizedBox(height: 20),
                          Text(
                            'Driver Type',
                            style: AppStyles.heading(size: 16),
                          ),
                          const SizedBox(height: 10),
                          SegmentedButton<DriverType>(
                            segments: const [
                              ButtonSegment(
                                value: DriverType.casual,
                                label: Text('Casual'),
                              ),
                              ButtonSegment(
                                value: DriverType.commercial,
                                label: Text('Commercial'),
                              ),
                            ],
                            selected: {_driverType},
                            onSelectionChanged: (selection) =>
                                setState(() => _driverType = selection.first),
                          ),
                          const SizedBox(height: 20),
                          Text(
                            'Vehicle Type',
                            style: AppStyles.heading(size: 16),
                          ),
                          const SizedBox(height: 10),
                          SegmentedButton<VehicleType>(
                            segments: const [
                              ButtonSegment(
                                value: VehicleType.moto,
                                label: Text('🏍️ Moto'),
                              ),
                              ButtonSegment(
                                value: VehicleType.car,
                                label: Text('🚗 Car'),
                              ),
                            ],
                            selected: {_vehicleType},
                            onSelectionChanged: (selection) =>
                                setState(() => _vehicleType = selection.first),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  GlassCard(
                    child: CustomTextField(
                      controller: _referralController,
                      label: 'Referral Code (optional)',
                      hint: 'VORA-XXXX',
                      prefixIcon: Icons.card_giftcard_outlined,
                    ),
                  ),
                  const SizedBox(height: 24),
                  CustomButton(
                    label: 'Create Account',
                    isLoading: isLoading,
                    onPressed: _submit,
                  ),
                  const SizedBox(height: 12),
                  TextButton(
                    onPressed: isLoading
                        ? null
                        : () => context.go(AppRoutes.login),
                    child: const Text('Already have an account? Sign In'),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
