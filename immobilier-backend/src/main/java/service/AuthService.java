package service;

import com.immobilier.model.User;
import com.immobilier.model.dto.AuthRequest;
import com.immobilier.model.dto.AuthResponse;
import com.immobilier.model.dto.OtpResponse;
import com.immobilier.repository.UserRepository;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.security.authentication.AuthenticationManager;
import org.springframework.security.authentication.UsernamePasswordAuthenticationToken;
import org.springframework.security.core.Authentication;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDateTime;
import java.util.Optional;
import java.util.Random;

@Service
@RequiredArgsConstructor
@Slf4j
public class AuthService {
    
    private final UserRepository userRepository;
    private final PasswordEncoder passwordEncoder;
    private final AuthenticationManager authenticationManager;
    private final JwtTokenProvider jwtTokenProvider;
    private final SmsService smsService;
    
    @Value("${app.otp.expiration-minutes}")
    private int otpExpirationMinutes;
    
    @Value("${app.otp.length}")
    private int otpLength;
    
    /**
     * Demander un code OTP pour l'authentification
     */
    @Transactional
    public OtpResponse requestOtp(String phone) {
        // Vérifier si l'utilisateur existe
        Optional<User> userOptional = userRepository.findByPhone(phone);
        User user;
        
        if (userOptional.isPresent()) {
            // Utilisateur existant
            user = userOptional.get();
            
            // Vérifier si l'utilisateur est actif
            if (!user.isActive()) {
                return new OtpResponse(false, "Ce compte a été désactivé", null, null);
            }
        } else {
            // Créer un nouvel utilisateur avec le rôle LOCATAIRE par défaut
            user = User.builder()
                    .phone(phone)
                    .firstName("Nouvel")
                    .lastName("Utilisateur")
                    .password(passwordEncoder.encode(generateRandomPassword()))
                    .role(com.immobilier.model.Enums.Role.ROLE_LOCATAIRE)
                    .isVerified(false)
                    .active(true)
                    .build();
            
            user = userRepository.save(user);
            log.info("Nouvel utilisateur créé avec le téléphone: {}", phone);
        }
        
        // Générer un code OTP
        String otp = generateOtp();
        String otpId = generateOtpId();
        
        // Sauvegarder le code OTP dans l'utilisateur
        user.setVerificationCode(otp);
        user.setVerificationCodeExpiresAt(LocalDateTime.now().plusMinutes(otpExpirationMinutes));
        userRepository.save(user);
        
        // Envoyer le code OTP par SMS
        boolean smsSent = smsService.sendOtp(phone, otp);
        
        if (!smsSent) {
            // Pour le développement, on peut loguer le code OTP
            log.info("Code OTP pour {}: {} (OTP ID: {})", phone, otp, otpId);
        }
        
        return new OtpResponse(true, "Code OTP envoyé avec succès", otpId, 
                              user.getVerificationCodeExpiresAt());
    }
    
    /**
     * Vérifier le code OTP et authentifier l'utilisateur
     */
    @Transactional
    public AuthResponse verifyOtp(AuthRequest authRequest) {
        String phone = authRequest.getPhone();
        String otp = authRequest.getOtp();
        
        // Rechercher l'utilisateur
        Optional<User> userOptional = userRepository.findByPhone(phone);
        
        if (userOptional.isEmpty()) {
            throw new RuntimeException("Utilisateur non trouvé");
        }
        
        User user = userOptional.get();
        
        // Vérifier si l'utilisateur est actif
        if (!user.isActive()) {
            throw new RuntimeException("Ce compte a été désactivé");
        }
        
        // Vérifier le code OTP
        if (!isValidOtp(user, otp)) {
            throw new RuntimeException("Code OTP invalide ou expiré");
        }
        
        // Effacer le code OTP après vérification
        user.setVerificationCode(null);
        user.setVerificationCodeExpiresAt(null);
        
        // Si c'est la première connexion, marquer comme vérifié
        if (!user.isVerified()) {
            user.setVerified(true);
        }
        
        userRepository.save(user);
        
        // Authentifier l'utilisateur
        Authentication authentication = authenticationManager.authenticate(
                new UsernamePasswordAuthenticationToken(phone, otp)
        );
        
        SecurityContextHolder.getContext().setAuthentication(authentication);
        
        // Générer les tokens JWT
        String jwt = jwtTokenProvider.generateToken(authentication);
        String refreshToken = jwtTokenProvider.generateRefreshToken(phone);
        
        // Construire la réponse
        AuthResponse.UserDto userDto = AuthResponse.UserDto.builder()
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
        
        return AuthResponse.builder()
                .token(jwt)
                .refreshToken(refreshToken)
                .user(userDto)
                .build();
    }
    
    /**
     * Rafraîchir le token JWT
     */
    public AuthResponse refreshToken(String refreshToken) {
        if (!jwtTokenProvider.validateToken(refreshToken)) {
            throw new RuntimeException("Token de rafraîchissement invalide");
        }
        
        String username = jwtTokenProvider.getUsernameFromToken(refreshToken);
        
        // Vérifier que l'utilisateur existe
        Optional<User> userOptional = userRepository.findByPhone(username);
        if (userOptional.isEmpty()) {
            throw new RuntimeException("Utilisateur non trouvé");
        }
        
        User user = userOptional.get();
        
        // Générer un nouveau token
        String newToken = jwtTokenProvider.generateTokenFromUsername(username);
        String newRefreshToken = jwtTokenProvider.generateRefreshToken(username);
        
        // Construire la réponse
        AuthResponse.UserDto userDto = AuthResponse.UserDto.builder()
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
        
        return AuthResponse.builder()
                .token(newToken)
                .refreshToken(newRefreshToken)
                .user(userDto)
                .build();
    }
    
    /**
     * Vérifier la validité d'un code OTP
     */
    private boolean isValidOtp(User user, String otp) {
        if (user.getVerificationCode() == null || 
            user.getVerificationCodeExpiresAt() == null) {
            return false;
        }
        
        // Vérifier l'expiration
        if (LocalDateTime.now().isAfter(user.getVerificationCodeExpiresAt())) {
            return false;
        }
        
        // Vérifier le code
        return user.getVerificationCode().equals(otp);
    }
    
    /**
     * Générer un code OTP aléatoire
     */
    private String generateOtp() {
        Random random = new Random();
        StringBuilder otp = new StringBuilder();
        
        for (int i = 0; i < otpLength; i++) {
            otp.append(random.nextInt(10));
        }
        
        return otp.toString();
    }
    
    /**
     * Générer un identifiant unique pour l'OTP
     */
    private String generateOtpId() {
        return java.util.UUID.randomUUID().toString();
    }
    
    /**
     * Générer un mot de passe aléatoire
     */
    private String generateRandomPassword() {
        String chars = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789";
        StringBuilder password = new StringBuilder();
        Random random = new Random();
        
        for (int i = 0; i < 12; i++) {
            password.append(chars.charAt(random.nextInt(chars.length())));
        }
        
        return password.toString();
    }
    
    /**
     * Déconnecter l'utilisateur
     */
    public void logout() {
        SecurityContextHolder.clearContext();
    }
    
    /**
     * Obtenir l'utilisateur courant
     */
    public User getCurrentUser() {
        Authentication authentication = SecurityContextHolder.getContext().getAuthentication();
        
        if (authentication == null || !authentication.isAuthenticated()) {
            throw new RuntimeException("Aucun utilisateur authentifié");
        }
        
        String username = authentication.getName();
        return userRepository.findByPhone(username)
                .orElseThrow(() -> new RuntimeException("Utilisateur non trouvé"));
    }
}