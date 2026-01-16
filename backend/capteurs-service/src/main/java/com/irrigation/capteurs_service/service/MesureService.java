package com.irrigation.capteurs_service.service;

import com.irrigation.capteurs_service.entity.Mesure;
import com.irrigation.capteurs_service.repositories.MesureRepository;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.kafka.core.KafkaTemplate;
import org.springframework.stereotype.Service;

import java.time.LocalDateTime;
import java.util.List;
import java.util.concurrent.TimeUnit;

@Service
@RequiredArgsConstructor
@Slf4j
public class MesureService {

    private final MesureRepository mesureRepository;
    private final KafkaTemplate<String, String> kafkaTemplate;

    @Value("${kafka.topic}")
    private String topic;

    public Mesure createMesure(Mesure mesure) {
        mesure.setDateMesure(LocalDateTime.now());
        Mesure saved = mesureRepository.save(mesure);

        String message = saved.getCapteurId() + ";" +
                saved.getValeur() + ";" +
                saved.getUnite() + ";" +
                saved.getDateMesure();

        try {
            kafkaTemplate.send(topic, message).get(2, TimeUnit.SECONDS);
        } catch (Exception e) {
            log.error("Kafka publish failed (topic={}): {}", topic, e.getMessage(), e);
        }

        return saved;
    }

    public List<Mesure> lastMesuresForCapteur(Long capteurId) {
        return mesureRepository.findTop10ByCapteurIdOrderByDateMesureDesc(capteurId);
    }
}
