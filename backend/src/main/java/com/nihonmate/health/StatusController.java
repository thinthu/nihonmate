package com.nihonmate.health;

import java.util.Map;
import org.springframework.web.bind.annotation.CrossOrigin;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api")
@CrossOrigin(origins = "*")
public class StatusController {
    @GetMapping("/status")
    public Map<String, Object> status() {
        return Map.of(
            "app", "NihonMate",
            "status", "running",
            "supportedLanguages", new String[]{"ja", "en", "my"}
        );
    }
}
