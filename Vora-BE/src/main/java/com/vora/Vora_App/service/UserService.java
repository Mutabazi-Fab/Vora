package com.vora.Vora_App.service;

import com.vora.Vora_App.dto.AuthRequest;
import com.vora.Vora_App.dto.AuthResponse;
import com.vora.Vora_App.dto.RegisterRequest;
import com.vora.Vora_App.model.DriverType;
import com.vora.Vora_App.model.User;
import com.vora.Vora_App.model.VehicleType;

public interface UserService {
    User register(RegisterRequest request);

    AuthResponse login(AuthRequest request);

    User switchMode(Long userId, String mode);

    User applyToBeDriver(Long userId, DriverType driverType, VehicleType vehicleType);

    User toggleOnline(Long driverId, Boolean isOnline);

    User updateLocation(Long driverId, Double latitude, Double longitude);

    User getUser(Long userId);
}
