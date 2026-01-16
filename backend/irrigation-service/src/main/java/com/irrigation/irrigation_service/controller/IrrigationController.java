package com.irrigation.irrigation_service.controller;

import com.irrigation.irrigation_service.entity.ActionIrrigation;
import com.irrigation.irrigation_service.repositories.ActionIrrigationRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api")
@RequiredArgsConstructor
public class IrrigationController {

    private final ActionIrrigationRepository actionRepo;

    @GetMapping("/irrigations")
    public List<ActionIrrigation> getAllActions() {
        return actionRepo.findAll();
    }

    @GetMapping("/irrigations/parcelle/{parcelleId}")
    public List<ActionIrrigation> getActionsByParcelle(@PathVariable Long parcelleId) {
        return actionRepo.findByParcelleId(parcelleId);
    }
}
