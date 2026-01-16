package com.irrigation.capteurs_service.repositories;

import com.irrigation.capteurs_service.entity.Mesure;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface MesureRepository extends JpaRepository<Mesure, Long> {
    List<Mesure> findTop10ByCapteurIdOrderByDateMesureDesc(Long capteurId);
}
