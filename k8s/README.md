# 🚀 Déploiement Kubernetes

Ce dossier contient toutes les configurations Kubernetes pour déployer le système d'irrigation.

## 📋 Prérequis

- **Kubernetes** cluster (minikube, kind, ou cloud provider)
- **kubectl** configuré et connecté au cluster
- **Images Docker** construites et disponibles dans le registry

## 🏗️ Structure

```
k8s/
├── namespace.yaml              # Namespace irrigation-system
├── discovery-server/           # Service Discovery (Eureka)
│   ├── deployment.yaml
│   └── service.yaml
├── capteurs-service/           # Service de gestion des capteurs
│   ├── deployment.yaml
│   └── service.yaml
├── irrigation-service/         # Service de gestion de l'irrigation
│   ├── deployment.yaml
│   └── service.yaml
├── api-gateway/                # API Gateway
│   ├── deployment.yaml
│   └── service.yaml
├── frontend/                   # Application Angular
│   ├── deployment.yaml
│   └── service.yaml
├── kafka/                      # Apache Kafka
│   ├── deployment.yaml
│   └── service.yaml
└── kustomization.yaml          # Configuration Kustomize
```

## 🔨 Construction des images

### Option 1 : Build local

```bash
# Construire toutes les images
./scripts/build-all-images.sh

# Ou avec un registry personnalisé
./scripts/build-all-images.sh your-registry.io
```

### Option 2 : Build manuel

```bash
# Discovery Server
cd backend/discovery-server
./mvnw clean package -DskipTests
docker build -t irrigation/discovery-server:latest .

# Capteurs Service
cd backend/capteurs-service
./mvnw clean package -DskipTests
docker build -t irrigation/capteurs-service:latest .

# Irrigation Service
cd backend/irrigation-service
./mvnw clean package -DskipTests
docker build -t irrigation/irrigation-service:latest .

# API Gateway
cd backend/api-gateway
./mvnw clean package -DskipTests
docker build -t irrigation/api-gateway:latest .

# Frontend
cd frontend/irrigation-ui
npm ci && npm run build
docker build -t irrigation/frontend:latest .
```

## 📦 Push vers un registry

```bash
# Tag les images
docker tag irrigation/discovery-server:latest your-registry.io/discovery-server:latest
docker tag irrigation/capteurs-service:latest your-registry.io/capteurs-service:latest
docker tag irrigation/irrigation-service:latest your-registry.io/irrigation-service:latest
docker tag irrigation/api-gateway:latest your-registry.io/api-gateway:latest
docker tag irrigation/frontend:latest your-registry.io/frontend:latest

# Push
docker push your-registry.io/discovery-server:latest
docker push your-registry.io/capteurs-service:latest
docker push your-registry.io/irrigation-service:latest
docker push your-registry.io/api-gateway:latest
docker push your-registry.io/frontend:latest
```

## 🚀 Déploiement

### Déploiement complet avec Kustomize

```bash
# Appliquer toutes les configurations
kubectl apply -k k8s/

# Ou sans Kustomize
kubectl apply -f k8s/namespace.yaml
kubectl apply -f k8s/discovery-server/
kubectl apply -f k8s/capteurs-service/
kubectl apply -f k8s/irrigation-service/
kubectl apply -f k8s/api-gateway/
kubectl apply -f k8s/frontend/
kubectl apply -f k8s/kafka/
```

### Ordre de déploiement recommandé

```bash
# 1. Namespace
kubectl apply -f k8s/namespace.yaml

# 2. Kafka (doit démarrer en premier)
kubectl apply -f k8s/kafka/

# 3. Discovery Server
kubectl apply -f k8s/discovery-server/

# 4. Attendre que Discovery Server soit prêt
kubectl wait --for=condition=ready pod -l app=discovery-server -n irrigation-system --timeout=120s

# 5. Services backend
kubectl apply -f k8s/capteurs-service/
kubectl apply -f k8s/irrigation-service/

# 6. API Gateway
kubectl apply -f k8s/api-gateway/

# 7. Frontend
kubectl apply -f k8s/frontend/
```

## 🔍 Vérification

### Vérifier les pods

```bash
kubectl get pods -n irrigation-system
```

### Vérifier les services

```bash
kubectl get services -n irrigation-system
```

### Vérifier les logs

```bash
# Discovery Server
kubectl logs -f deployment/discovery-server -n irrigation-system

# Capteurs Service
kubectl logs -f deployment/capteurs-service -n irrigation-system

# Irrigation Service
kubectl logs -f deployment/irrigation-service -n irrigation-system

# API Gateway
kubectl logs -f deployment/api-gateway -n irrigation-system

# Frontend
kubectl logs -f deployment/frontend -n irrigation-system

# Kafka
kubectl logs -f statefulset/kafka -n irrigation-system
```

## 🌐 Accès aux services

### Port Forwarding (pour test local)

```bash
# Discovery Server
kubectl port-forward service/discovery-server 8761:8761 -n irrigation-system

# API Gateway
kubectl port-forward service/api-gateway 8080:80 -n irrigation-system

# Frontend
kubectl port-forward service/frontend 4200:80 -n irrigation-system
```

### Accès via LoadBalancer

Si vous utilisez un LoadBalancer (cloud provider), récupérez l'IP externe :

```bash
kubectl get services -n irrigation-system
```

Puis accédez via :
- Frontend : `http://<EXTERNAL-IP>`
- API Gateway : `http://<EXTERNAL-IP>`

## ⚙️ Configuration

### Variables d'environnement

Les Deployments utilisent des variables d'environnement pour la configuration :

- `EUREKA_CLIENT_SERVICEURL_DEFAULTZONE` : URL du Discovery Server
- `KAFKA_BOOTSTRAP_SERVERS` : URL de Kafka
- `SPRING_PROFILES_ACTIVE` : Profil Spring (kubernetes)

### Mettre à jour les images

Si vous modifiez le code et reconstruisez les images :

```bash
# Rebuild les images
./scripts/build-all-images.sh your-registry.io

# Push vers le registry
docker push your-registry.io/discovery-server:latest
# ... etc

# Redéployer
kubectl rollout restart deployment/discovery-server -n irrigation-system
kubectl rollout restart deployment/capteurs-service -n irrigation-system
kubectl rollout restart deployment/irrigation-service -n irrigation-system
kubectl rollout restart deployment/api-gateway -n irrigation-system
kubectl rollout restart deployment/frontend -n irrigation-system
```

## 🗑️ Suppression

```bash
# Supprimer tous les déploiements
kubectl delete -k k8s/

# Ou supprimer le namespace (supprime tout)
kubectl delete namespace irrigation-system
```

## 📝 Notes importantes

### Kafka dans Kubernetes

Kafka est déployé comme un StatefulSet pour garantir la persistance des données. Le volume est monté sur `/tmp/kraft-combined-logs`.

### Service Discovery

Les services utilisent les noms DNS Kubernetes pour se découvrir :
- `discovery-server.irrigation-system.svc.cluster.local`
- `capteurs-service.irrigation-system.svc.cluster.local`
- `irrigation-service.irrigation-system.svc.cluster.local`
- `kafka-service.irrigation-system.svc.cluster.local`

### Health Checks

Tous les services ont des probes de santé configurées :
- **Liveness Probe** : Vérifie que le conteneur est vivant
- **Readiness Probe** : Vérifie que le conteneur est prêt à recevoir du trafic

### Ressources

Les ressources sont limitées pour chaque service :
- **Backend services** : 256Mi-512Mi RAM, 200m-500m CPU
- **Frontend** : 64Mi-128Mi RAM, 100m-200m CPU
- **Kafka** : 512Mi-1Gi RAM, 500m-1000m CPU

