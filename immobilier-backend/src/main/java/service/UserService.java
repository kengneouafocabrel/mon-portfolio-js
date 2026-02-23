package service;

import com.immobilier.model.Enums;
import com.immobilier.model.User;
import com.immobilier.model.dto.AuthResponse;
import com.immobilier.model.dto.RegisterRequest;
import com.immobilier.repository.UserRepository;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDateTime;
import java.util.List;
import java.util.Optional;
import java.util.UUID;

@Service
@RequiredArgsConstructor
@Slf4j
public class UserService {
    
    private final UserRepository userRepository;
    private final PasswordEncoder passwordEncoder;
    private final JwtTokenProvider jwtTokenProvider;
    
    /**
     * Enregistrer un nouvel utilisateur
     */
    @Transactional
    public AuthResponse.UserDto register(RegisterRequest request) {
        // Vérifier si le téléphone existe déjà
        if (userRepository.existsByPhone(request.getPhone())) {
            throw new RuntimeException("Ce numéro de téléphone est déjà utilisé");
        }
        
        // Vérifier si l'email existe déjà (si fourni)
        if (request.getEmail() != null && !request.getEmail().isEmpty() &&
            userRepository.existsByEmail(request.getEmail())) {
            throw new RuntimeException("Cet email est déjà utilisé");
        }
        
        // Déterminer le rôle
        Enums.Role role = Enums.Role.ROLE_LOCATAIRE; // Par défaut
        if (request.getRole() != null && !request.getRole().isEmpty()) {
            try {
                role = Enums.Role.valueOf(request.getRole());
            } catch (IllegalArgumentException e) {
                log.warn("Rôle invalide fourni: {}, utilisation du rôle par défaut", request.getRole());
            }
        }
        
        // Créer l'utilisateur
        User user = User.builder()
                .firstName(request.getFirstName())
                .lastName(request.getLastName())
                .phone(request.getPhone())
                .email(request.getEmail())
                .password(passwordEncoder.encode(request.getPassword()))
                .role(role)
                .isVerified(false)
                .active(true)
                .createdAt(LocalDateTime.now())
                .build();
        
        user = userRepository.save(user);
        log.info("Nouvel utilisateur enregistré: {} {}", user.getFirstName(), user.getLastName());
        
        return convertToDto(user);
    }
    
    /**
     * Mettre à jour le profil utilisateur
     */
    @Transactional
    public AuthResponse.UserDto updateProfile(String userId, User updatedUser) {
        User user = userRepository.findById(userId)
                .orElseThrow(() -> new RuntimeException("Utilisateur non trouvé"));
        
        // Mettre à jour les champs autorisés
        if (updatedUser.getFirstName() != null) {
            user.setFirstName(updatedUser.getFirstName());
        }
        
        if (updatedUser.getLastName() != null) {
            user.setLastName(updatedUser.getLastName());
        }
        
        if (updatedUser.getEmail() != null) {
            // Vérifier que l'email n'est pas déjà utilisé par un autre utilisateur
            Optional<User> existingUser = userRepository.findByEmail(updatedUser.getEmail());
            if (existingUser.isPresent() && !existingUser.get().getId().equals(userId)) {
                throw new RuntimeException("Cet email est déjà utilisé");
            }
            user.setEmail(updatedUser.getEmail());
        }
        
        if (updatedUser.getProfileImage() != null) {
            user.setProfileImage(updatedUser.getProfileImage());
        }
        
        if (updatedUser.getAddress() != null) {
            user.setAddress(updatedUser.getAddress());
        }
        
        if (updatedUser.getCity() != null) {
            user.setCity(updatedUser.getCity());
        }
        
        if (updatedUser.getPostalCode() != null) {
            user.setPostalCode(updatedUser.getPostalCode());
        }
        
        if (updatedUser.getCountry() != null) {
            user.setCountry(updatedUser.getCountry());
        }
        
        if (updatedUser.getCin() != null) {
            user.setCin(updatedUser.getCin());
        }
        
        user = userRepository.save(user);
        log.info("Profil utilisateur mis à jour: {}", user.getId());
        
        return convertToDto(user);
    }
    
    /**
     * Changer le mot de passe
     */
    @Transactional
    public void changePassword(String userId, String currentPassword, String newPassword) {
        User user = userRepository.findById(userId)
                .orElseThrow(() -> new RuntimeException("Utilisateur non trouvé"));
        
        // Vérifier l'ancien mot de passe
        if (!passwordEncoder.matches(currentPassword, user.getPassword())) {
            throw new RuntimeException("Mot de passe actuel incorrect");
        }
        
        // Mettre à jour avec le nouveau mot de passe
        user.setPassword(passwordEncoder.encode(newPassword));
        userRepository.save(user);
        
        log.info("Mot de passe changé pour l'utilisateur: {}", user.getId());
    }
    
    /**
     * Demander une réinitialisation de mot de passe
     */
    @Transactional
    public void requestPasswordReset(String email) {
        Optional<User> userOptional = userRepository.findByEmail(email);
        
        if (userOptional.isEmpty()) {
            throw new RuntimeException("Aucun utilisateur trouvé avec cet email");
        }
        
        User user = userOptional.get();
        
        // Générer un token de réinitialisation
        String resetToken = UUID.randomUUID().toString();
        
        user.setResetPasswordToken(resetToken);
        user.setResetPasswordExpiresAt(LocalDateTime.now().plusHours(24));
        
        userRepository.save(user);
        
        // TODO: Envoyer un email avec le lien de réinitialisation
        log.info("Token de réinitialisation généré pour l'utilisateur: {}", user.getId());
    }
    
    /**
     * Réinitialiser le mot de passe avec un token
     */
    @Transactional
    public void resetPassword(String token, String newPassword) {
        Optional<User> userOptional = userRepository.findByResetPasswordToken(token);
        
        if (userOptional.isEmpty()) {
            throw new RuntimeException("Token de réinitialisation invalide");
        }
        
        User user = userOptional.get();
        
        // Vérifier l'expiration du token
        if (user.getResetPasswordExpiresAt() == null ||
            LocalDateTime.now().isAfter(user.getResetPasswordExpiresAt())) {
            throw new RuntimeException("Token de réinitialisation expiré");
        }
        
        // Mettre à jour le mot de passe
        user.setPassword(passwordEncoder.encode(newPassword));
        user.setResetPasswordToken(null);
        user.setResetPasswordExpiresAt(null);
        
        userRepository.save(user);
        
        log.info("Mot de passe réinitialisé pour l'utilisateur: {}", user.getId());
    }
    
    /**
     * Obtenir un utilisateur par ID
     */
    public AuthResponse.UserDto getUserById(String userId) {
        User user = userRepository.findById(userId)
                .orElseThrow(() -> new RuntimeException("Utilisateur non trouvé"));
        
        return convertToDto(user);
    }
    
    /**
     * Obtenir un utilisateur par téléphone
     */
    public AuthResponse.UserDto getUserByPhone(String phone) {
        User user = userRepository.findByPhone(phone)
                .orElseThrow(() -> new RuntimeException("Utilisateur non trouvé"));
        
        return convertToDto(user);
    }
    
    /**
     * Lister tous les utilisateurs (pour admin)
     */
    public List<AuthResponse.UserDto> getAllUsers() {
        return userRepository.findAll().stream()
                .map(this::convertToDto)
                .toList();
    }
    
    /**
     * Lister les utilisateurs par rôle
     */
    public List<AuthResponse.UserDto> getUsersByRole(Enums.Role role) {
        return userRepository.findByRole(role).stream()
                .map(this::convertToDto)
                .toList();
    }
    
    /**
     * Mettre à jour le rôle d'un utilisateur
     */
    @Transactional
    public AuthResponse.UserDto updateUserRole(String userId, Enums.Role newRole) {
        User user = userRepository.findById(userId)
                .orElseThrow(() -> new RuntimeException("Utilisateur non trouvé"));
        
        user.setRole(newRole);
        user = userRepository.save(user);
        
        log.info("Rôle mis à jour pour l'utilisateur {}: {}", user.getId(), newRole);
        
        return convertToDto(user);
    }
    
    /**
     * Désactiver un utilisateur
     */
    @Transactional
    public void deactivateUser(String userId) {
        User user = userRepository.findById(userId)
                .orElseThrow(() -> new RuntimeException("Utilisateur non trouvé"));
        
        user.setActive(false);
        userRepository.save(user);
        
        log.info("Utilisateur désactivé: {}", userId);
    }
    
    /**
     * Activer un utilisateur
     */
    @Transactional
    public void activateUser(String userId) {
        User user = userRepository.findById(userId)
                .orElseThrow(() -> new RuntimeException("Utilisateur non trouvé"));
        
        user.setActive(true);
        userRepository.save(user);
        
        log.info("Utilisateur activé: {}", userId);
    }
    
    /**
     * Supprimer un utilisateur (soft delete)
     */
    @Transactional
    public void deleteUser(String userId) {
        User user = userRepository.findById(userId)
                .orElseThrow(() -> new RuntimeException("Utilisateur non trouvé"));
        
        // Soft delete - marquer comme inactif
        user.setActive(false);
        userRepository.save(user);
        
        log.info("Utilisateur supprimé (soft delete): {}", userId);
    }
    
    /**
     * Convertir un User en UserDto
     */
    private AuthResponse.UserDto convertToDto(User user) {
        return AuthResponse.UserDto.builder()
                .id(user.getId())
                .firstName(user.getFirstName())
                .lastName(user.getLastName())
                .phone(user.getPhone())
                .email(user.getEmail())
                .role(user.getRole())
                .profileImage(user.getProfileImage())
                .isVerified(user.isVerified())
                .createdAt(user.getCreatedAt())
                .build();
    }
}