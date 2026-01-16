PROJET D'IRRIGATION INTELLIGENTE

Système complet de gestion d'irrigation basé sur une architecture microservices avec Spring Cloud, Angular et Apache Kafka.

TABLE DES MATIERES

- Vue d'ensemble
- Architecture
- Technologies utilisées
- Structure du projet
- Backend - Services
- Frontend
- Kafka - Communication asynchrone
- Installation et démarrage
- API Endpoints
- Scripts utiles
- Configuration

--------------------------------------------------------------------------------

VUE D'ENSEMBLE

Ce projet est un système d'irrigation intelligente qui permet de :
- Surveiller les capteurs d'humidité et de température dans les champs
- Collecter les mesures en temps réel via des capteurs IoT
- Analyser automatiquement les données pour déclencher l'irrigation
- Gérer les parcelles agricoles et leurs seuils d'humidité
- Visualiser les données via une interface web moderne

Fonctionnalités principales

- Gestion des capteurs (création, consultation, état)
- Collecte et stockage des mesures (humidité, température)
- Gestion des parcelles agricoles avec seuils personnalisés
- Déclenchement automatique de l'irrigation basé sur les seuils
- Communication asynchrone via Kafka pour le traitement en temps réel
- Interface web responsive avec Angular
- API Gateway pour centraliser les requêtes
- Service Discovery avec Eureka

--------------------------------------------------------------------------------

#ARCHITECTURE

Architecture globale

(Voir le schéma dans le dossier de conception ou imaginer la structure suivante : Frontend -> Gateway -> [Microservices + Eureka] -> Kafka)

Flux de données

1. Collecte : Les capteurs envoient des mesures au "capteurs-service"
2. Publication : Le service publie les mesures sur Kafka (topic "mesures-topic")
3. Consommation : Le service "irrigation-service" consomme les messages Kafka
4. Analyse : Si l'humidité est inférieure au seuil minimum, une action d'irrigation est créée
5. Visualisation : Le frontend récupère les données via l'API Gateway

--------------------------------------------------------------------------------

#TECHNOLOGIES UTILISEES

Backend
- Java 21 : Langage de programmation
- Spring Boot 4.0.0 : Framework principal
- Spring Cloud 2025.1.0 : Microservices
  - Spring Cloud Gateway : API Gateway
  - Spring Cloud Netflix Eureka : Service Discovery
  - Spring Cloud LoadBalancer : Load balancing
- Spring Data JPA : Persistence des données
- H2 Database : Base de données en mémoire
- Apache Kafka : Messaging asynchrone
- Maven : Gestion des dépendances

Frontend
- Angular 21 : Framework frontend
- TypeScript : Langage de programmation
- RxJS : Programmation réactive
- Angular Standalone Components : Architecture moderne

Infrastructure
- Docker : Containerisation de Kafka
- Apache Kafka : Broker de messages

--------------------------------------------------------------------------------

#STRUCTURE DU PROJET

irrigation-project/
-- backend/                    (Services backend)
   |-- api-gateway/            (API Gateway - Port 8080)
   |-- discovery-server/       (Eureka Server - Port 8761)
   |-- capteurs-service/       (Service de gestion des capteurs - Port 8081)
   |-- irrigation-service/     (Service de gestion de l'irrigation - Port 8082)
-- frontend/                   (Application frontend)
   |-- irrigation-ui/          (Application Angular)
-- infra/                      (Infrastructure)
   |-- kafka/                  (Configuration Kafka/Docker)
-- scripts/                    (Scripts utilitaires)
    |-- start-all.sh
    |-- stop-all.sh
    |-- add-test-data.sh

--------------------------------------------------------------------------------

#BACKEND - SERVICES

1. Discovery Server (Eureka)

Port : 8761
Rôle : Service Discovery pour enregistrer et découvrir les microservices

Configuration :
- Ne s'enregistre pas lui-même
- Ne récupère pas le registre

Accès : http://localhost:8761

2. API Gateway

Port : 8080
Rôle : Point d'entrée unique pour toutes les requêtes frontend

Fonctionnalités :
- Routage des requêtes vers les services appropriés
- Load balancing
- Configuration CORS pour le frontend
- Filtres de logging

Routes configurées :
- /api/capteurs/** -> capteurs-service
- /api/mesures/** -> capteurs-service
- /api/parcelles/** -> irrigation-service
- /api/irrigations/** -> irrigation-service

3. Capteurs Service

Port : 8081
Rôle : Gestion des capteurs et des mesures

Entités :
- Capteur : Type, localisation, état, date d'installation
- Mesure : Capteur ID, valeur, unité, date de mesure

Fonctionnalités :
- Gestion des capteurs (CRUD)
- Création de mesures
- Consultation des dernières mesures par capteur
- Publication des mesures sur Kafka

Base de données : H2 en mémoire

4. Irrigation Service

Port : 8082
Rôle : Gestion des parcelles et déclenchement automatique de l'irrigation

Entités :
- Parcelle : Nom, superficie, seuil d'humidité min/max
- ActionIrrigation : Parcelle ID, date début, durée, volume d'eau, statut

Fonctionnalités :
- Gestion des parcelles (CRUD)
- Consultation des actions d'irrigation
- Consommation des messages Kafka
- Déclenchement automatique de l'irrigation

Base de données : H2 en mémoire

--------------------------------------------------------------------------------

#FRONTEND

Port : 4200
Framework : Angular 21

Services Angular

Tous les services utilisent l'API Gateway (http://localhost:8080/api) comme point d'entrée unique.

--------------------------------------------------------------------------------

KAFKA - COMMUNICATION ASYNCHRONE

Configuration

Port : 9092
Topic : mesures-topic
Format des messages : capteurId;valeur

Flux Kafka

1. Producer (Capteurs Service) :
   - Lors de la création d'une mesure, publie sur Kafka
   - Format : {capteurId};{valeur};{unite};{dateMesure}

2. Consumer (Irrigation Service) :
   - Écoute le topic mesures-topic
   - Groupe de consommateurs : irrigation-group
   - Si la valeur est inférieure au seuil minimum, crée une ActionIrrigation

--------------------------------------------------------------------------------

#INSTALLATION ET DEMARRAGE

Prérequis

- Java 21 ou supérieur
- Maven 3.9+
- Node.js 18+ et npm
- Docker et Docker Compose
- Angular CLI

Démarrage rapide

Option 1 : Script automatique

# Démarrer tous les services
./scripts/start-all-services.ps1

#Arrêter tous les services
./scripts/stop-all-services.ps1

Option 2 : Démarrage manuel

1. Démarrer Kafka (dans infra/kafka)
   docker-compose up -d

2. Démarrer Discovery Server
   mvn spring-boot:run

3. Démarrer Capteurs Service
   mvn spring-boot:run

4. Démarrer Irrigation Service
   mvn spring-boot:run

5. Démarrer API Gateway
   mvn spring-boot:run

6. Démarrer Frontend
   cd frontend/irrigation-ui
   npm start

--------------------------------------------------------------------------------

#API ENDPOINTS

Tous les endpoints sont accessibles via l'API Gateway : http://localhost:8080/api

Capteurs
- GET /api/capteurs : Liste tous les capteurs
- POST /api/capteurs : Crée un capteur

Mesures
- GET /api/mesures/capteur/{id} : Dernières mesures d'un capteur
- POST /api/mesures : Crée une mesure

Parcelles
- GET /api/parcelles : Liste toutes les parcelles
- POST /api/parcelles : Crée une parcelle

Irrigations
- GET /api/irrigations : Liste toutes les actions d'irrigation
- GET /api/irrigations/parcelle/{id} : Actions d'irrigation d'une parcelle

--------------------------------------------------------------------------------

#CONFIGURATION

Ports des services

Discovery Server   : 8761
API Gateway        : 8080
Capteurs Service   : 8081
Irrigation Service : 8082
Frontend           : 4200
Kafka              : 9092

#Base de données

Tous les services utilisent H2 Database en mémoire :
- Les données sont réinitialisées au redémarrage
- Accès à la console H2 : http://localhost:{PortService}/h2-console
- JDBC URL : jdbc:h2:mem:{NomBase}
- Username : sa
- Password : (vide)



