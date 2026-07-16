package com.vora.Vora_App.controller;

import com.vora.Vora_App.dto.AuthRequest;
import com.vora.Vora_App.dto.AuthResponse;
import com.vora.Vora_App.dto.LocationUpdateRequest;
import com.vora.Vora_App.dto.RegisterRequest;
import com.vora.Vora_App.model.DriverType;
import com.vora.Vora_App.model.User;
import com.vora.Vora_App.model.VehicleType;
import com.vora.Vora_App.service.UserService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/auth")
public class AuthController {

    @Autowired
    private UserService userService;

    @PostMapping("/register")
    public ResponseEntity<?> register(@RequestBody RegisterRequest request) {
        try {
            User registeredUser = userService.register(request);
            return ResponseEntity.ok(registeredUser);
        } catch (IllegalArgumentException e) {
            return ResponseEntity.badRequest().body(e.getMessage());
        }
    }

    @PostMapping("/login")
    public ResponseEntity<?> login(@RequestBody AuthRequest request) {
        try {
            AuthResponse response = userService.login(request);
            return ResponseEntity.ok(response);
        } catch (IllegalArgumentException e) {
            return ResponseEntity.badRequest().body(e.getMessage());
        }
    }

    @PostMapping("/users/{userId}/become-driver")
    public ResponseEntity<?> becomeDriver(@PathVariable Long userId, 
                                          @RequestParam(required = false) DriverType driverType,
                                          @RequestParam(required = false) VehicleType vehicleType) {
        try {
            User upgradedUser = userService.applyToBeDriver(userId, driverType, vehicleType);
            return ResponseEntity.ok(upgradedUser);
        } catch (IllegalArgumentException | IllegalStateException e) {
            return ResponseEntity.badRequest().body(e.getMessage());
        }
    }

    @PostMapping("/users/{userId}/switch-mode")
    public ResponseEntity<?> switchMode(@PathVariable Long userId, @RequestParam String mode) {
        try {
            User updatedUser = userService.switchMode(userId, mode);
            return ResponseEntity.ok(updatedUser);
        } catch (IllegalArgumentException | IllegalStateException e) {
            return ResponseEntity.badRequest().body(e.getMessage());
        }
    }

    @PostMapping("/drivers/{driverId}/location")
    public ResponseEntity<?> updateLocation(@PathVariable Long driverId, @RequestBody LocationUpdateRequest request) {
        try {
            User updatedDriver = userService.updateLocation(driverId, request.getLatitude(), request.getLongitude());
            return ResponseEntity.ok(updatedDriver);
        } catch (IllegalArgumentException | IllegalStateException e) {
            return ResponseEntity.badRequest().body(e.getMessage());
        }
    }

    @PostMapping("/drivers/{driverId}/online")
    public ResponseEntity<?> toggleOnline(@PathVariable Long driverId, @RequestParam Boolean isOnline) {
        try {
            User updatedDriver = userService.toggleOnline(driverId, isOnline);
            return ResponseEntity.ok(updatedDriver);
        } catch (IllegalArgumentException | IllegalStateException e) {
            return ResponseEntity.badRequest().body(e.getMessage());
        }
    }

    @GetMapping("/users/{userId}")
    public ResponseEntity<?> getUser(@PathVariable Long userId) {
        try {
            User user = userService.getUser(userId);
            return ResponseEntity.ok(user);
        } catch (IllegalArgumentException e) {
            return ResponseEntity.notFound().build();
        }
    }
}
