package com.example.demo;

import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;
import org.springframework.scheduling.annotation.EnableAsync;
import org.springframework.scheduling.annotation.EnableScheduling;

@SpringBootApplication
@EnableAsync // Permet l'exécution asynchrone des méthodes
@EnableScheduling // Active la planification des tâches
public class ImmobilierApplication {

    /**
     * Point d'entrée principal de l'application Spring Boot
     * 
     * @param args Arguments de la ligne de commande
     */
    public static void main(String[] args) {
        SpringApplication.run(ImmobilierApplication.class, args);
    }
    
    /**
     * Message de démarrage personnalisé
     */
    public void run(String... args) {
        System.out.println("========================================");
        System.out.println("Application Immobilier Backend démarrée");
        System.out.println("========================================");
    }
}