package repository;

import com.immobilier.model.ContratLocation;
import com.immobilier.model.Enums;
import com.immobilier.model.User;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.time.LocalDate;
import java.util.List;
import java.util.Optional;

@Repository
public interface ContratRepository extends JpaRepository<ContratLocation, String> {
    
    // Trouver par numéro de contrat
    Optional<ContratLocation> findByNumeroContrat(String numeroContrat);
    
    // Trouver par bien
    Page<ContratLocation> findByBienId(String bienId, Pageable pageable);
    List<ContratLocation> findByBienId(String bienId);
    
    // Trouver par locataire
    Page<ContratLocation> findByLocataire(User locataire, Pageable pageable);
    List<ContratLocation> findByLocataire(User locataire);
    
    // Trouver par propriétaire
    Page<ContratLocation> findByProprietaire(User proprietaire, Pageable pageable);
    List<ContratLocation> findByProprietaire(User proprietaire);
    
    // Trouver par statut
    Page<ContratLocation> findByStatut(Enums.StatutContrat statut, Pageable pageable);
    List<ContratLocation> findByStatut(Enums.StatutContrat statut);
    
    // Trouver par locataire et statut
    Page<ContratLocation> findByLocataireAndStatut(User locataire, Enums.StatutContrat statut, Pageable pageable);
    List<ContratLocation> findByLocataireAndStatut(User locataire, Enums.StatutContrat statut);
    
    // Trouver par propriétaire et statut
    Page<ContratLocation> findByProprietaireAndStatut(User proprietaire, Enums.StatutContrat statut, Pageable pageable);
    List<ContratLocation> findByProprietaireAndStatut(User proprietaire, Enums.StatutContrat statut);
    
    // Trouver par date de fin avant une certaine date et statut
    List<ContratLocation> findByDateFinBeforeAndStatut(LocalDate date, Enums.StatutContrat statut);
    
    // Trouver par date de fin entre deux dates et statut
    List<ContratLocation> findByDateFinBetweenAndStatut(LocalDate start, LocalDate end, Enums.StatutContrat statut);
    
    // Trouver par propriétaire et date de fin avant une certaine date et statut
    List<ContratLocation> findByProprietaireAndDateFinBeforeAndStatut(
            User proprietaire, LocalDate date, Enums.StatutContrat statut);
    
    // Trouver les contrats actifs
    List<ContratLocation> findByStatut(Enums.StatutContrat.ACTIF);
    
    // Trouver les contrats expirant bientôt
    @Query("SELECT c FROM ContratLocation c WHERE " +
           "c.statut = 'ACTIF' AND " +
           "c.dateFin BETWEEN :startDate AND :endDate")
    List<ContratLocation> findExpiringContracts(
            @Param("startDate") LocalDate startDate,
            @Param("endDate") LocalDate endDate);
    
    // Rechercher des contrats
    @Query("SELECT c FROM ContratLocation c WHERE " +
           "LOWER(c.numeroContrat) LIKE LOWER(CONCAT('%', :keyword, '%')) OR " +
           "LOWER(c.conditionsParticulieres) LIKE LOWER(CONCAT('%', :keyword, '%'))")
    Page<ContratLocation> search(@Param("keyword") String keyword, Pageable pageable);
    
    // Compter par statut
    long countByStatut(Enums.StatutContrat statut);
    
    // Compter par locataire
    long countByLocataire(User locataire);
    
    // Compter par propriétaire
    long countByProprietaire(User proprietaire);
    
    // Compter par locataire et statut
    long countByLocataireAndStatut(User locataire, Enums.StatutContrat statut);
    
    // Compter par propriétaire et statut
    long countByProprietaireAndStatut(User proprietaire, Enums.StatutContrat statut);
    
    // Compter par propriétaire et date de fin avant une certaine date et statut
    long countByProprietaireAndDateFinBeforeAndStatut(
            User proprietaire, LocalDate date, Enums.StatutContrat statut);
    
    // Calculer le revenu mensuel total
    @Query("SELECT SUM(c.loyerMensuel + COALESCE(c.chargesMensuelles, 0)) FROM ContratLocation c WHERE c.statut = 'ACTIF'")
    Double calculateTotalMonthlyRevenue();
    
    // Calculer le revenu mensuel par propriétaire
    @Query("SELECT SUM(c.loyerMensuel + COALESCE(c.chargesMensuelles, 0)) FROM ContratLocation c WHERE c.proprietaire = :proprietaire AND c.statut = 'ACTIF'")
    Double calculateMonthlyRevenueByProprietaire(@Param("proprietaire") User proprietaire);
    
    // Vérifier si un locataire a un contrat actif pour un bien
    boolean existsByBienIdAndLocataireIdAndStatut(String bienId, String locataireId, Enums.StatutContrat statut);
    
    // Vérifier si un bien a un contrat actif
    boolean existsByBienIdAndStatut(String bienId, Enums.StatutContrat statut);
}