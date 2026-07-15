package com.vora.Vora_App.service;

import com.vora.Vora_App.dto.TripRequest;
import com.vora.Vora_App.model.Trip;

public interface TripService {
    Trip requestTrip(TripRequest request);
    Trip acceptTrip(Long tripId, Long driverId);
    Trip driverArrive(Long tripId);
    Trip startTrip(Long tripId);
    Trip completeTrip(Long tripId);
    Trip cancelTrip(Long tripId);
    Trip updateDriverLocation(Long tripId, Double latitude, Double longitude);
    Trip ratePassenger(Long tripId, Integer rating, String review);
    Trip rateDriver(Long tripId, Integer rating, String review);
    Trip triggerEmergency(Long tripId);
    Trip getTrip(Long tripId);
}
