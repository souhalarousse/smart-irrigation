package com.irrigation.api_gateway;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.cloud.gateway.filter.GatewayFilterChain;
import org.springframework.cloud.gateway.filter.GlobalFilter;
import org.springframework.cloud.gateway.route.Route;
import org.springframework.core.Ordered;
import org.springframework.http.server.reactive.ServerHttpRequest;
import org.springframework.http.server.reactive.ServerHttpResponse;
import org.springframework.web.server.ServerWebExchange;
import reactor.core.publisher.Mono;

import java.util.UUID;

//@Component
public class GatewayLoggingFilter implements GlobalFilter, Ordered {

    private static final Logger log = LoggerFactory.getLogger(GatewayLoggingFilter.class);

    @Override
    public Mono<Void> filter(ServerWebExchange exchange, GatewayFilterChain chain) {
        ServerHttpRequest request = exchange.getRequest();
        String requestId = UUID.randomUUID().toString().substring(0, 8);
        String path = request.getURI().getPath();
        String method = request.getMethod().toString();
        Route route = exchange
                .getAttribute(org.springframework.cloud.gateway.support.ServerWebExchangeUtils.GATEWAY_ROUTE_ATTR);

        log.info("=== Gateway Request [{}] ===", requestId);
        log.info("Path: {}, Method: {}", path, method);
        log.info("Route ID: {}, Route URI: {}",
                route != null ? route.getId() : "NO ROUTE MATCHED",
                route != null ? route.getUri().toString() : "N/A");

        return chain.filter(exchange).then(Mono.fromRunnable(() -> {
            ServerHttpResponse response = exchange.getResponse();
            int statusCode = response.getStatusCode() != null ? response.getStatusCode().value() : 0;

            log.info("=== Gateway Response [{}] ===", requestId);
            log.info("Status Code: {}", statusCode);
        }));
    }

    @Override
    public int getOrder() {
        return -1; // Execute early
    }
}
