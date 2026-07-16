package com.vora.Vora_App.dto;

import lombok.AllArgsConstructor;
import lombok.Getter;
import lombok.Setter;

@Getter
@Setter
@AllArgsConstructor
public class AuthResponse {
    private Long id;
    private String name;
    private String email;
    private String activeMode;
    private Boolean isDriverApproved;
    private String referralCode;
    private Double rideCredits;
    private String message;
}
