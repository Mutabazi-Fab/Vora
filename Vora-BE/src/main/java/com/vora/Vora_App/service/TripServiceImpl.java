package com.vora.Vora_App.service;

import com.vora.Vora_App.dto.TripRequest;
import com.vora.Vora_App.model.*;
import com.vora.Vora_App.repository.DriverProfileRepository;
import com.vora.Vora_App.repository.ReferralLogRepository;
import com.vora.Vora_App.repository.TripRepository;
import com.vora.Vora_App.repository.UserRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDateTime;
import java.util.List;
import java.util.Optional;

@Service
@Transactional
public class TripServiceImpl implements TripService {

    @Autowired
    private TripRepository tripRepository;

    @Autowired
    private UserRepository userRepository;

    @Autowired
    private DriverProfileRepository driverProfileRepository;

    @Autowired
    private ReferralLogRepository referralLogRepository;

    @Override
    public Trip requestTrip(TripRequest request) {
        User passenger = userRepository.findById(request.getPassengerId())
                .orElseThrow(() -> new IllegalArgumentException("Passenger not found"));

        // Parse vehicle type
        VehicleType requestedType = VehicleType.MOTO;
        if (request.getRequestedVehicleType() != null) {
            try {
                requestedType = VehicleType.valueOf(request.getRequestedVehicleType().toUpperCase());
            } catch (IllegalArgumentException e) {
                throw new IllegalArgumentException("Invalid vehicle type. Choose CAR or MOTO.");
            }
        }

        // Calculate Distance
        double distance = calculateDistance(
                request.getPickupLatitude(), request.getPickupLongitude(),
                request.getDestinationLatitude(), request.getDestinationLongitude()
        );

        // Pricing Rules
        double baseFare = (requestedType == VehicleType.CAR) ? 1000.0 : 400.0;
        double perKm = (requestedType == VehicleType.CAR) ? 500.0 : 200.0;
        double perMin = (requestedType == VehicleType.CAR) ? 50.0 : 20.0;

        // Estimate duration in minutes (assume average speed of 30 km/h: 0.5 km/min)
        double estimatedMinutes = distance * 2.0;
        double rawFare = baseFare + (distance * perKm) + (estimatedMinutes * perMin);

        // Round fare to nearest 100 RWF
        double finalFare = Math.round(rawFare / 100.0) * 100.0;
        if (finalFare < baseFare) {
            finalFare = baseFare;
        }

        // Match nearest online & approved driver profile of requested vehicle type
        List<DriverProfile> activeProfiles = driverProfileRepository.findByIsOnlineAndStatus(true, VerificationStatus.APPROVED);
        User matchedDriver = null;
        double minDistance = Double.MAX_VALUE;

        for (DriverProfile profile : activeProfiles) {
            if (profile.getVehicleType() == requestedType) {
                if (profile.getCurrentLatitude() == null || profile.getCurrentLongitude() == null) {
                    continue;
                }
                double dist = calculateDistance(
                        request.getPickupLatitude(), request.getPickupLongitude(),
                        profile.getCurrentLatitude(), profile.getCurrentLongitude()
                );
                if (dist < minDistance) {
                    minDistance = dist;
                    matchedDriver = profile.getUser();
                }
            }
        }

        if (matchedDriver == null) {
            throw new IllegalStateException("No available " + requestedType + " drivers near you at this time.");
        }

        // Map Payment Method
        PaymentMethod method;
        try {
            method = PaymentMethod.valueOf(request.getPaymentMethod().toUpperCase());
        } catch (IllegalArgumentException e) {
            throw new IllegalArgumentException("Invalid payment method. Choose CASH, MTN_MOMO, or AIRTEL_MONEY.");
        }

        Trip trip = Trip.builder()
                .passenger(passenger)
                .driver(matchedDriver)
                .pickupLatitude(request.getPickupLatitude())
                .pickupLongitude(request.getPickupLongitude())
                .pickupAddress(request.getPickupAddress())
                .destinationLatitude(request.getDestinationLatitude())
                .destinationLongitude(request.getDestinationLongitude())
                .destinationAddress(request.getDestinationAddress())
                .status(TripStatus.REQUESTED)
                .fare(finalFare)
                .paymentMethod(method)
                .paymentStatus(PaymentStatus.PENDING)
                .driverLatitude(matchedDriver.getDriverProfile().getCurrentLatitude())
                .driverLongitude(matchedDriver.getDriverProfile().getCurrentLongitude())
                .createdAt(LocalDateTime.now())
                .isCommissionFree(true)
                .build();

        return tripRepository.save(trip);
    }

    @Override
    public Trip acceptTrip(Long tripId, Long driverId) {
        Trip trip = getTrip(tripId);
        if (trip.getStatus() != TripStatus.REQUESTED) {
            throw new IllegalStateException("Trip is already accepted or cancelled");
        }

        User driver = userRepository.findById(driverId)
                .orElseThrow(() -> new IllegalArgumentException("Driver not found"));

        if (!trip.getDriver().getId().equals(driverId)) {
            throw new IllegalArgumentException("This trip was not matched with you");
        }

        trip.setStatus(TripStatus.ACCEPTED);
        trip.setAcceptedAt(LocalDateTime.now());
        
        // Driver is busy now -> toggle online to false
        DriverProfile profile = driver.getDriverProfile();
        if (profile != null) {
            profile.setIsOnline(false);
            driverProfileRepository.save(profile);
        }

        return tripRepository.save(trip);
    }

    @Override
    public Trip driverArrive(Long tripId) {
        Trip trip = getTrip(tripId);
        if (trip.getStatus() != TripStatus.ACCEPTED) {
            throw new IllegalStateException("Trip must be accepted first");
        }
        trip.setStatus(TripStatus.ARRIVED);
        return tripRepository.save(trip);
    }

    @Override
    public Trip startTrip(Long tripId) {
        Trip trip = getTrip(tripId);
        if (trip.getStatus() != TripStatus.ARRIVED) {
            throw new IllegalStateException("Driver has not arrived at pickup location yet");
        }
        trip.setStatus(TripStatus.IN_PROGRESS);
        return tripRepository.save(trip);
    }

    @Override
    public Trip completeTrip(Long tripId) {
        Trip trip = getTrip(tripId);
        if (trip.getStatus() != TripStatus.IN_PROGRESS) {
            throw new IllegalStateException("Trip is not in progress");
        }

        trip.setStatus(TripStatus.COMPLETED);
        trip.setCompletedAt(LocalDateTime.now());

        // Process payment mock
        if (trip.getPaymentMethod() == PaymentMethod.CASH) {
            trip.setPaymentStatus(PaymentStatus.COMPLETED);
        } else {
            System.out.println("Processing mobile money transaction for fare: " + trip.getFare() + " RWF via " + trip.getPaymentMethod());
            trip.setPaymentStatus(PaymentStatus.COMPLETED);
        }

        // Return driver to online status
        User driver = trip.getDriver();
        DriverProfile profile = driver.getDriverProfile();
        if (profile != null) {
            profile.setIsOnline(true);
            driverProfileRepository.save(profile);
        }

        // Process Referral Rewards (Trigger credits when referee completes their first trip)
        User passenger = trip.getPassenger();
        Optional<ReferralLog> logOpt = referralLogRepository.findByRefereeId(passenger.getId());
        if (logOpt.isPresent()) {
            ReferralLog log = logOpt.get();
            if (!log.getRewardGranted()) {
                log.setRefereeCompletedRidesCount(log.getRefereeCompletedRidesCount() + 1);
                
                if (log.getRefereeCompletedRidesCount() >= 1) {
                    User referrer = log.getReferrer();
                    referrer.setRideCredits(referrer.getRideCredits() + 1000.0);
                    passenger.setRideCredits(passenger.getRideCredits() + 1000.0);
                    log.setRewardGranted(true);
                    userRepository.save(referrer);
                    userRepository.save(passenger);
                    System.out.println("Referral rewards granted! 1000 RWF credited to passenger " + passenger.getName() + " and referrer " + referrer.getName());
                }
                referralLogRepository.save(log);
            }
        }

        // Check if driver was referred
        Optional<ReferralLog> driverLogOpt = referralLogRepository.findByRefereeId(driver.getId());
        if (driverLogOpt.isPresent()) {
            ReferralLog log = driverLogOpt.get();
            if (!log.getRewardGranted()) {
                log.setRefereeCompletedRidesCount(log.getRefereeCompletedRidesCount() + 1);
                if (log.getRefereeCompletedRidesCount() >= 3) {
                    User referrer = log.getReferrer();
                    referrer.setRideCredits(referrer.getRideCredits() + 2000.0);
                    driver.setRideCredits(driver.getRideCredits() + 2000.0);
                    log.setRewardGranted(true);
                    userRepository.save(referrer);
                    userRepository.save(driver);
                    System.out.println("Driver referral rewards granted! 2000 RWF bonus credited to driver " + driver.getName() + " and referrer " + referrer.getName());
                }
                referralLogRepository.save(log);
            }
        }

        return tripRepository.save(trip);
    }

    @Override
    public Trip cancelTrip(Long tripId) {
        Trip trip = getTrip(tripId);
        if (trip.getStatus() == TripStatus.COMPLETED || trip.getStatus() == TripStatus.CANCELLED) {
            throw new IllegalStateException("Trip is already finalized");
        }

        trip.setStatus(TripStatus.CANCELLED);
        
        if (trip.getDriver() != null) {
            User driver = trip.getDriver();
            DriverProfile profile = driver.getDriverProfile();
            if (profile != null) {
                profile.setIsOnline(true);
                driverProfileRepository.save(profile);
            }
        }

        return tripRepository.save(trip);
    }

    @Override
    public Trip updateDriverLocation(Long tripId, Double latitude, Double longitude) {
        Trip trip = getTrip(tripId);
        trip.setDriverLatitude(latitude);
        trip.setDriverLongitude(longitude);
        return tripRepository.save(trip);
    }

    @Override
    public Trip ratePassenger(Long tripId, Integer rating, String review) {
        Trip trip = getTrip(tripId);
        if (trip.getStatus() != TripStatus.COMPLETED) {
            throw new IllegalStateException("Can only rate after trip completion");
        }

        trip.setRatingToPassenger(rating);
        trip.setReviewToPassenger(review);

        // Update passenger's running average rating
        User passenger = trip.getPassenger();
        int count = passenger.getRatingAsPassengerCount();
        double currentAverage = passenger.getRatingAsPassenger();
        
        passenger.setRatingAsPassenger(((currentAverage * count) + rating) / (count + 1));
        passenger.setRatingAsPassengerCount(count + 1);
        userRepository.save(passenger);

        return tripRepository.save(trip);
    }

    @Override
    public Trip rateDriver(Long tripId, Integer rating, String review) {
        Trip trip = getTrip(tripId);
        if (trip.getStatus() != TripStatus.COMPLETED) {
            throw new IllegalStateException("Can only rate after trip completion");
        }

        trip.setRatingToDriver(rating);
        trip.setReviewToDriver(review);

        // Update driver's running average rating on DriverProfile
        User driver = trip.getDriver();
        DriverProfile profile = driver.getDriverProfile();
        if (profile != null) {
            int count = profile.getRatingAsDriverCount();
            double currentAverage = profile.getRatingAsDriver();
            
            profile.setRatingAsDriver(((currentAverage * count) + rating) / (count + 1));
            profile.setRatingAsDriverCount(count + 1);
            driverProfileRepository.save(profile);
        }

        return tripRepository.save(trip);
    }

    @Override
    public Trip triggerEmergency(Long tripId) {
        Trip trip = getTrip(tripId);
        
        System.err.println("!!! SAFETY EMERGENCY BUTTON PRESSED ON TRIP ID: " + tripId + " !!!");
        System.err.println("Passenger: " + trip.getPassenger().getName() + " (" + trip.getPassenger().getPhoneNumber() + ")");
        System.err.println("Driver: " + (trip.getDriver() != null ? trip.getDriver().getName() : "None") + 
                " (" + (trip.getDriver() != null ? trip.getDriver().getPhoneNumber() : "None") + ")");
        System.err.println("Pickup location: " + trip.getPickupLatitude() + ", " + trip.getPickupLongitude());
        System.err.println("Current Driver coordinates: " + trip.getDriverLatitude() + ", " + trip.getDriverLongitude());
        
        return trip;
    }

    @Override
    public Trip getTrip(Long tripId) {
        return tripRepository.findById(tripId)
                .orElseThrow(() -> new IllegalArgumentException("Trip not found with ID: " + tripId));
    }

    private double calculateDistance(double lat1, double lon1, double lat2, double lon2) {
        double earthRadius = 6371.0;
        double dLat = Math.toRadians(lat2 - lat1);
        double dLon = Math.toRadians(lon2 - lon1);
        double a = Math.sin(dLat / 2) * Math.sin(dLat / 2) +
                   Math.cos(Math.toRadians(lat1)) * Math.cos(Math.toRadians(lat2)) *
                   Math.sin(dLon / 2) * Math.sin(dLon / 2);
        double c = 2 * Math.atan2(Math.sqrt(a), Math.sqrt(1 - a));
        return earthRadius * c;
    }
}
