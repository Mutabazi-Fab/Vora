package com.vora.Vora_App.controller;

import com.vora.Vora_App.dto.ZoneResponse;
import com.vora.Vora_App.service.ZoneService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.List;

@RestController
@RequestMapping("/api/zones")
public class ZoneController {

    @Autowired
    private ZoneService zoneService;

    @GetMapping("/availability")
    public ResponseEntity<List<ZoneResponse>> getAvailabilityZones() {
        List<ZoneResponse> zones = zoneService.getAvailabilityZones();
        return ResponseEntity.ok(zones);
    }
}
