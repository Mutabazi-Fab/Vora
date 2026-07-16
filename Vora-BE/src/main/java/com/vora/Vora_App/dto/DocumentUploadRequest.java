package com.vora.Vora_App.dto;

import com.vora.Vora_App.model.OwnerApprovalType;
import lombok.Getter;
import lombok.Setter;

@Getter
@Setter
public class DocumentUploadRequest {
    private String nationalIdUrl;
    private String licenseUrl;
    private String insuranceUrl;
    private String registrationUrl;
    private String selfieUrl;
    private String vehiclePhotosUrl;

    // Optional owner details
    private String ownerPhoneNumber;
    private OwnerApprovalType ownerApprovalType;
    private String signedAuthorizationUrl;
}
