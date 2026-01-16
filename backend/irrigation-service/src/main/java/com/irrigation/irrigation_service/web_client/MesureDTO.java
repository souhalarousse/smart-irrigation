package com.irrigation.irrigation_service.web_client;

import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.time.LocalDateTime;

@Data
@NoArgsConstructor
@AllArgsConstructor
public class MesureDTO {
    private Long id;
    private Long capteurId;
    private double valeur;
    private String unite;
    private LocalDateTime dateMesure;
}
