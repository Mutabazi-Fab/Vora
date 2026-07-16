package com.vora.Vora_App.dto;

import lombok.Builder;
import lombok.Getter;
import lombok.Setter;

@Getter
@Setter
@Builder
public class TripResponse {
    private Long id;
    private Long passengerId;
    private String passengerName;
    private Long driverId;
    private String driverName;
    private String driverPhoneNumber;
    private String vehiclePlateNumber; // Simulated / derived or static for now
    private String vehiclePhotoUrl;    // From verification
    private String status;
    private Double fare;
    private String paymentMethod;
    private String paymentStatus;
    private String pickupAddress;
    private String destinationAddress;
    private Double driverLatitude;
    private Double driverLongitude;
    private String etaMessage; // e.g. "Arriving in 3 minutes"
    private Boolean isCommissionFree;
}
