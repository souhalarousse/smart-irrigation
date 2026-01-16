package com.irrigation.capteurs_service.controller;

import com.irrigation.capteurs_service.entity.Capteur;
import com.irrigation.capteurs_service.repositories.CapteurRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.*;

import java.time.LocalDate;
import java.util.List;

@RestController
@RequestMapping("/api/capteurs")
@RequiredArgsConstructor
public class CapteurController {

    private final CapteurRepository capteurRepository;

    @GetMapping
    public List<Capteur> all() {
        return capteurRepository.findAll();
    }

    @PostMapping
    public Capteur create(@RequestBody Capteur capteur) {
        capteur.setDateInstallation(LocalDate.now());
        return capteurRepository.save(capteur);
    }
}
