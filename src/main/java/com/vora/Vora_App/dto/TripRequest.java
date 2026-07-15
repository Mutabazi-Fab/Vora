package com.vora.Vora_App.dto;

import lombok.Getter;
import lombok.Setter;

@Getter
@Setter
public class TripRequest {
    private Long passengerId;
    private Double pickupLatitude;
    private Double pickupLongitude;
    private String pickupAddress;
    private Double destinationLatitude;
    private Double destinationLongitude;
    private String destinationAddress;
    private String paymentMethod; // CASH, MTN_MOMO, AIRTEL_MONEY
    private String requestedVehicleType; // CAR or MOTO
}
