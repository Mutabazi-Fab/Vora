package com.vora.Vora_App.service;

import com.vora.Vora_App.dto.ScheduleRequest;
import com.vora.Vora_App.model.*;
import com.vora.Vora_App.repository.DriverProfileRepository;
import com.vora.Vora_App.repository.DriverScheduleRepository;
import com.vora.Vora_App.repository.TripRepository;
import com.vora.Vora_App.repository.UserRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.DayOfWeek;
import java.time.LocalDateTime;
import java.time.LocalTime;
import java.time.format.DateTimeFormatter;
import java.util.Arrays;
import java.util.List;

@Service
@Transactional
public class SchedulerService {

    @Autowired
    private DriverScheduleRepository scheduleRepository;

    @Autowired
    private UserRepository userRepository;

    @Autowired
    private DriverProfileRepository driverProfileRepository;

    @Autowired
    private TripRepository tripRepository;

    public DriverSchedule createSchedule(Long driverId, ScheduleRequest request) {
        User driver = userRepository.findById(driverId)
                .orElseThrow(() -> new IllegalArgumentException("Driver not found"));

        if (driver.getDriverProfile() == null) {
            throw new IllegalArgumentException("User does not have a driver profile. Apply to drive first.");
        }

        DayOfWeek day;
        try {
            day = DayOfWeek.valueOf(request.getDayOfWeek().toUpperCase());
        } catch (IllegalArgumentException e) {
            throw new IllegalArgumentException("Invalid day of week. Example: MONDAY, TUESDAY");
        }

        LocalTime start = LocalTime.parse(request.getStartTime(), DateTimeFormatter.ofPattern("HH:mm"));
        LocalTime end = LocalTime.parse(request.getEndTime(), DateTimeFormatter.ofPattern("HH:mm"));

        if (start.isAfter(end)) {
            throw new IllegalArgumentException("Start time must be before end time");
        }

        DriverSchedule schedule = DriverSchedule.builder()
                .driver(driver)
                .dayOfWeek(day)
                .startTime(start)
                .endTime(end)
                .build();

        return scheduleRepository.save(schedule);
    }

    public List<DriverSchedule> getSchedules(Long driverId) {
        return scheduleRepository.findByDriverId(driverId);
    }

    public void deleteSchedule(Long scheduleId) {
        scheduleRepository.deleteById(scheduleId);
    }

    @Scheduled(fixedRate = 60000)
    public void runSchedulerCheck() {
        LocalDateTime now = LocalDateTime.now();
        DayOfWeek currentDay = now.getDayOfWeek();
        LocalTime currentTime = now.toLocalTime();

        System.out.println("Running Vora-App Scheduler Check at " + now.format(DateTimeFormatter.ISO_LOCAL_DATE_TIME));

        List<DriverSchedule> todaysSchedules = scheduleRepository.findByDayOfWeek(currentDay);

        for (DriverSchedule schedule : todaysSchedules) {
            User driver = schedule.getDriver();
            DriverProfile profile = driver.getDriverProfile();
            
            if (profile == null) {
                continue;
            }

            boolean withinSchedule = !currentTime.isBefore(schedule.getStartTime()) && !currentTime.isAfter(schedule.getEndTime());

            if (withinSchedule) {
                if (!profile.getIsOnline() && profile.getStatus() == VerificationStatus.APPROVED) {
                    profile.setIsOnline(true);
                    driverProfileRepository.save(profile);
                    System.out.println("Schedule Match: Driver " + driver.getName() + " auto-set ONLINE.");
                }
            } else {
                if (profile.getIsOnline()) {
                    boolean hasOtherActiveSchedule = false;
                    List<DriverSchedule> allDriverSchedulesToday = scheduleRepository.findByDriverId(driver.getId());
                    for (DriverSchedule ds : allDriverSchedulesToday) {
                        if (ds.getDayOfWeek() == currentDay) {
                            if (!currentTime.isBefore(ds.getStartTime()) && !currentTime.isAfter(ds.getEndTime())) {
                                hasOtherActiveSchedule = true;
                                break;
                            }
                        }
                    }

                    if (!hasOtherActiveSchedule) {
                        boolean hasActiveTrip = !tripRepository.findByDriverIdAndStatusIn(
                                driver.getId(),
                                Arrays.asList(TripStatus.ACCEPTED, TripStatus.ARRIVED, TripStatus.IN_PROGRESS)
                        ).isEmpty();

                        if (!hasActiveTrip) {
                            profile.setIsOnline(false);
                            driverProfileRepository.save(profile);
                            System.out.println("Schedule Exceeded: Driver " + driver.getName() + " auto-set OFFLINE.");
                        }
                    }
                }
            }
        }
    }
}
