package service;

import com.immobilier.model.*;
import com.immobilier.model.dto.PaiementRequest;
import com.immobilier.model.dto.PaiementStatistiquesRequest;
import com.immobilier.model.dto.PaiementValidationRequest;
import com.immobilier.repository.BienRepository;
import com.immobilier.repository.ContratRepository;
import com.immobilier.repository.PaiementRepository;
import com.immobilier.repository.UserRepository;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDate;
import java.time.LocalDateTime;
import java.time.YearMonth;
import java.util.List;
import java.util.UUID;

@Service
@RequiredArgsConstructor
@Slf4j
public class PaiementService {
    
    private final PaiementRepository paiementRepository;
    private final ContratRepository contratRepository;
    private final BienRepository bienRepository;
    private final UserRepository userRepository;
    private final AuthService authService;
    private final PdfService pdfService;
    private final ReminderService reminderService;
    private final EmailService emailService;
    
    /**
     * Créer un paiement manuel
     */
    @Transactional
    public Paiement createPaiement(PaiementRequest request) {
        User currentUser = authService.getCurrentUser();
        
        // Récupérer le contrat
        ContratLocation contrat = contratRepository.findById(request.getContratId())
                .orElseThrow(() -> new RuntimeException("Contrat non trouvé"));
        
        // Vérifier les permissions
        checkContratAccess(contrat);
        
        // Vérifier que le contrat est actif
        if (!contrat.isActif()) {
            throw new RuntimeException("Le paiement ne peut être créé que pour un contrat actif");
        }
        
        // Générer une référence unique
        String reference = generatePaymentReference();
        
        // Créer le paiement
        Paiement paiement = Paiement.builder()
                .reference(reference)
                .contrat(contrat)
                .bien(contrat.getBien())
                .locataire(contrat.getLocataire())
                .proprietaire(contrat.getProprietaire())
                .user(currentUser)
                .montant(request.getMontant())
                .dateEcheance(request.getDateEcheance())
                .methodePaiement(request.getMethodePaiement())
                .statut(Enums.StatutPaiement.EN_ATTENTE)
                .notes(request.getNotes())
                .createdAt(LocalDateTime.now())
                .build();
        
        paiement = paiementRepository.save(paiement);
        log.info("Paiement créé: {} pour le contrat: {}", reference, contrat.getNumeroContrat());
        
        // Planifier un rappel si nécessaire
        reminderService.schedulePaymentReminder(paiement);
        
        return paiement;
    }
    
    /**
     * Valider un paiement (marquer comme payé)
     */
    @Transactional
    public Paiement validerPaiement(String paiementId, PaiementValidationRequest request) {
        Paiement paiement = paiementRepository.findById(paiementId)
                .orElseThrow(() -> new RuntimeException("Paiement non trouvé"));
        
        // Vérifier les permissions
        checkPaiementAccess(paiement);
        
        // Vérifier que le paiement est en attente
        if (!paiement.estEnAttente()) {
            throw new RuntimeException("Seuls les paiements en attente peuvent être validés");
        }
        
        // Mettre à jour le paiement
        paiement.setStatut(Enums.StatutPaiement.PAYE);
        paiement.setDatePaiement(request.getDatePaiement());
        paiement.setTransactionId(request.getTransactionId());
        paiement.setPreuvePaiement(request.getPreuvePaiement());
        
        paiement = paiementRepository.save(paiement);
        log.info("Paiement validé: {}", paiementId);
        
        // Générer la quittance PDF
        try {
            String quittancePath = pdfService.generateQuittancePdf(paiement);
            paiement.setFichierQuittance(quittancePath);
            paiementRepository.save(paiement);
        } catch (Exception e) {
            log.error("Erreur lors de la génération de la quittance", e);
        }
        
        // Envoyer un email de confirmation au locataire
        emailService.sendPaymentConfirmation(paiement);
        
        return paiement;
    }
    
    /**
     * Annuler un paiement
     */
    @Transactional
    public Paiement annulerPaiement(String paiementId, String raison) {
        Paiement paiement = paiementRepository.findById(paiementId)
                .orElseThrow(() -> new RuntimeException("Paiement non trouvé"));
        
        // Vérifier les permissions
        checkPaiementAccess(paiement);
        
        // Mettre à jour le paiement
        paiement.setStatut(Enums.StatutPaiement.ANNULE);
        paiement.setNotes((paiement.getNotes() != null ? paiement.getNotes() + "\n" : "") +
                         "Annulé le " + LocalDateTime.now() + " : " + raison);
        
        paiement = paiementRepository.save(paiement);
        log.info("Paiement annulé: {}", paiementId);
        
        return paiement;
    }
    
    /**
     * Planifier les paiements pour un contrat
     */
    @Transactional
    public void schedulePaymentsForContrat(ContratLocation contrat) {
        LocalDate dateDebut = contrat.getDateDebut();
        LocalDate dateFin = contrat.getDateFin();
        
        // Calculer le nombre de mois
        long nombreMois = contrat.getDureeMois();
        
        for (int i = 0; i < nombreMois; i++) {
            LocalDate dateEcheance = dateDebut.plusMonths(i)
                    .withDayOfMonth(contrat.getJourPaiement());
            
            // Si le jour n'existe pas dans le mois (ex: 31 février), utiliser le dernier jour
            if (dateEcheance.getMonthValue() != dateDebut.plusMonths(i).getMonthValue()) {
                dateEcheance = YearMonth.from(dateDebut.plusMonths(i)).atEndOfMonth();
            }
            
            // S'assurer que la date d'échéance n'est pas avant la date de début
            if (dateEcheance.isBefore(dateDebut)) {
                dateEcheance = dateDebut.withDayOfMonth(contrat.getJourPaiement());
            }
            
            // Générer une référence
            String reference = "PAY-" + contrat.getNumeroContrat() + "-" + 
                             String.format("%03d", i + 1);
            
            // Créer le paiement
            Paiement paiement = Paiement.builder()
                    .reference(reference)
                    .contrat(contrat)
                    .bien(contrat.getBien())
                    .locataire(contrat.getLocataire())
                    .proprietaire(contrat.getProprietaire())
                    .user(contrat.getLocataire())
                    .montant(contrat.getLoyerTotal())
                    .dateEcheance(dateEcheance)
                    .methodePaiement(contrat.getMethodePaiement())
                    .statut(Enums.StatutPaiement.EN_ATTENTE)
                    .createdAt(LocalDateTime.now())
                    .build();
            
            paiementRepository.save(paiement);
            
            // Planifier un rappel
            reminderService.schedulePaymentReminder(paiement);
        }
        
        log.info("{} paiements planifiés pour le contrat: {}", 
                nombreMois, contrat.getNumeroContrat());
    }
    
    /**
     * Mettre à jour les paiements pour un contrat renouvelé
     */
    @Transactional
    public void updatePaymentsForRenewedContrat(ContratLocation contrat) {
        // Annuler les paiements futurs non payés
        List<Paiement> paiementsFuturs = paiementRepository
                .findByContratAndDateEcheanceAfterAndStatut(
                        contrat, LocalDate.now(), Enums.StatutPaiement.EN_ATTENTE);
        
        for (Paiement paiement : paiementsFuturs) {
            paiement.setStatut(Enums.StatutPaiement.ANNULE);
            paiement.setNotes((paiement.getNotes() != null ? paiement.getNotes() + "\n" : "") +
                             "Annulé le " + LocalDateTime.now() + " : Contrat renouvelé");
            paiementRepository.save(paiement);
        }
        
        // Planifier les nouveaux paiements
        schedulePaymentsForContrat(contrat);
        
        log.info("Paiements mis à jour pour le contrat renouvelé: {}", 
                contrat.getNumeroContrat());
    }
    
    /**
     * Annuler les paiements futurs d'un contrat
     */
    @Transactional
    public void cancelFuturePayments(ContratLocation contrat) {
        List<Paiement> paiementsFuturs = paiementRepository
                .findByContratAndDateEcheanceAfterAndStatut(
                        contrat, LocalDate.now(), Enums.StatutPaiement.EN_ATTENTE);
        
        for (Paiement paiement : paiementsFuturs) {
            paiement.setStatut(Enums.StatutPaiement.ANNULE);
            paiement.setNotes((paiement.getNotes() != null ? paiement.getNotes() + "\n" : "") +
                             "Annulé le " + LocalDateTime.now() + " : Contrat résilié");
            paiementRepository.save(paiement);
        }
        
        log.info("{} paiements futurs annulés pour le contrat: {}", 
                paiementsFuturs.size(), contrat.getNumeroContrat());
    }
    
    /**
     * Obtenir un paiement par son ID
     */
    public Paiement getPaiementById(String paiementId) {
        return paiementRepository.findById(paiementId)
                .orElseThrow(() -> new RuntimeException("Paiement non trouvé"));
    }
    
    /**
     * Obtenir un paiement par sa référence
     */
    public Paiement getPaiementByReference(String reference) {
        return paiementRepository.findByReference(reference)
                .orElseThrow(() -> new RuntimeException("Paiement non trouvé"));
    }
    
    /**
     * Obtenir tous les paiements avec pagination
     */
    public Page<Paiement> getAllPaiements(Pageable pageable) {
        User currentUser = authService.getCurrentUser();
        
        if (currentUser.isAdmin()) {
            return paiementRepository.findAll(pageable);
        } else if (currentUser.isProprietaire()) {
            return paiementRepository.findByProprietaire(currentUser, pageable);
        } else {
            return paiementRepository.findByLocataire(currentUser, pageable);
        }
    }
    
    /**
     * Obtenir les paiements par contrat
     */
    public Page<Paiement> getPaiementsByContrat(String contratId, Pageable pageable) {
        ContratLocation contrat = contratRepository.findById(contratId)
                .orElseThrow(() -> new RuntimeException("Contrat non trouvé"));
        
        checkContratAccess(contrat);
        
        return paiementRepository.findByContrat(contrat, pageable);
    }
    
    /**
     * Obtenir les paiements par locataire
     */
    public Page<Paiement> getPaiementsByLocataire(String locataireId, Pageable pageable) {
        User locataire = userRepository.findById(locataireId)
                .orElseThrow(() -> new RuntimeException("Locataire non trouvé"));
        
        checkUserAccess(locataire);
        
        return paiementRepository.findByLocataire(locataire, pageable);
    }
    
    /**
     * Obtenir les paiements par propriétaire
     */
    public Page<Paiement> getPaiementsByProprietaire(String proprietaireId, Pageable pageable) {
        User proprietaire = userRepository.findById(proprietaireId)
                .orElseThrow(() -> new RuntimeException("Propriétaire non trouvé"));
        
        checkUserAccess(proprietaire);
        
        return paiementRepository.findByProprietaire(proprietaire, pageable);
    }
    
    /**
     * Obtenir les paiements par statut
     */
    public Page<Paiement> getPaiementsByStatut(Enums.StatutPaiement statut, Pageable pageable) {
        User currentUser = authService.getCurrentUser();
        
        if (currentUser.isAdmin()) {
            return paiementRepository.findByStatut(statut, pageable);
        } else if (currentUser.isProprietaire()) {
            return paiementRepository.findByProprietaireAndStatut(currentUser, statut, pageable);
        } else {
            return paiementRepository.findByLocataireAndStatut(currentUser, statut, pageable);
        }
    }
    
    /**
     * Obtenir les paiements en retard
     */
    public Page<Paiement> getPaiementsEnRetard(Pageable pageable) {
        User currentUser = authService.getCurrentUser();
        LocalDate aujourdhui = LocalDate.now();
        
        if (currentUser.isAdmin()) {
            return paiementRepository.findByDateEcheanceBeforeAndStatut(
                    aujourdhui, Enums.StatutPaiement.EN_ATTENTE, pageable);
        } else if (currentUser.isProprietaire()) {
            return paiementRepository.findByProprietaireAndDateEcheanceBeforeAndStatut(
                    currentUser, aujourdhui, Enums.StatutPaiement.EN_ATTENTE, pageable);
        } else {
            return paiementRepository.findByLocataireAndDateEcheanceBeforeAndStatut(
                    currentUser, aujourdhui, Enums.StatutPaiement.EN_ATTENTE, pageable);
        }
    }
    
    /**
     * Obtenir les paiements par période
     */
    public Page<Paiement> getPaiementsByPeriode(LocalDate dateDebut, LocalDate dateFin, Pageable pageable) {
        User currentUser = authService.getCurrentUser();
        
        if (currentUser.isAdmin()) {
            return paiementRepository.findByDateEcheanceBetween(dateDebut, dateFin, pageable);
        } else if (currentUser.isProprietaire()) {
            return paiementRepository.findByProprietaireAndDateEcheanceBetween(
                    currentUser, dateDebut, dateFin, pageable);
        } else {
            return paiementRepository.findByLocataireAndDateEcheanceBetween(
                    currentUser, dateDebut, dateFin, pageable);
        }
    }
    
    /**
     * Obtenir les statistiques des paiements
     */
    public Object getStatistiques(PaiementStatistiquesRequest request) {
        User currentUser = authService.getCurrentUser();
        
        LocalDate dateDebut = request.getDateDebut() != null ? 
                request.getDateDebut() : LocalDate.now().withDayOfMonth(1);
        LocalDate dateFin = request.getDateFin() != null ? 
                request.getDateFin() : LocalDate.now();
        
        double totalPercu = 0.0;
        double totalEnAttente = 0.0;
        double totalEnRetard = 0.0;
        long nombrePaiements = 0;
        
        if (currentUser.isAdmin()) {
            totalPercu = paiementRepository.calculateTotalAmountByStatutAndPeriod(
                    Enums.StatutPaiement.PAYE, dateDebut, dateFin);
            totalEnAttente = paiementRepository.calculateTotalAmountByStatutAndPeriod(
                    Enums.StatutPaiement.EN_ATTENTE, dateDebut, dateFin);
            totalEnRetard = paiementRepository.calculateTotalAmountOverdue(dateFin);
            nombrePaiements = paiementRepository.countByDateEcheanceBetween(dateDebut, dateFin);
        } else if (currentUser.isProprietaire()) {
            totalPercu = paiementRepository.calculateTotalAmountByProprietaireAndStatutAndPeriod(
                    currentUser, Enums.StatutPaiement.PAYE, dateDebut, dateFin);
            totalEnAttente = paiementRepository.calculateTotalAmountByProprietaireAndStatutAndPeriod(
                    currentUser, Enums.StatutPaiement.EN_ATTENTE, dateDebut, dateFin);
            totalEnRetard = paiementRepository.calculateTotalAmountOverdueByProprietaire(
                    currentUser, dateFin);
            nombrePaiements = paiementRepository.countByProprietaireAndDateEcheanceBetween(
                    currentUser, dateDebut, dateFin);
        } else {
            totalPercu = paiementRepository.calculateTotalAmountByLocataireAndStatutAndPeriod(
                    currentUser, Enums.StatutPaiement.PAYE, dateDebut, dateFin);
            totalEnAttente = paiementRepository.calculateTotalAmountByLocataireAndStatutAndPeriod(
                    currentUser, Enums.StatutPaiement.EN_ATTENTE, dateDebut, dateFin);
            totalEnRetard = paiementRepository.calculateTotalAmountOverdueByLocataire(
                    currentUser, dateFin);
            nombrePaiements = paiementRepository.countByLocataireAndDateEcheanceBetween(
                    currentUser, dateDebut, dateFin);
        }
        
        return new Object() {
            public final LocalDate dateDebut = dateDebut;
            public final LocalDate dateFin = dateFin;
            public final double totalPercu = totalPercu;
            public final double totalEnAttente = totalEnAttente;
            public final double totalEnRetard = totalEnRetard;
            public final long nombrePaiements = nombrePaiements;
            public final double tauxRecouvrement = totalPercu + totalEnAttente > 0 ? 
                    totalPercu / (totalPercu + totalEnAttente) * 100 : 0;
        };
    }
    
    /**
     * Tâche planifiée pour mettre à jour les statuts des paiements en retard
     */
    @Scheduled(cron = "0 0 8 * * ?") // Tous les jours à 8h00
    @Transactional
    public void updateOverduePayments() {
        LocalDate aujourdhui = LocalDate.now();
        List<Paiement> paiementsEnRetard = paiementRepository
                .findByDateEcheanceBeforeAndStatut(aujourdhui, Enums.StatutPaiement.EN_ATTENTE);
        
        for (Paiement paiement : paiementsEnRetard) {
            paiement.setStatut(Enums.StatutPaiement.EN_RETARD);
            paiementRepository.save(paiement);
            
            log.info("Paiement marqué comme en retard: {}", paiement.getReference());
            
            // Envoyer une notification au locataire
            emailService.sendPaymentOverdueReminder(paiement);
        }
        
        if (!paiementsEnRetard.isEmpty()) {
            log.info("{} paiements marqués comme en retard", paiementsEnRetard.size());
        }
    }
    
    /**
     * Générer une référence de paiement unique
     */
    private String generatePaymentReference() {
        String datePart = LocalDate.now().getYear() + 
                         String.format("%02d", LocalDate.now().getMonthValue()) +
                         String.format("%02d", LocalDate.now().getDayOfMonth());
        String randomPart = UUID.randomUUID().toString().substring(0, 8).toUpperCase();
        
        return "PAY-" + datePart + "-" + randomPart;
    }
    
    /**
     * Vérifier l'accès à un contrat
     */
    private void checkContratAccess(ContratLocation contrat) {
        User currentUser = authService.getCurrentUser();
        
        if (!currentUser.isAdmin() && 
            !contrat.getProprietaire().getId().equals(currentUser.getId()) &&
            !contrat.getLocataire().getId().equals(currentUser.getId())) {
            throw new RuntimeException("Vous n'avez pas accès à ce contrat");
        }
    }
    
    /**
     * Vérifier l'accès à un paiement
     */
    private void checkPaiementAccess(Paiement paiement) {
        User currentUser = authService.getCurrentUser();
        
        if (!currentUser.isAdmin() && 
            !paiement.getProprietaire().getId().equals(currentUser.getId()) &&
            !paiement.getLocataire().getId().equals(currentUser.getId())) {
            throw new RuntimeException("Vous n'avez pas accès à ce paiement");
        }
    }
    
    /**
     * Vérifier l'accès à un utilisateur
     */
    private void checkUserAccess(User user) {
        User currentUser = authService.getCurrentUser();
        
        if (!currentUser.isAdmin() && !user.getId().equals(currentUser.getId())) {
            throw new RuntimeException("Vous n'avez pas accès à cet utilisateur");
        }
    }
}
