package com.vora.Vora_App.repository;

import com.vora.Vora_App.model.DriverSchedule;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.time.DayOfWeek;
import java.util.List;

@Repository
public interface DriverScheduleRepository extends JpaRepository<DriverSchedule, Long> {
    List<DriverSchedule> findByDriverId(Long driverId);

    List<DriverSchedule> findByDayOfWeek(DayOfWeek dayOfWeek);
}
