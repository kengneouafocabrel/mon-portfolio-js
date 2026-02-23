package controller;

import com.immobilier.model.dto.*;
import com.immobilier.service.AuthService;
import com.immobilier.service.UserService;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/auth")
@RequiredArgsConstructor
@Tag(name = "Authentification", description = "API d'authentification et gestion des utilisateurs")
public class AuthController {
    
    private final AuthService authService;
    private final UserService userService;
    
    @PostMapping("/request-otp")
    @Operation(summary = "Demander un code OTP")
    public ResponseEntity<ApiResponse<OtpResponse>> requestOtp(
            @Valid @RequestBody OtpRequest request) {
        
        OtpResponse response = authService.requestOtp(request.getPhone());
        return ResponseEntity.ok(ApiResponse.success("Code OTP envoyé", response));
    }
    
    @PostMapping("/verify-otp")
    @Operation(summary = "Vérifier le code OTP et authentifier")
    public ResponseEntity<ApiResponse<AuthResponse>> verifyOtp(
            @Valid @RequestBody AuthRequest request) {
        
        AuthResponse response = authService.verifyOtp(request);
        return ResponseEntity.ok(ApiResponse.success("Authentification réussie", response));
    }
    
    @PostMapping("/refresh-token")
    @Operation(summary = "Rafraîchir le token JWT")
    public ResponseEntity<ApiResponse<AuthResponse>> refreshToken(
            @RequestBody RefreshTokenRequest request) {
        
        AuthResponse response = authService.refreshToken(request.getRefreshToken());
        return ResponseEntity.ok(ApiResponse.success("Token rafraîchi", response));
    }
    
    @PostMapping("/register")
    @Operation(summary = "Enregistrer un nouvel utilisateur")
    public ResponseEntity<ApiResponse<AuthResponse.UserDto>> register(
            @Valid @RequestBody RegisterRequest request) {
        
        AuthResponse.UserDto userDto = userService.register(request);
        return ResponseEntity.ok(ApiResponse.success("Utilisateur enregistré", userDto));
    }
    
    @PostMapping("/logout")
    @Operation(summary = "Déconnecter l'utilisateur")
    public ResponseEntity<ApiResponse<Void>> logout() {
        authService.logout();
        return ResponseEntity.ok(ApiResponse.success("Déconnexion réussie", null));
    }
    
    @GetMapping("/me")
    @Operation(summary = "Obtenir les informations de l'utilisateur courant")
    public ResponseEntity<ApiResponse<AuthResponse.UserDto>> getCurrentUser() {
        var user = authService.getCurrentUser();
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
        
        return ResponseEntity.ok(ApiResponse.success("Utilisateur récupéré", userDto));
    }
}

@Data
@NoArgsConstructor
@AllArgsConstructor
class RefreshTokenRequest {
    private String refreshToken;
}
