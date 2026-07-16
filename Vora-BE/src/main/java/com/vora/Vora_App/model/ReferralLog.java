package com.vora.Vora_App.model;

import jakarta.persistence.*;
import lombok.*;

@Entity
@Table(name = "referral_logs")
@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class ReferralLog {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "referrer_id", nullable = false)
    private User referrer;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "referee_id", nullable = false)
    private User referee;

    @Builder.Default
    private Boolean rewardGranted = false;

    @Builder.Default
    private Integer refereeCompletedRidesCount = 0;
}
