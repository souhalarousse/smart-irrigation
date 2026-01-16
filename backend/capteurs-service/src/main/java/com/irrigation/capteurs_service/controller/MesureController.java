package com.irrigation.capteurs_service.controller;

import com.irrigation.capteurs_service.entity.Mesure;
import com.irrigation.capteurs_service.service.MesureService;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/mesures")
@RequiredArgsConstructor
public class MesureController {

    private final MesureService mesureService;

    @PostMapping
    public Mesure create(@RequestBody Mesure mesure) {
        return mesureService.createMesure(mesure);
    }

    @GetMapping("/capteur/{id}")
    public List<Mesure> lastMesures(@PathVariable Long id) {
        return mesureService.lastMesuresForCapteur(id);
    }
}
