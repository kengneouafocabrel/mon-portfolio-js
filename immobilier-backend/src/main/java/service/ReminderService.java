package service;

import com.immobilier.model.ContratLocation;
import com.immobilier.model.Enums;
import com.immobilier.model.Paiement;
import com.immobilier.repository.ContratRepository;
import com.immobilier.repository.PaiementRepository;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDate;
import java.time.LocalDateTime;
import java.time.temporal.ChronoUnit;
import java.util.List;

@Service
@RequiredArgsConstructor
@Slf4j
public class ReminderService {
    
    private final PaiementRepository paiementRepository;
    private final ContratRepository contratRepository;
    private final SmsService smsService;
    private final EmailService emailService;
    
    @Value("${app.notifications.payment-reminder-days-before}")
    private int paymentReminderDaysBefore;
    
    @Value("${app.notifications.contract-renewal-days-before}")
    private int contractRenewalDaysBefore;
    
    /**
     * Planifier les rappels pour un paiement
     */
    public void schedulePaymentReminder(Paiement paiement) {
        // Vérifier si le paiement est en attente et dans le futur
        if (paiement.estEnAttente() && 
            paiement.getDateEcheance().isAfter(LocalDate.now())) {
            
            // Calculer la date de rappel (3 jours avant l'échéance par défaut)
            LocalDate reminderDate = paiement.getDateEcheance()
                    .minusDays(paymentReminderDaysBefore);
            
            // Si la date de rappel est aujourd'hui ou dans le futur, planifier
            if (!reminderDate.isBefore(LocalDate.now())) {
                log.info("Rappel de paiement planifié pour le {} (échéance: {})", 
                        reminderDate, paiement.getDateEcheance());
            }
        }
    }
    
    /**
     * Planifier les rappels pour un contrat
     */
    public void scheduleContratReminders(ContratLocation contrat) {
        // Rappel de renouvellement (30 jours avant la fin)
        LocalDate renewalReminderDate = contrat.getDateFin()
                .minusDays(contractRenewalDaysBefore);
        
        if (!renewalReminderDate.isBefore(LocalDate.now())) {
            log.info("Rappel de renouvellement de contrat planifié pour le {} (fin: {})", 
                    renewalReminderDate, contrat.getDateFin());
        }
    }
    
    /**
     * Tâche planifiée pour envoyer les rappels de paiement
     */
    @Scheduled(cron = "0 0 9 * * ?") // Tous les jours à 9h00
    @Transactional
    public void sendPaymentReminders() {
        LocalDate aujourdhui = LocalDate.now();
        LocalDate dateRappel = aujourdhui.plusDays(paymentReminderDaysBefore);
        
        // Récupérer les paiements dont l'échéance est dans X jours
        List<Paiement> paiementsARappeler = paiementRepository
                .findByDateEcheanceAndStatut(dateRappel, Enums.StatutPaiement.EN_ATTENTE);
        
        for (Paiement paiement : paiementsARappeler) {
            try {
                // Envoyer un SMS
                boolean smsSent = smsService.sendPaymentReminder(
                        paiement.getLocataire().getPhone(),
                        paiement.getLocataire().getFirstName(),
                        paiement.getMontant(),
                        paiement.getDateEcheance().format(java.time.format.DateTimeFormatter.ofPattern("dd/MM/yyyy"))
                );
                
                // Envoyer un email
                emailService.sendPaymentConfirmation(paiement);
                
                if (smsSent) {
                    log.info("Rappel de paiement envoyé pour: {}", paiement.getReference());
                }
                
            } catch (Exception e) {
                log.error("Erreur lors de l'envoi du rappel pour le paiement: {}", 
                         paiement.getReference(), e);
            }
        }
        
        if (!paiementsARappeler.isEmpty()) {
            log.info("{} rappels de paiement envoyés", paiementsARappeler.size());
        }
    }
    
    /**
     * Tâche planifiée pour envoyer les rappels de renouvellement de contrat
     */
    @Scheduled(cron = "0 0 10 * * ?") // Tous les jours à 10h00
    @Transactional
    public void sendContractRenewalReminders() {
        LocalDate aujourdhui = LocalDate.now();
        LocalDate dateLimite = aujourdhui.plusDays(contractRenewalDaysBefore);
        
        // Récupérer les contrats qui expirent dans X jours
        List<ContratLocation> contratsARenouveler = contratRepository
                .findByDateFinBetweenAndStatut(aujourdhui, dateLimite, Enums.StatutContrat.ACTIF);
        
        for (ContratLocation contrat : contratsARenouveler) {
            try {
                // Calculer les jours restants
                long joursRestants = ChronoUnit.DAYS.between(aujourdhui, contrat.getDateFin());
                
                // Envoyer une notification SMS au locataire
                boolean smsSent = smsService.sendContractNotification(
                        contrat.getLocataire().getPhone(),
                        "Renouvellement de contrat",
                        "Votre contrat n°" + contrat.getNumeroContrat() + 
                        " expire dans " + joursRestants + " jours. " +
                        "Pensez à le renouveler."
                );
                
                // Envoyer des emails
                emailService.sendContractRenewalReminder(contrat);
                
                if (smsSent) {
                    log.info("Rappel de renouvellement envoyé pour le contrat: {}", 
                            contrat.getNumeroContrat());
                }
                
            } catch (Exception e) {
                log.error("Erreur lors de l'envoi du rappel pour le contrat: {}", 
                         contrat.getNumeroContrat(), e);
            }
        }
        
        if (!contratsARenouveler.isEmpty()) {
            log.info("{} rappels de renouvellement de contrat envoyés", 
                    contratsARenouveler.size());
        }
    }
    
    /**
     * Tâche planifiée pour vérifier les contrats expirés
     */
    @Scheduled(cron = "0 0 8 * * ?") // Tous les jours à 8h00
    @Transactional
    public void checkExpiredContracts() {
        LocalDate aujourdhui = LocalDate.now();
        
        // Récupérer les contrats actifs dont la date de fin est passée
        List<ContratLocation> contratsExpires = contratRepository
                .findByDateFinBeforeAndStatut(aujourdhui, Enums.StatutContrat.ACTIF);
        
        for (ContratLocation contrat : contratsExpires) {
            try {
                // Marquer le contrat comme terminé
                contrat.setStatut(Enums.StatutContrat.TERMINE);
                contratRepository.save(contrat);
                
                // Libérer le bien
                contrat.getBien().setStatut(Enums.StatutBien.DISPONIBLE);
                
                log.info("Contrat marqué comme terminé: {}", contrat.getNumeroContrat());
                
            } catch (Exception e) {
                log.error("Erreur lors du traitement du contrat expiré: {}", 
                         contrat.getNumeroContrat(), e);
            }
        }
        
        if (!contratsExpires.isEmpty()) {
            log.info("{} contrats marqués comme terminés", contratsExpires.size());
        }
    }
    
    /**
     * Tâche planifiée pour les notifications quotidiennes
     */
    @Scheduled(cron = "0 30 8 * * ?") // Tous les jours à 8h30
    public void sendDailySummary() {
        LocalDate aujourdhui = LocalDate.now();
        
        try {
            // Statistiques du jour
            long paiementsAujourdhui = paiementRepository
                    .countByDateEcheance(aujourdhui);
            
            long paiementsEnRetard = paiementRepository
                    .countByDateEcheanceBeforeAndStatut(
                            aujourdhui, Enums.StatutPaiement.EN_ATTENTE);
            
            long contratsExpirant = contratRepository
                    .countByDateFinBetweenAndStatut(
                            aujourdhui, aujourdhui.plusDays(7), Enums.StatutContrat.ACTIF);
            
            log.info("Résumé quotidien - Paiements aujourd'hui: {}, " +
                    "Paiements en retard: {}, Contrats expirant cette semaine: {}",
                    paiementsAujourdhui, paiementsEnRetard, contratsExpirant);
            
        } catch (Exception e) {
            log.error("Erreur lors de la génération du résumé quotidien", e);
        }
    }
    
    /**
     * Annuler tous les rappels pour un paiement
     */
    public void cancelPaymentReminders(Paiement paiement) {
        log.info("Rappels annulés pour le paiement: {}", paiement.getReference());
    }
    
    /**
     * Annuler tous les rappels pour un contrat
     */
    public void cancelContractReminders(ContratLocation contrat) {
        log.info("Rappels annulés pour le contrat: {}", contrat.getNumeroContrat());
    }
}