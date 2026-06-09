package com.ducminhne.api;

import org.springframework.beans.factory.annotation.Value;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

import java.time.Instant;
import java.util.Map;

@RestController
public class HelloController {

    @Value("${spring.application.name:spring-api}")
    private String appName;

    @GetMapping("/")
    public Map<String, Object> root() {
        return Map.of(
                "service", appName,
                "status", "ok",
                "version", "1.0.0",
                "endpoints", Map.of(
                        "greeting", "/api/hello?name=World",
                        "health", "/actuator/health"
                ),
                "timestamp", Instant.now().toString()
        );
    }

    @GetMapping("/api/hello")
    public Map<String, Object> hello(@RequestParam(defaultValue = "World") String name) {
        return Map.of(
                "message", "Hello, " + name + "!",
                "timestamp", Instant.now().toString()
        );
    }
}
