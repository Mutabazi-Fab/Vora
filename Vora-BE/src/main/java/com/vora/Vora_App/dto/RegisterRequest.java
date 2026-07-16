package com.vora.Vora_App.dto;

import com.vora.Vora_App.model.Role;
import com.vora.Vora_App.model.DriverType;
import com.vora.Vora_App.model.VehicleType;
import lombok.Getter;
import lombok.Setter;

@Getter
@Setter
public class RegisterRequest {
    private String name;
    private String email;
    private String phoneNumber;
    private String password;
    private Role role; // PASSENGER or DRIVER
    private DriverType driverType; // CASUAL, PART_TIME, FULL_TIME (for drivers)
    private VehicleType vehicleType; // CAR or MOTO (for drivers)
    private String referredByCode; // Optional referral code
}
