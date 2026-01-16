package com.irrigation.irrigation_service.repositories;

import com.irrigation.irrigation_service.entity.ActionIrrigation;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;

public interface ActionIrrigationRepository extends JpaRepository<ActionIrrigation, Long> {

    List<ActionIrrigation> findByParcelleId(Long parcelleId);
}
