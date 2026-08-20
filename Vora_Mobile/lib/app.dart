import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'core/network/dio_client.dart';
import 'core/theme/app_theme.dart';
import 'data/repositories/auth_repository.dart';
import 'data/repositories/driver_repository.dart';
import 'data/repositories/schedule_repository.dart';
import 'data/repositories/trip_repository.dart';
import 'data/repositories/zone_repository.dart';
import 'logic/auth_bloc/auth_bloc.dart';
import 'logic/auth_bloc/auth_event.dart';
import 'logic/trip_bloc/trip_bloc.dart';
import 'presentation/navigation/app_router.dart';

class VoraApp extends StatefulWidget {
  const VoraApp({super.key});

  @override
  State<VoraApp> createState() => _VoraAppState();
}

class _VoraAppState extends State<VoraApp> {
  final _authRepository = AuthRepository();
  final _tripRepository = TripRepository();
  final _driverRepository = DriverRepository();
  final _zoneRepository = ZoneRepository();
  final _scheduleRepository = ScheduleRepository();

  late final AuthBloc _authBloc;
  late final TripBloc _tripBloc;
  late final GoRouter _router;

  @override
  void initState() {
    super.initState();
    _authBloc = AuthBloc(authRepository: _authRepository)
      ..add(const AuthCheckRequested());
    _tripBloc = TripBloc(tripRepository: _tripRepository);
    _router = buildAppRouter(_authBloc);
    // A 401 anywhere in the app (expired/invalid JWT) drops the session and
    // the router's redirect guard takes it from there.
    DioClient.instance.onUnauthorized = () =>
        _authBloc.add(const AuthLogoutRequested());
  }

  @override
  void dispose() {
    _authBloc.close();
    _tripBloc.close();
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider.value(value: _authRepository),
        RepositoryProvider.value(value: _tripRepository),
        RepositoryProvider.value(value: _driverRepository),
        RepositoryProvider.value(value: _zoneRepository),
        RepositoryProvider.value(value: _scheduleRepository),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider.value(value: _authBloc),
          BlocProvider.value(value: _tripBloc),
        ],
        child: MaterialApp.router(
          title: 'Vora',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          routerConfig: _router,
        ),
      ),
    );
  }
}
