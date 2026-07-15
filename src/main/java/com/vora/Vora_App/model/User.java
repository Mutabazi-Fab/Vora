package com.vora.Vora_App.model;

import com.fasterxml.jackson.annotation.JsonIgnoreProperties;
import jakarta.persistence.*;
import lombok.*;

@Entity
@Table(name = "users")
@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class User {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(nullable = false)
    private String name;

    @Column(unique = true, nullable = false)
    private String email;

    @Column(unique = true, nullable = false)
    private String phoneNumber;

    @Column(nullable = false)
    private String password;

    @Builder.Default
    private String activeMode = "PASSENGER"; // "PASSENGER" or "DRIVER"

    @Builder.Default
    private Double ratingAsPassenger = 5.0;

    @Builder.Default
    private Integer ratingAsPassengerCount = 0;

    @Column(unique = true)
    private String referralCode;

    private String referredByCode;

    @Builder.Default
    private Double rideCredits = 0.0;

    @OneToOne(mappedBy = "user", cascade = CascadeType.ALL, fetch = FetchType.LAZY)
    @JsonIgnoreProperties("user")
    private DriverProfile driverProfile;
}
