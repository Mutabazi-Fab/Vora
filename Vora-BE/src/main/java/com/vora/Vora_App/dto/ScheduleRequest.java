package com.vora.Vora_App.dto;

import lombok.Getter;
import lombok.Setter;

@Getter
@Setter
public class ScheduleRequest {
    private String dayOfWeek; // MONDAY, TUESDAY, etc.
    private String startTime; // "HH:mm"
    private String endTime;   // "HH:mm"
}
