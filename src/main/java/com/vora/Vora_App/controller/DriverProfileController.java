package com.vora.Vora_App.controller;

import com.vora.Vora_App.dto.DocumentUploadRequest;
import com.vora.Vora_App.model.DriverProfile;
import com.vora.Vora_App.service.DriverProfileService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/drivers")
public class DriverProfileController {

    @Autowired
    private DriverProfileService driverProfileService;

    @PostMapping("/{userId}/submit-docs")
    public ResponseEntity<?> submitDocuments(@PathVariable Long userId, @RequestBody DocumentUploadRequest request) {
        try {
            DriverProfile p = driverProfileService.submitDocuments(userId, request);
            return ResponseEntity.ok(p);
        } catch (IllegalArgumentException e) {
            return ResponseEntity.badRequest().body(e.getMessage());
        }
    }

    @PostMapping("/profiles/{profileId}/ai-check")
    public ResponseEntity<?> triggerAiCheck(@PathVariable Long profileId) {
        try {
            DriverProfile p = driverProfileService.simulateAiCheck(profileId);
            return ResponseEntity.ok(p);
        } catch (IllegalArgumentException e) {
            return ResponseEntity.badRequest().body(e.getMessage());
        }
    }

    @PostMapping("/profiles/{profileId}/owner-approve")
    public ResponseEntity<?> approveByOwner(@PathVariable Long profileId) {
        try {
            DriverProfile p = driverProfileService.approveByOwner(profileId);
            return ResponseEntity.ok(p);
        } catch (IllegalArgumentException e) {
            return ResponseEntity.badRequest().body(e.getMessage());
        }
    }

    @PostMapping("/profiles/{profileId}/admin-approve")
    public ResponseEntity<?> adminApprove(@PathVariable Long profileId, 
                                         @RequestParam Boolean approve, 
                                         @RequestParam(required = false) String rejectionReason) {
        try {
            DriverProfile p = driverProfileService.adminApprove(profileId, approve, rejectionReason);
            return ResponseEntity.ok(p);
        } catch (IllegalArgumentException | IllegalStateException e) {
            return ResponseEntity.badRequest().body(e.getMessage());
        }
    }

    @GetMapping("/{userId}/profile")
    public ResponseEntity<?> getProfile(@PathVariable Long userId) {
        try {
            DriverProfile p = driverProfileService.getProfile(userId);
            return ResponseEntity.ok(p);
        } catch (IllegalArgumentException e) {
            return ResponseEntity.notFound().build();
        }
    }
}
