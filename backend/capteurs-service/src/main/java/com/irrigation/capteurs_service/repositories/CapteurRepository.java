package com.irrigation.capteurs_service.repositories;

import com.irrigation.capteurs_service.entity.Capteur;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

@Repository
public interface CapteurRepository extends JpaRepository<Capteur, Long> {
}
