package service;

import com.immobilier.model.BienImmobilier;
import com.immobilier.model.Enums;
import com.immobilier.model.User;
import com.immobilier.model.dto.BienRequest;
import com.immobilier.model.dto.BienUpdateRequest;
import com.immobilier.repository.BienRepository;
import com.immobilier.repository.UserRepository;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDateTime;
import java.util.List;
import java.util.UUID;

@Service
@RequiredArgsConstructor
@Slf4j
public class BienService {
    
    private final BienRepository bienRepository;
    private final UserRepository userRepository;
    private final AuthService authService;
    
    /**
     * Créer un nouveau bien immobilier
     */
    @Transactional
    public BienImmobilier createBien(BienRequest request) {
        // Obtenir l'utilisateur courant (propriétaire)
        User currentUser = authService.getCurrentUser();
        
        // Vérifier que l'utilisateur est propriétaire ou admin
        if (!currentUser.isProprietaire() && !currentUser.isAdmin()) {
            throw new RuntimeException("Seuls les propriétaires peuvent créer des biens");
        }
        
        // Vérifier l'unicité de la référence
        if (bienRepository.existsByReference(request.getReference())) {
            throw new RuntimeException("Cette référence existe déjà");
        }
        
        // Créer le bien
        BienImmobilier bien = BienImmobilier.builder()
                .reference(request.getReference())
                .type(request.getType())
                .adresse(request.getAdresse())
                .ville(request.getVille())
                .codePostal(request.getCodePostal())
                .pays(request.getPays())
                .surface(request.getSurface())
                .nombrePieces(request.getNombrePieces())
                .nombreChambres(request.getNombreChambres())
                .nombreSallesDeBain(request.getNombreSallesDeBain())
                .description(request.getDescription())
                .equipements(request.getEquipements())
                .images(request.getImages())
                .statut(request.getStatut())
                .loyerMensuel(request.getLoyerMensuel())
                .chargesMensuelles(request.getChargesMensuelles())
                .depotGarantie(request.getDepotGarantie())
                .dateDisponibilite(request.getDateDisponibilite())
                .lat(request.getLat())
                .lng(request.getLng())
                .proprietaire(currentUser)
                .createdAt(LocalDateTime.now())
                .build();
        
        bien = bienRepository.save(bien);
        log.info("Nouveau bien créé: {} par l'utilisateur: {}", 
                bien.getReference(), currentUser.getId());
        
        return bien;
    }
    
    /**
     * Mettre à jour un bien immobilier
     */
    @Transactional
    public BienImmobilier updateBien(String bienId, BienUpdateRequest request) {
        BienImmobilier bien = bienRepository.findById(bienId)
                .orElseThrow(() -> new RuntimeException("Bien non trouvé"));
        
        // Vérifier les permissions
        checkBienOwnership(bien);
        
        // Mettre à jour les champs
        if (request.getType() != null) {
            bien.setType(request.getType());
        }
        
        if (request.getAdresse() != null) {
            bien.setAdresse(request.getAdresse());
        }
        
        if (request.getVille() != null) {
            bien.setVille(request.getVille());
        }
        
        if (request.getCodePostal() != null) {
            bien.setCodePostal(request.getCodePostal());
        }
        
        if (request.getPays() != null) {
            bien.setPays(request.getPays());
        }
        
        if (request.getSurface() != null) {
            bien.setSurface(request.getSurface());
        }
        
        if (request.getNombrePieces() != null) {
            bien.setNombrePieces(request.getNombrePieces());
        }
        
        if (request.getNombreChambres() != null) {
            bien.setNombreChambres(request.getNombreChambres());
        }
        
        if (request.getNombreSallesDeBain() != null) {
            bien.setNombreSallesDeBain(request.getNombreSallesDeBain());
        }
        
        if (request.getDescription() != null) {
            bien.setDescription(request.getDescription());
        }
        
        if (request.getEquipements() != null) {
            bien.setEquipements(request.getEquipements());
        }
        
        if (request.getImages() != null) {
            bien.setImages(request.getImages());
        }
        
        if (request.getStatut() != null) {
            bien.setStatut(request.getStatut());
        }
        
        if (request.getLoyerMensuel() != null) {
            bien.setLoyerMensuel(request.getLoyerMensuel());
        }
        
        if (request.getChargesMensuelles() != null) {
            bien.setChargesMensuelles(request.getChargesMensuelles());
        }
        
        if (request.getDepotGarantie() != null) {
            bien.setDepotGarantie(request.getDepotGarantie());
        }
        
        if (request.getDateDisponibilite() != null) {
            bien.setDateDisponibilite(request.getDateDisponibilite());
        }
        
        if (request.getLat() != null) {
            bien.setLat(request.getLat());
        }
        
        if (request.getLng() != null) {
            bien.setLng(request.getLng());
        }
        
        bien = bienRepository.save(bien);
        log.info("Bien mis à jour: {}", bien.getId());
        
        return bien;
    }
    
    /**
     * Obtenir un bien par son ID
     */
    public BienImmobilier getBienById(String bienId) {
        return bienRepository.findById(bienId)
                .orElseThrow(() -> new RuntimeException("Bien non trouvé"));
    }
    
    /**
     * Obtenir un bien par sa référence
     */
    public BienImmobilier getBienByReference(String reference) {
        return bienRepository.findByReference(reference)
                .orElseThrow(() -> new RuntimeException("Bien non trouvé"));
    }
    
    /**
     * Obtenir tous les biens avec pagination
     */
    public Page<BienImmobilier> getAllBiens(Pageable pageable) {
        return bienRepository.findAll(pageable);
    }
    
    /**
     * Obtenir les biens par propriétaire
     */
    public Page<BienImmobilier> getBiensByProprietaire(String proprietaireId, Pageable pageable) {
        User proprietaire = userRepository.findById(proprietaireId)
                .orElseThrow(() -> new RuntimeException("Propriétaire non trouvé"));
        
        return bienRepository.findByProprietaire(proprietaire, pageable);
    }
    
    /**
     * Obtenir les biens par statut
     */
    public Page<BienImmobilier> getBiensByStatut(Enums.StatutBien statut, Pageable pageable) {
        return bienRepository.findByStatut(statut, pageable);
    }
    
    /**
     * Obtenir les biens par ville
     */
    public Page<BienImmobilier> getBiensByVille(String ville, Pageable pageable) {
        return bienRepository.findByVille(ville, pageable);
    }
    
    /**
     * Obtenir les biens par type
     */
    public Page<BienImmobilier> getBiensByType(Enums.TypeBien type, Pageable pageable) {
        return bienRepository.findByType(type, pageable);
    }
    
    /**
     * Rechercher des biens
     */
    public Page<BienImmobilier> searchBiens(String keyword, Pageable pageable) {
        return bienRepository.search(keyword, pageable);
    }
    
    /**
     * Obtenir les biens disponibles
     */
    public Page<BienImmobilier> getBiensDisponibles(Pageable pageable) {
        return bienRepository.findByStatut(Enums.StatutBien.DISPONIBLE, pageable);
    }
    
    /**
     * Supprimer un bien
     */
    @Transactional
    public void deleteBien(String bienId) {
        BienImmobilier bien = bienRepository.findById(bienId)
                .orElseThrow(() -> new RuntimeException("Bien non trouvé"));
        
        // Vérifier les permissions
        checkBienOwnership(bien);
        
        // Vérifier que le bien n'a pas de contrats actifs
        if (!bien.getContrats().isEmpty()) {
            throw new RuntimeException("Impossible de supprimer un bien avec des contrats actifs");
        }
        
        bienRepository.delete(bien);
        log.info("Bien supprimé: {}", bienId);
    }
    
    /**
     * Obtenir les statistiques des biens
     */
    public Object getStatistiques() {
        User currentUser = authService.getCurrentUser();
        
        long totalBiens;
        long biensDisponibles;
        long biensOccupes;
        double revenuMensuelTotal = 0.0;
        
        if (currentUser.isAdmin()) {
            totalBiens = bienRepository.count();
            biensDisponibles = bienRepository.countByStatut(Enums.StatutBien.DISPONIBLE);
            biensOccupes = bienRepository.countByStatut(Enums.StatutBien.OCCUPE);
            revenuMensuelTotal = bienRepository.calculateTotalMonthlyRevenue();
        } else {
            totalBiens = bienRepository.countByProprietaire(currentUser);
            biensDisponibles = bienRepository.countByProprietaireAndStatut(
                    currentUser, Enums.StatutBien.DISPONIBLE);
            biensOccupes = bienRepository.countByProprietaireAndStatut(
                    currentUser, Enums.StatutBien.OCCUPE);
            revenuMensuelTotal = bienRepository.calculateMonthlyRevenueByProprietaire(currentUser);
        }
        
        return new Object() {
            public final long total = totalBiens;
            public final long disponibles = biensDisponibles;
            public final long occupes = biensOccupes;
            public final double revenuMensuelTotal = revenuMensuelTotal;
            public final double tauxOccupation = totalBiens > 0 ? 
                    (double) biensOccupes / totalBiens * 100 : 0;
        };
    }
    
    /**
     * Vérifier si l'utilisateur courant est propriétaire du bien
     */
    private void checkBienOwnership(BienImmobilier bien) {
        User currentUser = authService.getCurrentUser();
        
        if (!currentUser.isAdmin() && 
            !bien.getProprietaire().getId().equals(currentUser.getId())) {
            throw new RuntimeException("Vous n'êtes pas autorisé à modifier ce bien");
        }
    }
    
    /**
     * Ajouter une image à un bien
     */
    @Transactional
    public BienImmobilier addImage(String bienId, String imageUrl) {
        BienImmobilier bien = bienRepository.findById(bienId)
                .orElseThrow(() -> new RuntimeException("Bien non trouvé"));
        
        checkBienOwnership(bien);
        
        bien.getImages().add(imageUrl);
        bien = bienRepository.save(bien);
        
        log.info("Image ajoutée au bien: {}", bienId);
        
        return bien;
    }
    
    /**
     * Supprimer une image d'un bien
     */
    @Transactional
    public BienImmobilier removeImage(String bienId, String imageUrl) {
        BienImmobilier bien = bienRepository.findById(bienId)
                .orElseThrow(() -> new RuntimeException("Bien non trouvé"));
        
        checkBienOwnership(bien);
        
        bien.getImages().remove(imageUrl);
        bien = bienRepository.save(bien);
        
        log.info("Image supprimée du bien: {}", bienId);
        
        return bien;
    }
}