package com.irrigation.irrigation_service.web_client;

import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.web.reactive.function.client.WebClient;

import java.util.List;

@Service
@RequiredArgsConstructor
public class CapteurClient {

    private final WebClient capteurWebClient;

    public List<MesureDTO> getDernieresMesures(Long capteurId) {
        return capteurWebClient.get()
                .uri("/api/capteurs/{id}/mesures", capteurId)
                .retrieve()
                .bodyToFlux(MesureDTO.class)
                .collectList()
                .block();
    }
}
