/// All REST routes from VORA_MOBILE_FLUTTER_SPEC.md §6, relative to
/// [ApiConfig.baseUrl]. Grouped exactly as documented in the spec.
abstract final class ApiEndpoints {
  // 1. Auth & User Management
  static const String register = '/auth/register';
  static const String login = '/auth/login';
  static String userById(int id) => '/auth/users/$id';
  static String switchMode(int userId) => '/auth/users/$userId/switch-mode';
  static String driverOnline(int driverId) =>
      '/auth/drivers/$driverId/online';

  // 2. Driver Document Upload & Verification
  static String submitDocs(int userId) => '/drivers/$userId/submit-docs';
  static String aiCheck(int profileId) =>
      '/drivers/profiles/$profileId/ai-check';
  static String ownerApprove(int profileId) =>
      '/drivers/profiles/$profileId/owner-approve';
  static String adminApprove(int profileId) =>
      '/drivers/profiles/$profileId/admin-approve';
  static String driverProfile(int userId) => '/drivers/$userId/profile';

  // 3. Trip Operations
  static const String requestTrip = '/trips/request';
  static String tripById(int tripId) => '/trips/$tripId';
  static String acceptTrip(int tripId) => '/trips/$tripId/accept';
  static String arriveTrip(int tripId) => '/trips/$tripId/arrive';
  static String startTrip(int tripId) => '/trips/$tripId/start';
  static String completeTrip(int tripId) => '/trips/$tripId/complete';
  static String cancelTrip(int tripId) => '/trips/$tripId/cancel';
  static String trackingTrip(int tripId) => '/trips/$tripId/tracking';
  static String emergencyTrip(int tripId) => '/trips/$tripId/emergency';
  static String rateDriver(int tripId) => '/trips/$tripId/rate/driver';
  static String ratePassenger(int tripId) => '/trips/$tripId/rate/passenger';

  // 4. Zones & Schedules
  static const String zonesAvailability = '/zones/availability';
  static String driverSchedules(int driverId) =>
      '/schedules/drivers/$driverId';
}
