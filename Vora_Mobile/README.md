# Vora Mobile

Vora Mobile is a comprehensive ride-hailing Flutter application designed for Rwanda, offering seamless switching between Passenger and Driver modes. It supports Moto and Car vehicle types with dynamic fare estimation, real-time GPS tracking, and safety features like an SOS emergency alert.

## Features
- **Dual-Role Architecture**: Users can switch seamlessly between Passenger and Driver modes.
- **Dynamic Fare Estimation**: Calculates fares based on distance and vehicle type (Moto/Car).
- **Real-Time Tracking**: Live driver GPS coordinates and trip status updates.
- **Driver Verification**: AI-powered document verification and owner-approval workflows.
- **Safety First**: Integrated SOS emergency triggers.
- **Work Schedules**: Hourly availability planner for drivers based on landmark zones.

## Tech Stack
- **Framework**: Flutter
- **State Management**: BLoC (`flutter_bloc`)
- **Networking**: Dio
- **Routing**: GoRouter
- **Maps & Location**: `google_maps_flutter`, `geolocator`
- **Local Storage**: `flutter_secure_storage`

## Project Structure
The project follows a feature-first architecture layered with Clean Architecture principles:
- `lib/core/`: Constants, network clients, theme, and utilities.
- `lib/data/`: Data models and repository implementations.
- `lib/logic/`: BLoC state management for auth, trips, and drivers.
- `lib/presentation/`: Screens, common widgets, and routing.

## Getting Started

### Prerequisites
- Flutter SDK (latest stable)
- Android Studio or Xcode for emulators/building.

### Installation
1. Navigate to the project directory:
   ```bash
   cd vora_mobile
   ```
2. Install dependencies:
   ```bash
   flutter pub get
   ```
3. Run the application:
   ```bash
   flutter run
   ```

## API Integration
The app communicates with a Spring Boot REST API for authentication, trip operations, real-time synchronization, and driver document verification.

## Specifications
Refer to the `VORA_MOBILE_FLUTTER_SPEC.md` file (ignored in version control) for detailed technical specifications and API payloads.
