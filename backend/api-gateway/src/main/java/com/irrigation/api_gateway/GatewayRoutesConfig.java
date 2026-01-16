package com.irrigation.api_gateway;

import org.springframework.cloud.gateway.route.RouteLocator;
import org.springframework.cloud.gateway.route.builder.RouteLocatorBuilder;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;

@Configuration
public class GatewayRoutesConfig {

    @Bean
    public RouteLocator customRouteLocator(RouteLocatorBuilder builder) {
        return builder.routes()
                .route("capteurs-route", r -> r
                        .path("/api/capteurs/**")
                        .uri("lb://capteurs-service"))
                .route("mesures-route", r -> r
                        .path("/api/mesures/**")
                        .uri("lb://capteurs-service"))
                .route("parcelles-route", r -> r
                        .path("/api/parcelles/**")
                        .uri("lb://irrigation-service"))
                .route("irrigations-route", r -> r
                        .path("/api/irrigations/**")
                        .uri("lb://irrigation-service"))
                .build();
    }
}
