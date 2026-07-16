package com.vora.Vora_App.dto;

import lombok.AllArgsConstructor;
import lombok.Getter;
import lombok.Setter;

@Getter
@Setter
@AllArgsConstructor
public class ZoneResponse {
    private String zoneName;
    private Integer onlineCarsCount;
    private Integer onlineMotosCount;
}
