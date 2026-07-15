package com.vora.Vora_App.controller;

import com.vora.Vora_App.dto.LocationUpdateRequest;
import com.vora.Vora_App.dto.RatingRequest;
import com.vora.Vora_App.dto.TripRequest;
import com.vora.Vora_App.dto.TripResponse;
import com.vora.Vora_App.model.Trip;
import com.vora.Vora_App.model.TripStatus;
import com.vora.Vora_App.service.TripService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/trips")
public class TripController {

    @Autowired
    private TripService tripService;

    @PostMapping("/request")
    public ResponseEntity<?> requestTrip(@RequestBody TripRequest request) {
        try {
            Trip trip = tripService.requestTrip(request);
            return ResponseEntity.ok(mapToResponse(trip));
        } catch (IllegalArgumentException | IllegalStateException e) {
            return ResponseEntity.badRequest().body(e.getMessage());
        }
    }

    @PostMapping("/{tripId}/accept")
    public ResponseEntity<?> acceptTrip(@PathVariable Long tripId, @RequestParam Long driverId) {
        try {
            Trip trip = tripService.acceptTrip(tripId, driverId);
            return ResponseEntity.ok(mapToResponse(trip));
        } catch (IllegalArgumentException | IllegalStateException e) {
            return ResponseEntity.badRequest().body(e.getMessage());
        }
    }

    @PostMapping("/{tripId}/arrive")
    public ResponseEntity<?> driverArrive(@PathVariable Long tripId) {
        try {
            Trip trip = tripService.driverArrive(tripId);
            return ResponseEntity.ok(mapToResponse(trip));
        } catch (IllegalArgumentException | IllegalStateException e) {
            return ResponseEntity.badRequest().body(e.getMessage());
        }
    }

    @PostMapping("/{tripId}/start")
    public ResponseEntity<?> startTrip(@PathVariable Long tripId) {
        try {
            Trip trip = tripService.startTrip(tripId);
            return ResponseEntity.ok(mapToResponse(trip));
        } catch (IllegalArgumentException | IllegalStateException e) {
            return ResponseEntity.badRequest().body(e.getMessage());
        }
    }

    @PostMapping("/{tripId}/complete")
    public ResponseEntity<?> completeTrip(@PathVariable Long tripId) {
        try {
            Trip trip = tripService.completeTrip(tripId);
            return ResponseEntity.ok(mapToResponse(trip));
        } catch (IllegalArgumentException | IllegalStateException e) {
            return ResponseEntity.badRequest().body(e.getMessage());
        }
    }

    @PostMapping("/{tripId}/cancel")
    public ResponseEntity<?> cancelTrip(@PathVariable Long tripId) {
        try {
            Trip trip = tripService.cancelTrip(tripId);
            return ResponseEntity.ok(mapToResponse(trip));
        } catch (IllegalArgumentException | IllegalStateException e) {
            return ResponseEntity.badRequest().body(e.getMessage());
        }
    }

    @PostMapping("/{tripId}/tracking")
    public ResponseEntity<?> updateTrackingLocation(@PathVariable Long tripId, @RequestBody LocationUpdateRequest request) {
        try {
            Trip trip = tripService.updateDriverLocation(tripId, request.getLatitude(), request.getLongitude());
            return ResponseEntity.ok(mapToResponse(trip));
        } catch (IllegalArgumentException e) {
            return ResponseEntity.badRequest().body(e.getMessage());
        }
    }

    @PostMapping("/{tripId}/rate/driver")
    public ResponseEntity<?> rateDriver(@PathVariable Long tripId, @RequestBody RatingRequest request) {
        try {
            Trip trip = tripService.rateDriver(tripId, request.getRating(), request.getReview());
            return ResponseEntity.ok(mapToResponse(trip));
        } catch (IllegalArgumentException | IllegalStateException e) {
            return ResponseEntity.badRequest().body(e.getMessage());
        }
    }

    @PostMapping("/{tripId}/rate/passenger")
    public ResponseEntity<?> ratePassenger(@PathVariable Long tripId, @RequestBody RatingRequest request) {
        try {
            Trip trip = tripService.ratePassenger(tripId, request.getRating(), request.getReview());
            return ResponseEntity.ok(mapToResponse(trip));
        } catch (IllegalArgumentException | IllegalStateException e) {
            return ResponseEntity.badRequest().body(e.getMessage());
        }
    }

    @PostMapping("/{tripId}/emergency")
    public ResponseEntity<?> triggerEmergency(@PathVariable Long tripId) {
        try {
            Trip trip = tripService.triggerEmergency(tripId);
            return ResponseEntity.ok(mapToResponse(trip));
        } catch (IllegalArgumentException e) {
            return ResponseEntity.badRequest().body(e.getMessage());
        }
    }

    @GetMapping("/{tripId}")
    public ResponseEntity<?> getTrip(@PathVariable Long tripId) {
        try {
            Trip trip = tripService.getTrip(tripId);
            return ResponseEntity.ok(mapToResponse(trip));
        } catch (IllegalArgumentException e) {
            return ResponseEntity.notFound().build();
        }
    }

    private TripResponse mapToResponse(Trip trip) {
        if (trip == null) return null;
        
        String etaMessage = "Arrived";
        if (trip.getStatus() == TripStatus.REQUESTED) {
            etaMessage = "Searching for driver...";
        } else if (trip.getStatus() == TripStatus.ACCEPTED) {
            etaMessage = "Arriving in 3 minutes";
        } else if (trip.getStatus() == TripStatus.ARRIVED) {
            etaMessage = "Driver waiting outside";
        } else if (trip.getStatus() == TripStatus.IN_PROGRESS) {
            etaMessage = "In progress";
        } else if (trip.getStatus() == TripStatus.COMPLETED) {
            etaMessage = "Completed";
        } else if (trip.getStatus() == TripStatus.CANCELLED) {
            etaMessage = "Cancelled";
        }

        String driverName = null;
        String driverPhoneNumber = null;
        String vehiclePlateNumber = null;
        String vehiclePhotoUrl = null;
        Long driverId = null;

        if (trip.getDriver() != null) {
            driverId = trip.getDriver().getId();
            driverName = trip.getDriver().getName();
            driverPhoneNumber = trip.getDriver().getPhoneNumber();
            vehiclePlateNumber = "RAA 123 B"; // Mock plate number for demonstration
            vehiclePhotoUrl = (trip.getDriver().getDriverProfile() != null && trip.getDriver().getDriverProfile().getVehicleType() == com.vora.Vora_App.model.VehicleType.CAR) 
                    ? "https://images.vora.rw/cars/toyota_corolla.jpg" 
                    : "https://images.vora.rw/motos/tvs_hlx.jpg";
        }

        return TripResponse.builder()
                .id(trip.getId())
                .passengerId(trip.getPassenger().getId())
                .passengerName(trip.getPassenger().getName())
                .driverId(driverId)
                .driverName(driverName)
                .driverPhoneNumber(driverPhoneNumber)
                .vehiclePlateNumber(vehiclePlateNumber)
                .vehiclePhotoUrl(vehiclePhotoUrl)
                .status(trip.getStatus().name())
                .fare(trip.getFare())
                .paymentMethod(trip.getPaymentMethod().name())
                .paymentStatus(trip.getPaymentStatus().name())
                .pickupAddress(trip.getPickupAddress())
                .destinationAddress(trip.getDestinationAddress())
                .driverLatitude(trip.getDriverLatitude())
                .driverLongitude(trip.getDriverLongitude())
                .etaMessage(etaMessage)
                .isCommissionFree(trip.getIsCommissionFree())
                .build();
    }
}
