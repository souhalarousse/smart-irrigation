package com.irrigation.irrigation_service.controller;

import com.irrigation.irrigation_service.entity.Parcelle;
import com.irrigation.irrigation_service.repositories.ParcelleRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/parcelles")
@RequiredArgsConstructor
public class ParcelleController {

    private final ParcelleRepository parcelleRepository;

    @GetMapping
    public List<Parcelle> getAllParcelles() {
        return parcelleRepository.findAll();
    }

    @PostMapping
    public Parcelle addParcelle(@RequestBody Parcelle parcelle) {
        return parcelleRepository.save(parcelle);
    }
}
