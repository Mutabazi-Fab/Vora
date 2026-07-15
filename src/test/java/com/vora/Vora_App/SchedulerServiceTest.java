package com.vora.Vora_App;

import com.vora.Vora_App.dto.DocumentUploadRequest;
import com.vora.Vora_App.dto.RegisterRequest;
import com.vora.Vora_App.dto.ScheduleRequest;
import com.vora.Vora_App.model.*;
import com.vora.Vora_App.service.DriverProfileService;
import com.vora.Vora_App.service.SchedulerService;
import com.vora.Vora_App.service.UserService;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.transaction.annotation.Transactional;

import java.time.DayOfWeek;
import java.time.LocalDateTime;
import java.time.LocalTime;
import java.time.format.DateTimeFormatter;
import java.util.List;

import static org.junit.jupiter.api.Assertions.*;

@SpringBootTest
@Transactional
class SchedulerServiceTest {

    @Autowired
    private UserService userService;

    @Autowired
    private DriverProfileService driverProfileService;

    @Autowired
    private SchedulerService schedulerService;

    @Test
    void testDriverAutomatedScheduling() {
        // 1. Register and Approve Driver
        RegisterRequest registerRequest = new RegisterRequest();
        registerRequest.setName("Schedule Test Driver");
        registerRequest.setEmail("scheduletest@vora.rw");
        registerRequest.setPhoneNumber("+250788999999");
        registerRequest.setPassword("securepass");
        registerRequest.setRole(Role.DRIVER);
        registerRequest.setDriverType(DriverType.CASUAL);
        registerRequest.setVehicleType(VehicleType.CAR);

        User driver = userService.register(registerRequest);
        approveDriverHelper(driver.getId());
        
        // Mode switch to DRIVER is required to make them active
        userService.switchMode(driver.getId(), "DRIVER");

        // Initially driver is offline
        driver = userService.getUser(driver.getId());
        assertFalse(driver.getDriverProfile().getIsOnline());

        // 2. Set driver location so they are active
        userService.updateLocation(driver.getId(), -1.9441, 30.0889);

        // 3. Create schedule for TODAY matching current hour
        LocalDateTime now = LocalDateTime.now();
        DayOfWeek today = now.getDayOfWeek();
        LocalTime startTime = now.toLocalTime().minusHours(1);
        LocalTime endTime = now.toLocalTime().plusHours(1);

        DateTimeFormatter formatter = DateTimeFormatter.ofPattern("HH:mm");
        ScheduleRequest activeReq = new ScheduleRequest();
        activeReq.setDayOfWeek(today.name());
        activeReq.setStartTime(startTime.format(formatter));
        activeReq.setEndTime(endTime.format(formatter));

        DriverSchedule activeSchedule = schedulerService.createSchedule(driver.getId(), activeReq);
        assertNotNull(activeSchedule.getId());

        List<DriverSchedule> driverSchedules = schedulerService.getSchedules(driver.getId());
        assertEquals(1, driverSchedules.size());

        // Run Scheduler Job check -> should toggle driver profile online
        schedulerService.runSchedulerCheck();

        User onlineDriver = userService.getUser(driver.getId());
        assertTrue(onlineDriver.getDriverProfile().getIsOnline(), "Driver profile should be set online because current time matches schedule");

        // 4. Test schedule cleanup
        schedulerService.deleteSchedule(activeSchedule.getId());
        assertEquals(0, schedulerService.getSchedules(driver.getId()).size());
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
