package repository;

import com.immobilier.model.BienImmobilier;
import com.immobilier.model.Enums;
import com.immobilier.model.User;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;

@Repository
public interface BienRepository extends JpaRepository<BienImmobilier, String> {
    
    // Trouver par référence
    Optional<BienImmobilier> findByReference(String reference);
    
    // Vérifier l'existence par référence
    boolean existsByReference(String reference);
    
    // Trouver par propriétaire
    Page<BienImmobilier> findByProprietaire(User proprietaire, Pageable pageable);
    List<BienImmobilier> findByProprietaire(User proprietaire);
    
    // Trouver par statut
    Page<BienImmobilier> findByStatut(Enums.StatutBien statut, Pageable pageable);
    List<BienImmobilier> findByStatut(Enums.StatutBien statut);
    
    // Trouver par ville
    Page<BienImmobilier> findByVille(String ville, Pageable pageable);
    List<BienImmobilier> findByVille(String ville);
    
    // Trouver par type
    Page<BienImmobilier> findByType(Enums.TypeBien type, Pageable pageable);
    List<BienImmobilier> findByType(Enums.TypeBien type);
    
    // Trouver par propriétaire et statut
    Page<BienImmobilier> findByProprietaireAndStatut(User proprietaire, Enums.StatutBien statut, Pageable pageable);
    List<BienImmobilier> findByProprietaireAndStatut(User proprietaire, Enums.StatutBien statut);
    
    // Recherche avancée
    @Query("SELECT b FROM BienImmobilier b WHERE " +
           "(:ville IS NULL OR LOWER(b.ville) LIKE LOWER(CONCAT('%', :ville, '%'))) AND " +
           "(:type IS NULL OR b.type = :type) AND " +
           "(:statut IS NULL OR b.statut = :statut) AND " +
           "(:minPrix IS NULL OR b.loyerMensuel >= :minPrix) AND " +
           "(:maxPrix IS NULL OR b.loyerMensuel <= :maxPrix) AND " +
           "(:minSurface IS NULL OR b.surface >= :minSurface) AND " +
           "(:maxSurface IS NULL OR b.surface <= :maxSurface)")
    Page<BienImmobilier> searchAdvanced(
            @Param("ville") String ville,
            @Param("type") Enums.TypeBien type,
            @Param("statut") Enums.StatutBien statut,
            @Param("minPrix") Double minPrix,
            @Param("maxPrix") Double maxPrix,
            @Param("minSurface") Double minSurface,
            @Param("maxSurface") Double maxSurface,
            Pageable pageable);
    
    // Recherche par mot-clé
    @Query("SELECT b FROM BienImmobilier b WHERE " +
           "LOWER(b.reference) LIKE LOWER(CONCAT('%', :keyword, '%')) OR " +
           "LOWER(b.adresse) LIKE LOWER(CONCAT('%', :keyword, '%')) OR " +
           "LOWER(b.ville) LIKE LOWER(CONCAT('%', :keyword, '%')) OR " +
           "LOWER(b.codePostal) LIKE LOWER(CONCAT('%', :keyword, '%')) OR " +
           "LOWER(b.description) LIKE LOWER(CONCAT('%', :keyword, '%'))")
    Page<BienImmobilier> search(@Param("keyword") String keyword, Pageable pageable);
    
    // Trouver les biens disponibles
    List<BienImmobilier> findByStatut(Enums.StatutBien.DISPONIBLE);
    
    // Compter par propriétaire
    long countByProprietaire(User proprietaire);
    
    // Compter par statut
    long countByStatut(Enums.StatutBien statut);
    
    // Compter par propriétaire et statut
    long countByProprietaireAndStatut(User proprietaire, Enums.StatutBien statut);
    
    // Calculer le revenu mensuel total
    @Query("SELECT SUM(b.loyerMensuel) FROM BienImmobilier b WHERE b.statut = 'OCCUPE'")
    Double calculateTotalMonthlyRevenue();
    
    // Calculer le revenu mensuel par propriétaire
    @Query("SELECT SUM(b.loyerMensuel) FROM BienImmobilier b WHERE b.proprietaire = :proprietaire AND b.statut = 'OCCUPE'")
    Double calculateMonthlyRevenueByProprietaire(@Param("proprietaire") User proprietaire);
    
    // Trouver les biens par localisation (rayon)
    @Query(value = "SELECT * FROM biens_immobiliers b WHERE " +
           "(:lat IS NULL OR :lng IS NULL OR " +
           "(6371 * acos(cos(radians(:lat)) * cos(radians(b.lat)) * " +
           "cos(radians(b.lng) - radians(:lng)) + sin(radians(:lat)) * " +
           "sin(radians(b.lat)))) <= :radius) AND " +
           "(:statut IS NULL OR b.statut = :statut)",
           nativeQuery = true)
    List<BienImmobilier> findByLocationWithinRadius(
            @Param("lat") Double lat,
            @Param("lng") Double lng,
            @Param("radius") Double radius,
            @Param("statut") String statut);
}
