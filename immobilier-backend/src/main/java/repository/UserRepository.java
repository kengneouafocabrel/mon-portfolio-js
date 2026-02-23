package repository;

import com.immobilier.model.Enums;
import com.immobilier.model.User;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;

@Repository
public interface UserRepository extends JpaRepository<User, String> {
    
    // Trouver un utilisateur par téléphone
    Optional<User> findByPhone(String phone);
    
    // Trouver un utilisateur par email
    Optional<User> findByEmail(String email);
    
    // Vérifier l'existence par téléphone
    boolean existsByPhone(String phone);
    
    // Vérifier l'existence par email
    boolean existsByEmail(String email);
    
    // Trouver par token de réinitialisation
    Optional<User> findByResetPasswordToken(String token);
    
    // Trouver par code de vérification
    Optional<User> findByVerificationCode(String verificationCode);
    
    // Trouver par rôle
    List<User> findByRole(Enums.Role role);
    
    // Trouver les utilisateurs actifs
    List<User> findByActiveTrue();
    
    // Trouver les utilisateurs vérifiés
    List<User> findByVerifiedTrue();
    
    // Rechercher des utilisateurs
    @Query("SELECT u FROM User u WHERE " +
           "LOWER(u.firstName) LIKE LOWER(CONCAT('%', :keyword, '%')) OR " +
           "LOWER(u.lastName) LIKE LOWER(CONCAT('%', :keyword, '%')) OR " +
           "LOWER(u.phone) LIKE LOWER(CONCAT('%', :keyword, '%')) OR " +
           "LOWER(u.email) LIKE LOWER(CONCAT('%', :keyword, '%'))")
    List<User> search(@Param("keyword") String keyword);
    
    // Compter par rôle
    long countByRole(Enums.Role role);
    
    // Compter les utilisateurs actifs
    long countByActiveTrue();
    
    // Compter les utilisateurs vérifiés
    long countByVerifiedTrue();
}