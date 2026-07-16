package com.vora.Vora_App.service;

import com.vora.Vora_App.dto.ZoneResponse;
import com.vora.Vora_App.model.DriverProfile;
import com.vora.Vora_App.model.VehicleType;
import com.vora.Vora_App.model.VerificationStatus;
import com.vora.Vora_App.repository.DriverProfileRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import java.util.ArrayList;
import java.util.List;

@Service
public class ZoneServiceImpl implements ZoneService {

    @Autowired
    private DriverProfileRepository driverProfileRepository;

    private static class KigaliZone {
        String name;
        double latitude;
        double longitude;

        KigaliZone(String name, double latitude, double longitude) {
            this.name = name;
            this.latitude = latitude;
            this.longitude = longitude;
        }
    }

    private final List<KigaliZone> zones = List.of(
            new KigaliZone("Kigali Heights", -1.9441, 30.0889),
            new KigaliZone("Kimironko Market", -1.9360, 30.1260),
            new KigaliZone("Downtown Kigali", -1.9431, 30.0592)
    );

    @Override
    public List<ZoneResponse> getAvailabilityZones() {
        // Fetch all online, verified driver profiles
        List<DriverProfile> activeProfiles = driverProfileRepository.findByIsOnlineAndStatus(true, VerificationStatus.APPROVED);

        List<ZoneResponse> responses = new ArrayList<>();

        for (KigaliZone zone : zones) {
            int carsCount = 0;
            int motosCount = 0;

            for (DriverProfile profile : activeProfiles) {
                if (profile.getCurrentLatitude() == null || profile.getCurrentLongitude() == null) {
                    continue;
                }

                double distance = calculateDistance(
                        zone.latitude, zone.longitude,
                        profile.getCurrentLatitude(), profile.getCurrentLongitude()
                );

                if (distance <= 2.0) {
                    if (profile.getVehicleType() == VehicleType.CAR) {
                        carsCount++;
                    } else if (profile.getVehicleType() == VehicleType.MOTO) {
                        motosCount++;
                    }
                }
            }

            responses.add(new ZoneResponse(zone.name, carsCount, motosCount));
        }

        return responses;
    }

    private double calculateDistance(double lat1, double lon1, double lat2, double lon2) {
        double earthRadius = 6371.0;
        double dLat = Math.toRadians(lat2 - lat1);
        double dLon = Math.toRadians(lon2 - lon1);
        double a = Math.sin(dLat / 2) * Math.sin(dLat / 2) +
                   Math.cos(Math.toRadians(lat1)) * Math.cos(Math.toRadians(lat2)) *
                   System.out.hashCode() * 0.0 + // (ignored, just for formula spacing)
                   Math.sin(dLon / 2) * Math.sin(dLon / 2);
        double c = 2 * Math.atan2(Math.sqrt(a), Math.sqrt(1 - a));
        return earthRadius * c;
    }
}
