package com.vora.Vora_App.service;

import com.vora.Vora_App.dto.AuthRequest;
import com.vora.Vora_App.dto.AuthResponse;
import com.vora.Vora_App.dto.RegisterRequest;
import com.vora.Vora_App.model.*;
import com.vora.Vora_App.repository.DriverProfileRepository;
import com.vora.Vora_App.repository.ReferralLogRepository;
import com.vora.Vora_App.repository.UserRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.Optional;
import java.util.UUID;

@Service
@Transactional
public class UserServiceImpl implements UserService {

    @Autowired
    private UserRepository userRepository;

    @Autowired
    private DriverProfileRepository driverProfileRepository;

    @Autowired
    private ReferralLogRepository referralLogRepository;

    @Override
    public User register(RegisterRequest request) {
        if (userRepository.findByEmail(request.getEmail()).isPresent()) {
            throw new IllegalArgumentException("Email already in use");
        }
        if (userRepository.findByPhoneNumber(request.getPhoneNumber()).isPresent()) {
            throw new IllegalArgumentException("Phone number already in use");
        }

        // Generate unique referral code: VORA-XXXX
        String generatedCode = "VORA-" + request.getName().replaceAll("\\s+", "").toUpperCase() 
                + "-" + UUID.randomUUID().toString().substring(0, 4).toUpperCase();

        User user = User.builder()
                .name(request.getName())
                .email(request.getEmail())
                .phoneNumber(request.getPhoneNumber())
                .password(request.getPassword()) // Plain text for MVP / demo purposes
                .activeMode("PASSENGER") // Defaults to PASSENGER mode
                .referralCode(generatedCode)
                .referredByCode(request.getReferredByCode())
                .build();

        User savedUser = userRepository.save(user);

        // Process referral code if provided
        if (request.getReferredByCode() != null && !request.getReferredByCode().isEmpty()) {
            Optional<User> referrerOpt = userRepository.findByReferralCode(request.getReferredByCode());
            if (referrerOpt.isPresent()) {
                User referrer = referrerOpt.get();
                ReferralLog log = ReferralLog.builder()
                        .referrer(referrer)
                        .referee(savedUser)
                        .rewardGranted(false)
                        .refereeCompletedRidesCount(0)
                        .build();
                referralLogRepository.save(log);
            }
        }

        // If registered as role DRIVER, auto-create a pending DriverProfile
        if (request.getRole() == Role.DRIVER) {
            applyToBeDriver(savedUser.getId(), request.getDriverType(), request.getVehicleType());
        }

        return userRepository.findById(savedUser.getId()).orElse(savedUser);
    }

    @Override
    public AuthResponse login(AuthRequest request) {
        User user = userRepository.findByEmail(request.getEmail())
                .orElseThrow(() -> new IllegalArgumentException("Invalid email or password"));

        if (!user.getPassword().equals(request.getPassword())) {
            throw new IllegalArgumentException("Invalid email or password");
        }

        boolean isDriverApproved = user.getDriverProfile() != null && 
                user.getDriverProfile().getStatus() == VerificationStatus.APPROVED;

        return new AuthResponse(
                user.getId(),
                user.getName(),
                user.getEmail(),
                user.getActiveMode(),
                isDriverApproved,
                user.getReferralCode(),
                user.getRideCredits(),
                "Login successful"
        );
    }

    @Override
    public User switchMode(Long userId, String mode) {
        User user = getUser(userId);
        String targetMode = mode.toUpperCase();
        
        if (targetMode.equals("DRIVER")) {
            if (user.getDriverProfile() == null) {
                throw new IllegalStateException("You must apply and be verified to become a driver first.");
            }
            if (user.getDriverProfile().getStatus() != VerificationStatus.APPROVED) {
                throw new IllegalStateException("Your driver profile is not approved yet. Current status: " + user.getDriverProfile().getStatus());
            }
        } else if (!targetMode.equals("PASSENGER")) {
            throw new IllegalArgumentException("Invalid mode. Choose PASSENGER or DRIVER.");
        }

        user.setActiveMode(targetMode);
        return userRepository.save(user);
    }

    @Override
    public User applyToBeDriver(Long userId, DriverType driverType, VehicleType vehicleType) {
        User user = getUser(userId);
        
        if (user.getDriverProfile() != null) {
            throw new IllegalStateException("A driver profile already exists for this user.");
        }

        DriverProfile profile = DriverProfile.builder()
                .user(user)
                .driverType(driverType != null ? driverType : DriverType.CASUAL)
                .vehicleType(vehicleType != null ? vehicleType : VehicleType.MOTO)
                .status(VerificationStatus.PENDING_AI)
                .isOnline(false)
                .ratingAsDriver(5.0)
                .ratingAsDriverCount(0)
                .build();

        driverProfileRepository.save(profile);
        user.setDriverProfile(profile);
        return userRepository.save(user);
    }

    @Override
    public User toggleOnline(Long driverId, Boolean isOnline) {
        User driver = getUser(driverId);
        DriverProfile profile = driver.getDriverProfile();
        
        if (profile == null) {
            throw new IllegalStateException("User does not have a driver profile");
        }
        if (isOnline && profile.getStatus() != VerificationStatus.APPROVED) {
            throw new IllegalStateException("Driver verification is pending approval. Cannot go online.");
        }
        
        profile.setIsOnline(isOnline);
        driverProfileRepository.save(profile);
        return userRepository.save(driver);
    }

    @Override
    public User updateLocation(Long driverId, Double latitude, Double longitude) {
        User driver = getUser(driverId);
        DriverProfile profile = driver.getDriverProfile();
        
        if (profile == null) {
            throw new IllegalStateException("User does not have a driver profile");
        }
        
        profile.setCurrentLatitude(latitude);
        profile.setCurrentLongitude(longitude);
        driverProfileRepository.save(profile);
        return userRepository.save(driver);
    }

    @Override
    public User getUser(Long userId) {
        return userRepository.findById(userId)
                .orElseThrow(() -> new IllegalArgumentException("User not found with ID: " + userId));
    }
}
