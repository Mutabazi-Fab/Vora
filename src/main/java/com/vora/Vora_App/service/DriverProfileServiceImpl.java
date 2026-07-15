package com.vora.Vora_App.service;

import com.vora.Vora_App.dto.DocumentUploadRequest;
import com.vora.Vora_App.model.*;
import com.vora.Vora_App.repository.DriverProfileRepository;
import com.vora.Vora_App.repository.UserRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
@Transactional
public class DriverProfileServiceImpl implements DriverProfileService {

    @Autowired
    private DriverProfileRepository driverProfileRepository;

    @Autowired
    private UserRepository userRepository;

    @Override
    public DriverProfile submitDocuments(Long userId, DocumentUploadRequest request) {
        User user = userRepository.findById(userId)
                .orElseThrow(() -> new IllegalArgumentException("User not found"));

        DriverProfile profile = user.getDriverProfile();
        
        // Auto-create profile if user hasn't initialized one yet
        if (profile == null) {
            profile = DriverProfile.builder()
                    .user(user)
                    .driverType(DriverType.CASUAL)
                    .vehicleType(VehicleType.MOTO)
                    .build();
            profile = driverProfileRepository.save(profile);
            user.setDriverProfile(profile);
            userRepository.save(user);
        }

        profile.setNationalIdUrl(request.getNationalIdUrl());
        profile.setLicenseUrl(request.getLicenseUrl());
        profile.setInsuranceUrl(request.getInsuranceUrl());
        profile.setRegistrationUrl(request.getRegistrationUrl());
        profile.setSelfieUrl(request.getSelfieUrl());
        profile.setVehiclePhotosUrl(request.getVehiclePhotosUrl());
        profile.setOwnerPhoneNumber(request.getOwnerPhoneNumber());
        profile.setOwnerApprovalType(request.getOwnerApprovalType());
        profile.setSignedAuthorizationUrl(request.getSignedAuthorizationUrl());
        profile.setStatus(VerificationStatus.PENDING_AI);
        profile.setAiChecked(false);
        profile.setOwnerApproved(false);

        return driverProfileRepository.save(profile);
    }

    @Override
    public DriverProfile simulateAiCheck(Long profileId) {
        DriverProfile p = driverProfileRepository.findById(profileId)
                .orElseThrow(() -> new IllegalArgumentException("Driver profile not found"));

        // Simulate AI checking documents
        boolean allDocsPresent = p.getNationalIdUrl() != null && !p.getNationalIdUrl().isEmpty() &&
                p.getLicenseUrl() != null && !p.getLicenseUrl().isEmpty() &&
                p.getInsuranceUrl() != null && !p.getInsuranceUrl().isEmpty() &&
                p.getRegistrationUrl() != null && !p.getRegistrationUrl().isEmpty() &&
                p.getSelfieUrl() != null && !p.getSelfieUrl().isEmpty() &&
                p.getVehiclePhotosUrl() != null && !p.getVehiclePhotosUrl().isEmpty();

        if (allDocsPresent) {
            p.setIsIdReadable(true);
            p.setIsLicenseValid(true);
            p.setIsSelfieMatched(true);
            p.setIsPlateVisible(true);
            p.setIsInsuranceValid(true);
        } else {
            p.setRejectionReason("AI check failed: One or more documents are missing or unreadable");
            p.setStatus(VerificationStatus.REJECTED);
            p.setAiChecked(true);
            return driverProfileRepository.save(p);
        }

        p.setAiChecked(true);

        // Check if owner verification is needed
        if (p.getOwnerPhoneNumber() != null && !p.getOwnerPhoneNumber().isEmpty() 
                && p.getOwnerApprovalType() == OwnerApprovalType.OWNER_APP_CONFIRMATION) {
            p.setStatus(VerificationStatus.PENDING_OWNER);
        } else {
            if (p.getOwnerApprovalType() == OwnerApprovalType.SIGNED_LETTER) {
                p.setOwnerApproved(p.getSignedAuthorizationUrl() != null && !p.getSignedAuthorizationUrl().isEmpty());
            } else {
                p.setOwnerApproved(true);
            }
            p.setStatus(VerificationStatus.PENDING_HUMAN);
        }

        return driverProfileRepository.save(p);
    }

    @Override
    public DriverProfile approveByOwner(Long profileId) {
        DriverProfile p = driverProfileRepository.findById(profileId)
                .orElseThrow(() -> new IllegalArgumentException("Driver profile not found"));

        p.setOwnerApproved(true);
        if (p.getStatus() == VerificationStatus.PENDING_OWNER) {
            p.setStatus(VerificationStatus.PENDING_HUMAN);
        }

        return driverProfileRepository.save(p);
    }

    @Override
    public DriverProfile adminApprove(Long profileId, Boolean approve, String rejectionReason) {
        DriverProfile p = driverProfileRepository.findById(profileId)
                .orElseThrow(() -> new IllegalArgumentException("Driver profile not found"));

        if (approve) {
            if (!p.getAiChecked() || !p.getOwnerApproved()) {
                throw new IllegalStateException("Cannot approve driver. AI checks or Owner approval still pending.");
            }
            p.setStatus(VerificationStatus.APPROVED);
            p.setHumanApproved(true);
        } else {
            p.setStatus(VerificationStatus.REJECTED);
            p.setHumanApproved(false);
            p.setRejectionReason(rejectionReason);
        }

        return driverProfileRepository.save(p);
    }

    @Override
    public DriverProfile getProfile(Long userId) {
        return driverProfileRepository.findByUserId(userId)
                .orElseThrow(() -> new IllegalArgumentException("No driver profile found for user ID: " + userId));
    }
}
