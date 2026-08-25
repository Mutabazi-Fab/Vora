package com.vora.Vora_App.repository;

import com.vora.Vora_App.model.DriverProfile;
import com.vora.Vora_App.model.VerificationStatus;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;

@Repository
public interface DriverProfileRepository extends JpaRepository<DriverProfile, Long> {
    Optional<DriverProfile> findByUserId(Long userId);

    List<DriverProfile> findByStatus(VerificationStatus status);

    List<DriverProfile> findByIsOnlineAndStatus(Boolean isOnline, VerificationStatus status);

    List<DriverProfile> findByOwnerPhoneNumberAndStatus(String ownerPhoneNumber, VerificationStatus status);
}
