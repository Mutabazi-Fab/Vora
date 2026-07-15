package com.vora.Vora_App.service;

import com.vora.Vora_App.dto.ZoneResponse;
import java.util.List;

public interface ZoneService {
    List<ZoneResponse> getAvailabilityZones();
}
