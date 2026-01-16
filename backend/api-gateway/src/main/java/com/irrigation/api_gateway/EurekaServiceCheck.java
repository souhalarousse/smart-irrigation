package com.irrigation.api_gateway;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.boot.CommandLineRunner;
import org.springframework.cloud.client.discovery.DiscoveryClient;
import org.springframework.cloud.gateway.route.RouteLocator;
import java.util.List;

//@Component
public class EurekaServiceCheck implements CommandLineRunner {

    private static final Logger log = LoggerFactory.getLogger(EurekaServiceCheck.class);
    private final DiscoveryClient discoveryClient;
    private final RouteLocator routeLocator;

    public EurekaServiceCheck(DiscoveryClient discoveryClient, RouteLocator routeLocator) {
        this.discoveryClient = discoveryClient;
        this.routeLocator = routeLocator;
    }

    @Override
    public void run(String... args) throws Exception {
        // Wait a bit for services to register
        Thread.sleep(3000);

        log.info("=== Checking Gateway Routes ===");
        routeLocator.getRoutes().subscribe(route -> {
            log.info("Route: id={}, uri={}",
                    route.getId(), route.getUri());
        });

        Thread.sleep(1000); // Wait for routes to be logged

        log.info("=== Checking Eureka Services ===");

        try {
            List<String> services = discoveryClient.getServices();
            log.info("=== Registered Services in Discovery ===");
            log.info("Total services: {}", services.size());

            boolean capteursFound = false;
            for (String service : services) {
                var instances = discoveryClient.getInstances(service);
                log.info("Service: {} ({} instances)", service, instances.size());

                if ("capteurs-service".equalsIgnoreCase(service)) {
                    capteursFound = true;

                    instances.forEach(instance -> {
                        log.info("  - Instance: {}:{} ({})",
                                instance.getHost(), instance.getPort(), instance.getUri());
                    });
                }
            }

            if (!capteursFound) {
                log.warn("capteurs-service NOT found in discovery");
            }

        } catch (Exception e) {
            log.error("Error checking discovery services", e);
        }
    }
}
