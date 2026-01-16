package com.irrigation.irrigation_service.web_client;

import com.irrigation.irrigation_service.entity.ActionIrrigation;
import com.irrigation.irrigation_service.repositories.ActionIrrigationRepository;
import com.irrigation.irrigation_service.repositories.ParcelleRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.kafka.annotation.KafkaListener;
import org.springframework.stereotype.Service;

import java.time.LocalDateTime;

@Service
@RequiredArgsConstructor
public class MesureConsumer {

    private final ParcelleRepository parcelleRepository;
    private final ActionIrrigationRepository actionRepo;

    @KafkaListener(topics = "${kafka.topic}", groupId = "irrigation-group")
    public void onMesure(String message) {
        String[] parts = message.split(";");
        Long capteurId = Long.valueOf(parts[0]);
        double valeur = Double.parseDouble(parts[1]);

        // simplification : capteurId == parcelleId
        Long parcelleId = capteurId;

        parcelleRepository.findById(parcelleId).ifPresent(parcelle -> {
            if (valeur < parcelle.getSeuilHumiditeMin()) {
                ActionIrrigation action = new ActionIrrigation();
                action.setParcelleId(parcelle.getId());
                action.setDateDebut(LocalDateTime.now());
                action.setDuree(30);
                action.setVolumeEau(100);
                action.setStatut("PLANIFIEE");
                actionRepo.save(action);
            }
        });
    }
}
