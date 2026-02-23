package service;

import com.immobilier.model.*;
import com.immobilier.model.dto.ContratRenouvellementRequest;
import com.immobilier.model.dto.ContratRequest;
import com.immobilier.model.dto.ContratResiliationRequest;
import com.immobilier.repository.BienRepository;
import com.immobilier.repository.ContratRepository;
import com.immobilier.repository.UserRepository;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDate;
import java.time.LocalDateTime;
import java.time.temporal.ChronoUnit;
import java.util.List;
import java.util.UUID;

@Service
@RequiredArgsConstructor
@Slf4j
public class ContratService {
    
    private final ContratRepository contratRepository;
    private final BienRepository bienRepository;
    private final UserRepository userRepository;
    private final AuthService authService;
    private final PaiementService paiementService;
    private final PdfService pdfService;
    private final ReminderService reminderService;
    
    /**
     * Créer un nouveau contrat de location
     */
    @Transactional
    public ContratLocation createContrat(ContratRequest request) {
        // Obtenir l'utilisateur courant
        User currentUser = authService.getCurrentUser();
        
        // Vérifier que l'utilisateur est propriétaire ou admin
        if (!currentUser.isProprietaire() && !currentUser.isAdmin()) {
            throw new RuntimeException("Seuls les propriétaires peuvent créer des contrats");
        }
        
        // Récupérer le bien
        BienImmobilier bien = bienRepository.findById(request.getBienId())
                .orElseThrow(() -> new RuntimeException("Bien non trouvé"));
        
        // Vérifier que l'utilisateur est propriétaire du bien
        if (!currentUser.isAdmin() && 
            !bien.getProprietaire().getId().equals(currentUser.getId())) {
            throw new RuntimeException("Vous n'êtes pas propriétaire de ce bien");
        }
        
        // Vérifier que le bien est disponible
        if (!bien.isDisponible()) {
            throw new RuntimeException("Ce bien n'est pas disponible pour la location");
        }
        
        // Récupérer le locataire
        User locataire = userRepository.findById(request.getLocataireId())
                .orElseThrow(() -> new RuntimeException("Locataire non trouvé"));
        
        // Vérifier que le locataire est actif et vérifié
        if (!locataire.isActive() || !locataire.isVerified()) {
            throw new RuntimeException("Le locataire n'est pas actif ou vérifié");
        }
        
        // Calculer la durée en mois
        int dureeMois = (int) ChronoUnit.MONTHS.between(
                request.getDateDebut(), request.getDateFin());
        
        if (dureeMois <= 0) {
            throw new RuntimeException("La durée du contrat doit être d'au moins 1 mois");
        }
        
        // Générer un numéro de contrat unique
        String numeroContrat = generateContractNumber();
        
        // Créer le contrat
        ContratLocation contrat = ContratLocation.builder()
                .numeroContrat(numeroContrat)
                .bien(bien)
                .locataire(locataire)
                .proprietaire(bien.getProprietaire())
                .dateDebut(request.getDateDebut())
                .dateFin(request.getDateFin())
                .dureeMois(dureeMois)
                .loyerMensuel(request.getLoyerMensuel())
                .chargesMensuelles(request.getChargesMensuelles())
                .depotGarantie(request.getDepotGarantie())
                .jourPaiement(request.getJourPaiement() != null ? 
                        request.getJourPaiement() : 5) // Par défaut le 5 du mois
                .methodePaiement(request.getMethodePaiement())
                .frequencePaiement(request.getFrequencePaiement())
                .conditionsParticulieres(request.getConditionsParticulieres())
                .statut(Enums.StatutContrat.ACTIF)
                .createdAt(LocalDateTime.now())
                .build();
        
        // Mettre à jour le statut du bien
        bien.setStatut(Enums.StatutBien.OCCUPE);
        bienRepository.save(bien);
        
        contrat = contratRepository.save(contrat);
        log.info("Nouveau contrat créé: {} pour le bien: {}", 
                numeroContrat, bien.getReference());
        
        // Générer le contrat PDF
        try {
            String pdfPath = pdfService.generateContratPdf(contrat);
            contrat.setFichierContrat(pdfPath);
            contratRepository.save(contrat);
        } catch (Exception e) {
            log.error("Erreur lors de la génération du PDF du contrat", e);
        }
        
        // Planifier les paiements
        paiementService.schedulePaymentsForContrat(contrat);
        
        // Planifier les rappels
        reminderService.scheduleContratReminders(contrat);
        
        return contrat;
    }
    
    /**
     * Obtenir un contrat par son ID
     */
    public ContratLocation getContratById(String contratId) {
        return contratRepository.findById(contratId)
                .orElseThrow(() -> new RuntimeException("Contrat non trouvé"));
    }
    
    /**
     * Obtenir un contrat par son numéro
     */
    public ContratLocation getContratByNumero(String numeroContrat) {
        return contratRepository.findByNumeroContrat(numeroContrat)
                .orElseThrow(() -> new RuntimeException("Contrat non trouvé"));
    }
    
    /**
     * Obtenir tous les contrats avec pagination
     */
    public Page<ContratLocation> getAllContrats(Pageable pageable) {
        User currentUser = authService.getCurrentUser();
        
        if (currentUser.isAdmin()) {
            return contratRepository.findAll(pageable);
        } else if (currentUser.isProprietaire()) {
            return contratRepository.findByProprietaire(currentUser, pageable);
        } else {
            return contratRepository.findByLocataire(currentUser, pageable);
        }
    }
    
    /**
     * Obtenir les contrats par bien
     */
    public Page<ContratLocation> getContratsByBien(String bienId, Pageable pageable) {
        BienImmobilier bien = bienRepository.findById(bienId)
                .orElseThrow(() -> new RuntimeException("Bien non trouvé"));
        
        checkBienAccess(bien);
        
        return contratRepository.findByBien(bien, pageable);
    }
    
    /**
     * Obtenir les contrats par locataire
     */
    public Page<ContratLocation> getContratsByLocataire(String locataireId, Pageable pageable) {
        User locataire = userRepository.findById(locataireId)
                .orElseThrow(() -> new RuntimeException("Locataire non trouvé"));
        
        checkUserAccess(locataire);
        
        return contratRepository.findByLocataire(locataire, pageable);
    }
    
    /**
     * Obtenir les contrats par propriétaire
     */
    public Page<ContratLocation> getContratsByProprietaire(String proprietaireId, Pageable pageable) {
        User proprietaire = userRepository.findById(proprietaireId)
                .orElseThrow(() -> new RuntimeException("Propriétaire non trouvé"));
        
        checkUserAccess(proprietaire);
        
        return contratRepository.findByProprietaire(proprietaire, pageable);
    }
    
    /**
     * Obtenir les contrats par statut
     */
    public Page<ContratLocation> getContratsByStatut(Enums.StatutContrat statut, Pageable pageable) {
        User currentUser = authService.getCurrentUser();
        
        if (currentUser.isAdmin()) {
            return contratRepository.findByStatut(statut, pageable);
        } else if (currentUser.isProprietaire()) {
            return contratRepository.findByProprietaireAndStatut(currentUser, statut, pageable);
        } else {
            return contratRepository.findByLocataireAndStatut(currentUser, statut, pageable);
        }
    }
    
    /**
     * Obtenir les contrats actifs
     */
    public Page<ContratLocation> getContratsActifs(Pageable pageable) {
        return getContratsByStatut(Enums.StatutContrat.ACTIF, pageable);
    }
    
    /**
     * Obtenir les contrats expirant bientôt
     */
    public List<ContratLocation> getContratsExpirantBientot(int joursAvantExpiration) {
        LocalDate dateLimite = LocalDate.now().plusDays(joursAvantExpiration);
        return contratRepository.findByDateFinBeforeAndStatut(dateLimite, Enums.StatutContrat.ACTIF);
    }
    
    /**
     * Renouveler un contrat
     */
    @Transactional
    public ContratLocation renouvelerContrat(String contratId, 
                                            ContratRenouvellementRequest request) {
        ContratLocation contrat = contratRepository.findById(contratId)
                .orElseThrow(() -> new RuntimeException("Contrat non trouvé"));
        
        checkContratAccess(contrat);
        
        // Vérifier que le contrat est actif
        if (!contrat.isActif()) {
            throw new RuntimeException("Seuls les contrats actifs peuvent être renouvelés");
        }
        
        // Vérifier la nouvelle date de fin
        if (!request.getNouvelleDateFin().isAfter(contrat.getDateFin())) {
            throw new RuntimeException("La nouvelle date de fin doit être après la date de fin actuelle");
        }
        
        // Calculer la nouvelle durée
        int nouvelleDureeMois = (int) ChronoUnit.MONTHS.between(
                contrat.getDateDebut(), request.getNouvelleDateFin());
        
        // Mettre à jour le contrat
        contrat.setDateFin(request.getNouvelleDateFin());
        contrat.setDureeMois(nouvelleDureeMois);
        
        if (request.getNouveauLoyer() != null && request.getNouveauLoyer() > 0) {
            contrat.setLoyerMensuel(request.getNouveauLoyer());
        }
        
        contrat.setDateRenouvellement(LocalDate.now());
        contrat.setStatut(Enums.StatutContrat.RENOUVELE);
        
        contrat = contratRepository.save(contrat);
        log.info("Contrat renouvelé: {}", contratId);
        
        // Mettre à jour les paiements futurs
        paiementService.updatePaymentsForRenewedContrat(contrat);
        
        // Planifier les nouveaux rappels
        reminderService.scheduleContratReminders(contrat);
        
        return contrat;
    }
    
    /**
     * Résilier un contrat
     */
    @Transactional
    public ContratLocation resilierContrat(String contratId, 
                                          ContratResiliationRequest request) {
        ContratLocation contrat = contratRepository.findById(contratId)
                .orElseThrow(() -> new RuntimeException("Contrat non trouvé"));
        
        checkContratAccess(contrat);
        
        // Vérifier que le contrat est actif
        if (!contrat.isActif()) {
            throw new RuntimeException("Seuls les contrats actifs peuvent être résiliés");
        }
        
        // Mettre à jour le contrat
        contrat.setStatut(Enums.StatutContrat.RESILIE);
        contrat.setDateResiliation(request.getDateResiliation());
        contrat.setRaisonResiliation(request.getRaison());
        
        // Libérer le bien
        BienImmobilier bien = contrat.getBien();
        bien.setStatut(Enums.StatutBien.DISPONIBLE);
        bienRepository.save(bien);
        
        contrat = contratRepository.save(contrat);
        log.info("Contrat résilié: {}", contratId);
        
        // Annuler les paiements futurs
        paiementService.cancelFuturePayments(contrat);
        
        return contrat;
    }
    
    /**
     * Obtenir les statistiques des contrats
     */
    public Object getStatistiques() {
        User currentUser = authService.getCurrentUser();
        
        long totalContrats;
        long contratsActifs;
        long contratsExpirant;
        double revenuMensuelTotal = 0.0;
        
        if (currentUser.isAdmin()) {
            totalContrats = contratRepository.count();
            contratsActifs = contratRepository.countByStatut(Enums.StatutContrat.ACTIF);
            contratsExpirant = contratRepository.countByDateFinBeforeAndStatut(
                    LocalDate.now().plusDays(30), Enums.StatutContrat.ACTIF);
            revenuMensuelTotal = contratRepository.calculateTotalMonthlyRevenue();
        } else if (currentUser.isProprietaire()) {
            totalContrats = contratRepository.countByProprietaire(currentUser);
            contratsActifs = contratRepository.countByProprietaireAndStatut(
                    currentUser, Enums.StatutContrat.ACTIF);
            contratsExpirant = contratRepository.countByProprietaireAndDateFinBeforeAndStatut(
                    currentUser, LocalDate.now().plusDays(30), Enums.StatutContrat.ACTIF);
            revenuMensuelTotal = contratRepository.calculateMonthlyRevenueByProprietaire(currentUser);
        } else {
            totalContrats = contratRepository.countByLocataire(currentUser);
            contratsActifs = contratRepository.countByLocataireAndStatut(
                    currentUser, Enums.StatutContrat.ACTIF);
            contratsExpirant = 0; // Non applicable pour les locataires
        }
        
        return new Object() {
            public final long total = totalContrats;
            public final long actifs = contratsActifs;
            public final long expirant = contratsExpirant;
            public final double revenuMensuelTotal = revenuMensuelTotal;
        };
    }
    
    /**
     * Générer un numéro de contrat unique
     */
    private String generateContractNumber() {
        String prefix = "CONTRAT-";
        String datePart = LocalDate.now().getYear() + "-" + 
                         String.format("%02d", LocalDate.now().getMonthValue());
        String randomPart = UUID.randomUUID().toString().substring(0, 8).toUpperCase();
        
        return prefix + datePart + "-" + randomPart;
    }
    
    /**
     * Vérifier l'accès à un bien
     */
    private void checkBienAccess(BienImmobilier bien) {
        User currentUser = authService.getCurrentUser();
        
        if (!currentUser.isAdmin() && 
            !bien.getProprietaire().getId().equals(currentUser.getId()) &&
            !bien.getContrats().stream()
                    .anyMatch(c -> c.getLocataire().getId().equals(currentUser.getId()))) {
            throw new RuntimeException("Vous n'avez pas accès à ce bien");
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
}