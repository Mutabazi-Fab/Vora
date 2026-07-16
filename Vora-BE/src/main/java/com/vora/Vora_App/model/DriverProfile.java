package com.vora.Vora_App.model;

import com.fasterxml.jackson.annotation.JsonIgnoreProperties;
import jakarta.persistence.*;
import lombok.*;

@Entity
@Table(name = "driver_profiles")
@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class DriverProfile {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @OneToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "user_id", nullable = false)
    @JsonIgnoreProperties("driverProfile")
    private User user;

    @Enumerated(EnumType.STRING)
    @Column(nullable = false)
    private DriverType driverType;

    @Enumerated(EnumType.STRING)
    @Column(nullable = false)
    private VehicleType vehicleType;

    @Builder.Default
    private Boolean isOnline = false;

    private Double currentLatitude;
    private Double currentLongitude;

    @Builder.Default
    private Double ratingAsDriver = 5.0;

    @Builder.Default
    private Integer ratingAsDriverCount = 0;

    @Enumerated(EnumType.STRING)
    @Column(nullable = false)
    @Builder.Default
    private VerificationStatus status = VerificationStatus.PENDING_AI;

    // Document links
    private String nationalIdUrl;
    private String licenseUrl;
    private String insuranceUrl;
    private String registrationUrl;
    private String selfieUrl;
    private String vehiclePhotosUrl;

    // Owner Permission Fields
    private String ownerPhoneNumber;
    
    @Enumerated(EnumType.STRING)
    private OwnerApprovalType ownerApprovalType;
    
    private String signedAuthorizationUrl;
    
    @Builder.Default
    private Boolean ownerApproved = false;

    // AI Check Checklist
    @Builder.Default
    private Boolean isIdReadable = false;

    @Builder.Default
    private Boolean isLicenseValid = false;

    @Builder.Default
    private Boolean isSelfieMatched = false;

    @Builder.Default
    private Boolean isPlateVisible = false;

    @Builder.Default
    private Boolean isInsuranceValid = false;

    // Overall States
    @Builder.Default
    private Boolean aiChecked = false;

    @Builder.Default
    private Boolean humanApproved = false;

    private String rejectionReason;
}
