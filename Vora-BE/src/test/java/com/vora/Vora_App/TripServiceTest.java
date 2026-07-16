package com.vora.Vora_App;

import com.vora.Vora_App.dto.DocumentUploadRequest;
import com.vora.Vora_App.dto.RegisterRequest;
import com.vora.Vora_App.dto.TripRequest;
import com.vora.Vora_App.model.*;
import com.vora.Vora_App.service.DriverProfileService;
import com.vora.Vora_App.service.TripService;
import com.vora.Vora_App.service.UserService;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.transaction.annotation.Transactional;

import static org.junit.jupiter.api.Assertions.*;

@SpringBootTest
@Transactional
class TripServiceTest {

    @Autowired
    private UserService userService;

    @Autowired
    private DriverProfileService driverProfileService;

    @Autowired
    private TripService tripService;

    @Test
    void testRideAndReferralWorkflow() {
        // 1. Register a Referrer Passenger (to check referral systems)
        RegisterRequest refReq = new RegisterRequest();
        refReq.setName("Referrer Passenger");
        refReq.setEmail("referrer@vora.rw");
        refReq.setPhoneNumber("+250788300300");
        refReq.setPassword("pass123");
        refReq.setRole(Role.PASSENGER);
        User referrer = userService.register(refReq);
        assertNotNull(referrer.getReferralCode());

        // 2. Register Referee Passenger using Referrer's Code
        RegisterRequest refereeReq = new RegisterRequest();
        refereeReq.setName("Referee Passenger");
        refereeReq.setEmail("referee@vora.rw");
        refereeReq.setPhoneNumber("+250788400400");
        refereeReq.setPassword("pass123");
        refereeReq.setRole(Role.PASSENGER);
        refereeReq.setReferredByCode(referrer.getReferralCode());
        User referee = userService.register(refereeReq);
        assertEquals(0.0, referee.getRideCredits());
        assertEquals(0.0, referrer.getRideCredits());

        // 3. Register and Approve a Driver (CAR)
        RegisterRequest carDriverReq = new RegisterRequest();
        carDriverReq.setName("Gatera Car Driver");
        carDriverReq.setEmail("gatera@vora.rw");
        carDriverReq.setPhoneNumber("+250788500500");
        carDriverReq.setPassword("driverpass");
        carDriverReq.setRole(Role.DRIVER);
        carDriverReq.setDriverType(DriverType.FULL_TIME);
        carDriverReq.setVehicleType(VehicleType.CAR);
        User carDriver = userService.register(carDriverReq);

        // Approve Gatera
        approveDriverHelper(carDriver.getId());
        
        // Put Gatera online at Kigali Heights coordinates (-1.9441, 30.0889)
        userService.switchMode(carDriver.getId(), "DRIVER");
        userService.toggleOnline(carDriver.getId(), true);
        userService.updateLocation(carDriver.getId(), -1.9441, 30.0889);

        // 4. Register and Approve a Driver (MOTO) - closer than Gatera
        RegisterRequest motoDriverReq = new RegisterRequest();
        motoDriverReq.setName("Shema Moto Driver");
        motoDriverReq.setEmail("shema@vora.rw");
        motoDriverReq.setPhoneNumber("+250788600600");
        motoDriverReq.setPassword("motopass");
        motoDriverReq.setRole(Role.DRIVER);
        motoDriverReq.setDriverType(DriverType.CASUAL);
        motoDriverReq.setVehicleType(VehicleType.MOTO);
        User motoDriver = userService.register(motoDriverReq);

        approveDriverHelper(motoDriver.getId());
        userService.switchMode(motoDriver.getId(), "DRIVER");
        userService.toggleOnline(motoDriver.getId(), true);
        // Put Shema at Kimironko coordinates (-1.9360, 30.1260)
        userService.updateLocation(motoDriver.getId(), -1.9360, 30.1260);

        // 5. Referee passenger requests a Moto from Kimironko Market (-1.9361, 30.1259) to Kigali Heights (-1.9440, 30.0890)
        // Shema is extremely close (meters away). Gatera is a Car, so Gatera should NOT match a MOTO request.
        TripRequest tripReq = new TripRequest();
        tripReq.setPassengerId(referee.getId());
        tripReq.setPickupLatitude(-1.9361);
        tripReq.setPickupLongitude(30.1259);
        tripReq.setPickupAddress("Kimironko Market");
        tripReq.setDestinationLatitude(-1.9440);
        tripReq.setDestinationLongitude(30.0890);
        tripReq.setDestinationAddress("Kigali Heights");
        tripReq.setPaymentMethod("MTN_MOMO");
        tripReq.setRequestedVehicleType("MOTO");

        Trip trip = tripService.requestTrip(tripReq);
        assertNotNull(trip.getId());
        assertEquals(TripStatus.REQUESTED, trip.getStatus());
        assertEquals(motoDriver.getId(), trip.getDriver().getId(), "Should match with the closest online MOTO driver");
        assertTrue(trip.getFare() > 400.0, "Fare should include distance rate");
        assertTrue(trip.getIsCommissionFree());

        // 6. Complete Trip Lifecycle
        trip = tripService.acceptTrip(trip.getId(), motoDriver.getId());
        assertEquals(TripStatus.ACCEPTED, trip.getStatus());
        
        User driverUserAfterAccept = userService.getUser(motoDriver.getId());
        assertFalse(driverUserAfterAccept.getDriverProfile().getIsOnline(), "Driver should be set offline/busy while in a ride");

        trip = tripService.driverArrive(trip.getId());
        assertEquals(TripStatus.ARRIVED, trip.getStatus());

        trip = tripService.startTrip(trip.getId());
        assertEquals(TripStatus.IN_PROGRESS, trip.getStatus());

        trip = tripService.updateDriverLocation(trip.getId(), -1.9400, 30.1000);
        assertEquals(-1.9400, trip.getDriverLatitude());

        trip = tripService.completeTrip(trip.getId());
        assertEquals(TripStatus.COMPLETED, trip.getStatus());
        assertEquals(PaymentStatus.COMPLETED, trip.getPaymentStatus());
        
        User driverUserAfterComplete = userService.getUser(motoDriver.getId());
        assertTrue(driverUserAfterComplete.getDriverProfile().getIsOnline(), "Driver should return to ONLINE availability after trip");

        // 7. Verify Referral reward triggered (referee completes first ride -> both earn 1000 RWF credits)
        User updatedReferee = userService.getUser(referee.getId());
        User updatedReferrer = userService.getUser(referrer.getId());
        assertEquals(1000.0, updatedReferee.getRideCredits());
        assertEquals(1000.0, updatedReferrer.getRideCredits());

        // 8. Safety button check
        trip = tripService.triggerEmergency(trip.getId());
        assertEquals(TripStatus.COMPLETED, trip.getStatus());

        // 9. Ratings averaging check
        trip = tripService.rateDriver(trip.getId(), 5, "Amazing ride!");
        trip = tripService.ratePassenger(trip.getId(), 4, "Polite passenger");

        assertEquals(5, trip.getRatingToDriver());
        assertEquals(4, trip.getRatingToPassenger());

        User ratedDriverUser = userService.getUser(motoDriver.getId());
        User ratedPassenger = userService.getUser(referee.getId());

        assertEquals(5.0, ratedDriverUser.getDriverProfile().getRatingAsDriver());
        assertEquals(4.0, ratedPassenger.getRatingAsPassenger(), "Passenger starts at 5.0 default, first rating 4 -> average is 4.0");
    }

    private void approveDriverHelper(Long driverId) {
        DocumentUploadRequest docRequest = new DocumentUploadRequest();
        docRequest.setNationalIdUrl("url");
        docRequest.setLicenseUrl("url");
        docRequest.setInsuranceUrl("url");
        docRequest.setRegistrationUrl("url");
        docRequest.setSelfieUrl("url");
        docRequest.setVehiclePhotosUrl("url");
        
        DriverProfile p = driverProfileService.submitDocuments(driverId, docRequest);
        driverProfileService.simulateAiCheck(p.getId());
        driverProfileService.adminApprove(p.getId(), true, null);
    }
}
