package com.vora.Vora_App.controller;

import com.vora.Vora_App.dto.ScheduleRequest;
import com.vora.Vora_App.model.DriverSchedule;
import com.vora.Vora_App.service.SchedulerService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/schedules")
public class DriverScheduleController {

    @Autowired
    private SchedulerService schedulerService;

    @PostMapping("/drivers/{driverId}")
    public ResponseEntity<?> createSchedule(@PathVariable Long driverId, @RequestBody ScheduleRequest request) {
        try {
            DriverSchedule schedule = schedulerService.createSchedule(driverId, request);
            return ResponseEntity.ok(schedule);
        } catch (IllegalArgumentException e) {
            return ResponseEntity.badRequest().body(e.getMessage());
        }
    }

    @GetMapping("/drivers/{driverId}")
    public ResponseEntity<?> getSchedules(@PathVariable Long driverId) {
        try {
            List<DriverSchedule> schedules = schedulerService.getSchedules(driverId);
            return ResponseEntity.ok(schedules);
        } catch (IllegalArgumentException e) {
            return ResponseEntity.badRequest().body(e.getMessage());
        }
    }

    @DeleteMapping("/{scheduleId}")
    public ResponseEntity<?> deleteSchedule(@PathVariable Long scheduleId) {
        try {
            schedulerService.deleteSchedule(scheduleId);
            return ResponseEntity.ok().build();
        } catch (IllegalArgumentException e) {
            return ResponseEntity.badRequest().body(e.getMessage());
        }
    }
}
