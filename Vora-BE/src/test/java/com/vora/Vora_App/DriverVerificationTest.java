package com.vora.Vora_App;

import com.vora.Vora_App.dto.DocumentUploadRequest;
import com.vora.Vora_App.dto.RegisterRequest;
import com.vora.Vora_App.model.*;
import com.vora.Vora_App.service.DriverProfileService;
import com.vora.Vora_App.service.UserService;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.transaction.annotation.Transactional;

import static org.junit.jupiter.api.Assertions.*;

@SpringBootTest
@Transactional
class DriverVerificationTest {

    @Autowired
    private UserService userService;

    @Autowired
    private DriverProfileService driverProfileService;

    @Test
    void testDriverVerificationAndModeSwitching() {
        // 1. Register a standard passenger user first (Fabrice)
        RegisterRequest registerRequest = new RegisterRequest();
        registerRequest.setName("Fabrice");
        registerRequest.setEmail("fabrice@vora.rw");
        registerRequest.setPhoneNumber("+250788111222");
        registerRequest.setPassword("securepass");
        registerRequest.setRole(Role.PASSENGER);

        User user = userService.register(registerRequest);
        assertNotNull(user.getId());
        assertEquals("PASSENGER", user.getActiveMode());
        assertNull(user.getDriverProfile());

        // Attempting to switch to DRIVER mode should fail since no profile exists
        assertThrows(IllegalStateException.class, () -> {
            userService.switchMode(user.getId(), "DRIVER");
        });

        // 2. Upgrade account by applying to be a driver
        User upgradedUser = userService.applyToBeDriver(user.getId(), DriverType.PART_TIME, VehicleType.MOTO);
        assertNotNull(upgradedUser.getDriverProfile());
        assertEquals(VerificationStatus.PENDING_AI, upgradedUser.getDriverProfile().getStatus());

        // Attempting to switch to DRIVER mode should still fail because verification is not APPROVED
        assertThrows(IllegalStateException.class, () -> {
            userService.switchMode(user.getId(), "DRIVER");
        });

        // 3. Submit documents
        DocumentUploadRequest docRequest = new DocumentUploadRequest();
        docRequest.setNationalIdUrl("https://vora.rw/id.jpg");
        docRequest.setLicenseUrl("https://vora.rw/license.jpg");
        docRequest.setInsuranceUrl("https://vora.rw/insurance.jpg");
        docRequest.setRegistrationUrl("https://vora.rw/registration.jpg");
        docRequest.setSelfieUrl("https://vora.rw/selfie.jpg");
        docRequest.setVehiclePhotosUrl("https://vora.rw/vehicle.jpg");
        docRequest.setOwnerPhoneNumber("+250788333444");
        docRequest.setOwnerApprovalType(OwnerApprovalType.OWNER_APP_CONFIRMATION);

        DriverProfile profile = driverProfileService.submitDocuments(user.getId(), docRequest);
        assertNotNull(profile.getId());
        assertEquals(VerificationStatus.PENDING_AI, profile.getStatus());
        assertFalse(profile.getAiChecked());

        // 4. Trigger AI verification pre-checks
        profile = driverProfileService.simulateAiCheck(profile.getId());
        assertTrue(profile.getAiChecked());
        assertEquals(VerificationStatus.PENDING_OWNER, profile.getStatus());

        // 5. Vehicle owner approves
        profile = driverProfileService.approveByOwner(profile.getId());
        assertTrue(profile.getOwnerApproved());
        assertEquals(VerificationStatus.PENDING_HUMAN, profile.getStatus());

        // 6. Admin approves the profile
        profile = driverProfileService.adminApprove(profile.getId(), true, null);
        assertEquals(VerificationStatus.APPROVED, profile.getStatus());
        assertTrue(profile.getHumanApproved());

        // 7. Verify Fabrice can now switch between Passenger and Driver mode
        User verifiedUser = userService.getUser(user.getId());
        assertNotNull(verifiedUser.getDriverProfile());
        assertEquals(VerificationStatus.APPROVED, verifiedUser.getDriverProfile().getStatus());

        // Switch to Driver mode
        verifiedUser = userService.switchMode(user.getId(), "DRIVER");
        assertEquals("DRIVER", verifiedUser.getActiveMode());

        // Test going online now that the mode is switched and profile is approved
        userService.toggleOnline(user.getId(), true);
        User onlineDriver = userService.getUser(user.getId());
        assertTrue(onlineDriver.getDriverProfile().getIsOnline());

        // Switch back to Passenger mode
        verifiedUser = userService.switchMode(user.getId(), "PASSENGER");
        assertEquals("PASSENGER", verifiedUser.getActiveMode());
    }
}
