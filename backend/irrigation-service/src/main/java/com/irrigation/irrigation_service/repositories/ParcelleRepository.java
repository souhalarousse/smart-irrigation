package com.irrigation.irrigation_service.repositories;

import com.irrigation.irrigation_service.entity.Parcelle;
import org.springframework.data.jpa.repository.JpaRepository;

public interface ParcelleRepository extends JpaRepository<Parcelle, Long> {
}
