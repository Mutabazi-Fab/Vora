package com.vora.Vora_App.repository;

import com.vora.Vora_App.model.Trip;
import com.vora.Vora_App.model.TripStatus;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;

@Repository
public interface TripRepository extends JpaRepository<Trip, Long> {
    List<Trip> findByPassengerId(Long passengerId);
    List<Trip> findByDriverId(Long driverId);
    List<Trip> findByDriverIdAndStatusIn(Long driverId, List<TripStatus> statuses);
    List<Trip> findByPassengerIdAndStatusIn(Long passengerId, List<TripStatus> statuses);
}
