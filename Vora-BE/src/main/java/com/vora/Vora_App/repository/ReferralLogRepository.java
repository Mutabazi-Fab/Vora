package com.vora.Vora_App.repository;

import com.vora.Vora_App.model.ReferralLog;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;

@Repository
public interface ReferralLogRepository extends JpaRepository<ReferralLog, Long> {
    Optional<ReferralLog> findByRefereeId(Long refereeId);

    List<ReferralLog> findByReferrerId(Long referrerId);
}
