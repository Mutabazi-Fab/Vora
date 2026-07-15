package com.vora.Vora_App.service;

import com.vora.Vora_App.dto.DocumentUploadRequest;
import com.vora.Vora_App.model.DriverProfile;

public interface DriverProfileService {
    DriverProfile submitDocuments(Long userId, DocumentUploadRequest request);
    DriverProfile simulateAiCheck(Long profileId);
    DriverProfile approveByOwner(Long profileId);
    DriverProfile adminApprove(Long profileId, Boolean approve, String rejectionReason);
    DriverProfile getProfile(Long userId);
}
