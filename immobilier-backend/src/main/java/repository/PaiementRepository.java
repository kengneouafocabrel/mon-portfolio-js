package repository;

import com.immobilier.model.ContratLocation;
import com.immobilier.model.Enums;
import com.immobilier.model.Paiement;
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
public interface PaiementRepository extends JpaRepository<Paiement, String> {
    
    // Trouver par référence
    Optional<Paiement> findByReference(String reference);
    
    // Trouver par contrat
    Page<Paiement> findByContrat(ContratLocation contrat, Pageable pageable);
    List<Paiement> findByContrat(ContratLocation contrat);
    
    // Trouver par locataire
    Page<Paiement> findByLocataire(User locataire, Pageable pageable);
    List<Paiement> findByLocataire(User locataire);
    
    // Trouver par propriétaire
    Page<Paiement> findByProprietaire(User proprietaire, Pageable pageable);
    List<Paiement> findByProprietaire(User proprietaire);
    
    // Trouver par statut
    Page<Paiement> findByStatut(Enums.StatutPaiement statut, Pageable pageable);
    List<Paiement> findByStatut(Enums.StatutPaiement statut);
    
    // Trouver par date d'échéance
    Page<Paiement> findByDateEcheance(LocalDate dateEcheance, Pageable pageable);
    List<Paiement> findByDateEcheance(LocalDate dateEcheance);
    
    // Trouver par date d'échéance avant une certaine date et statut
    Page<Paiement> findByDateEcheanceBeforeAndStatut(LocalDate date, Enums.StatutPaiement statut, Pageable pageable);
    List<Paiement> findByDateEcheanceBeforeAndStatut(LocalDate date, Enums.StatutPaiement statut);
    
    // Trouver par date d'échéance après une certaine date et statut
    List<Paiement> findByDateEcheanceAfterAndStatut(LocalDate date, Enums.StatutPaiement statut);
    
    // Trouver par contrat et date d'échéance après une certaine date et statut
    List<Paiement> findByContratAndDateEcheanceAfterAndStatut(
            ContratLocation contrat, LocalDate date, Enums.StatutPaiement statut);
    
    // Trouver par contrat et statut
    List<Paiement> findByContratAndStatut(ContratLocation contrat, Enums.StatutPaiement statut);
    
    // Trouver par locataire et statut
    Page<Paiement> findByLocataireAndStatut(User locataire, Enums.StatutPaiement statut, Pageable pageable);
    List<Paiement> findByLocataireAndStatut(User locataire, Enums.StatutPaiement statut);
    
    // Trouver par propriétaire et statut
    Page<Paiement> findByProprietaireAndStatut(User proprietaire, Enums.StatutPaiement statut, Pageable pageable);
    List<Paiement> findByProprietaireAndStatut(User proprietaire, Enums.StatutPaiement statut);
    
    // Trouver par date d'échéance entre deux dates
    Page<Paiement> findByDateEcheanceBetween(LocalDate start, LocalDate end, Pageable pageable);
    List<Paiement> findByDateEcheanceBetween(LocalDate start, LocalDate end);
    
    // Trouver par propriétaire et date d'échéance entre deux dates
    Page<Paiement> findByProprietaireAndDateEcheanceBetween(
            User proprietaire, LocalDate start, LocalDate end, Pageable pageable);
    List<Paiement> findByProprietaireAndDateEcheanceBetween(
            User proprietaire, LocalDate start, LocalDate end);
    
    // Trouver par locataire et date d'échéance entre deux dates
    Page<Paiement> findByLocataireAndDateEcheanceBetween(
            User locataire, LocalDate start, LocalDate end, Pageable pageable);
    List<Paiement> findByLocataireAndDateEcheanceBetween(
            User locataire, LocalDate start, LocalDate end);
    
    // Trouver les paiements en attente pour aujourd'hui
    List<Paiement> findByDateEcheanceAndStatut(LocalDate dateEcheance, Enums.StatutPaiement statut);
    
    // Rechercher des paiements
    @Query("SELECT p FROM Paiement p WHERE " +
           "LOWER(p.reference) LIKE LOWER(CONCAT('%', :keyword, '%')) OR " +
           "LOWER(p.notes) LIKE LOWER(CONCAT('%', :keyword, '%'))")
    Page<Paiement> search(@Param("keyword") String keyword, Pageable pageable);
    
    // Compter par statut
    long countByStatut(Enums.StatutPaiement statut);
    
    // Compter par locataire
    long countByLocataire(User locataire);
    
    // Compter par propriétaire
    long countByProprietaire(User proprietaire);
    
    // Compter par locataire et statut
    long countByLocataireAndStatut(User locataire, Enums.StatutPaiement statut);
    
    // Compter par propriétaire et statut
    long countByProprietaireAndStatut(User proprietaire, Enums.StatutPaiement statut);
    
    // Compter par date d'échéance entre deux dates
    long countByDateEcheanceBetween(LocalDate start, LocalDate end);
    
    // Compter par propriétaire et date d'échéance entre deux dates
    long countByProprietaireAndDateEcheanceBetween(User proprietaire, LocalDate start, LocalDate end);
    
    // Compter par locataire et date d'échéance entre deux dates
    long countByLocataireAndDateEcheanceBetween(User locataire, LocalDate start, LocalDate end);
    
    // Calculer le montant total par statut et période
    @Query("SELECT SUM(p.montant) FROM Paiement p WHERE " +
           "p.statut = :statut AND " +
           "p.dateEcheance BETWEEN :startDate AND :endDate")
    Double calculateTotalAmountByStatutAndPeriod(
            @Param("statut") Enums.StatutPaiement statut,
            @Param("startDate") LocalDate startDate,
            @Param("endDate") LocalDate endDate);
    
    // Calculer le montant total par propriétaire, statut et période
    @Query("SELECT SUM(p.montant) FROM Paiement p WHERE " +
           "p.proprietaire = :proprietaire AND " +
           "p.statut = :statut AND " +
           "p.dateEcheance BETWEEN :startDate AND :endDate")
    Double calculateTotalAmountByProprietaireAndStatutAndPeriod(
            @Param("proprietaire") User proprietaire,
            @Param("statut") Enums.StatutPaiement statut,
            @Param("startDate") LocalDate startDate,
            @Param("endDate") LocalDate endDate);
    
    // Calculer le montant total par locataire, statut et période
    @Query("SELECT SUM(p.montant) FROM Paiement p WHERE " +
           "p.locataire = :locataire AND " +
           "p.statut = :statut AND " +
           "p.dateEcheance BETWEEN :startDate AND :endDate")
    Double calculateTotalAmountByLocataireAndStatutAndPeriod(
            @Param("locataire") User locataire,
            @Param("statut") Enums.StatutPaiement statut,
            @Param("startDate") LocalDate startDate,
            @Param("endDate") LocalDate endDate);
    
    // Calculer le montant total en retard
    @Query("SELECT SUM(p.montant) FROM Paiement p WHERE " +
           "p.dateEcheance < :date AND " +
           "p.statut IN ('EN_ATTENTE', 'EN_RETARD')")
    Double calculateTotalAmountOverdue(@Param("date") LocalDate date);
    
    // Calculer le montant total en retard par propriétaire
    @Query("SELECT SUM(p.montant) FROM Paiement p WHERE " +
           "p.proprietaire = :proprietaire AND " +
           "p.dateEcheance < :date AND " +
           "p.statut IN ('EN_ATTENTE', 'EN_RETARD')")
    Double calculateTotalAmountOverdueByProprietaire(
            @Param("proprietaire") User proprietaire,
            @Param("date") LocalDate date);
    
    // Calculer le montant total en retard par locataire
    @Query("SELECT SUM(p.montant) FROM Paiement p WHERE " +
           "p.locataire = :locataire AND " +
           "p.dateEcheance < :date AND " +
           "p.statut IN ('EN_ATTENTE', 'EN_RETARD')")
    Double calculateTotalAmountOverdueByLocataire(
            @Param("locataire") User locataire,
            @Param("date") LocalDate date);
    
    // Trouver le dernier paiement pour un contrat
    @Query("SELECT p FROM Paiement p WHERE p.contrat = :contrat ORDER BY p.dateEcheance DESC")
    Page<Paiement> findLastPaymentByContrat(@Param("contrat") ContratLocation contrat, Pageable pageable);
}
