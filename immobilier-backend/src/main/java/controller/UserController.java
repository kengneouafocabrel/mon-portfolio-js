package controller;

import com.immobilier.model.Enums;
import com.immobilier.model.dto.AuthResponse;
import com.immobilier.model.dto.RegisterRequest;
import com.immobilier.service.UserService;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/users")
@RequiredArgsConstructor
@Tag(name = "Utilisateurs", description = "API de gestion des utilisateurs")
public class UserController {
    
    private final UserService userService;
    
    @GetMapping("/{id}")
    @Operation(summary = "Obtenir un utilisateur par son ID")
    public ResponseEntity<ApiResponse<AuthResponse.UserDto>> getUserById(@PathVariable String id) {
        AuthResponse.UserDto user = userService.getUserById(id);
        return ResponseEntity.ok(ApiResponse.success("Utilisateur récupéré", user));
    }
    
    @GetMapping("/phone/{phone}")
    @Operation(summary = "Obtenir un utilisateur par son téléphone")
    public ResponseEntity<ApiResponse<AuthResponse.UserDto>> getUserByPhone(@PathVariable String phone) {
        AuthResponse.UserDto user = userService.getUserByPhone(phone);
        return ResponseEntity.ok(ApiResponse.success("Utilisateur récupéré", user));
    }
    
    @GetMapping
    @Operation(summary = "Lister tous les utilisateurs")
    public ResponseEntity<ApiResponse<List<AuthResponse.UserDto>>> getAllUsers() {
        List<AuthResponse.UserDto> users = userService.getAllUsers();
        return ResponseEntity.ok(ApiResponse.success("Utilisateurs récupérés", users));
    }
    
    @GetMapping("/role/{role}")
    @Operation(summary = "Lister les utilisateurs par rôle")
    public ResponseEntity<ApiResponse<List<AuthResponse.UserDto>>> getUsersByRole(@PathVariable Enums.Role role) {
        List<AuthResponse.UserDto> users = userService.getUsersByRole(role);
        return ResponseEntity.ok(ApiResponse.success("Utilisateurs récupérés", users));
    }
    
    @PutMapping("/{id}")
    @Operation(summary = "Mettre à jour le profil d'un utilisateur")
    public ResponseEntity<ApiResponse<AuthResponse.UserDto>> updateUser(
            @PathVariable String id,
            @Valid @RequestBody RegisterRequest request) {
        
        // Convertir RegisterRequest en User (simplifié)
        var user = new com.immobilier.model.User();
        user.setFirstName(request.getFirstName());
        user.setLastName(request.getLastName());
        user.setEmail(request.getEmail());
        
        AuthResponse.UserDto updatedUser = userService.updateProfile(id, user);
        return ResponseEntity.ok(ApiResponse.success("Profil mis à jour", updatedUser));
    }
    
    @PutMapping("/{id}/role")
    @Operation(summary = "Mettre à jour le rôle d'un utilisateur")
    public ResponseEntity<ApiResponse<AuthResponse.UserDto>> updateUserRole(
            @PathVariable String id,
            @RequestParam Enums.Role role) {
        
        AuthResponse.UserDto user = userService.updateUserRole(id, role);
        return ResponseEntity.ok(ApiResponse.success("Rôle mis à jour", user));
    }
    
    @PostMapping("/{id}/change-password")
    @Operation(summary = "Changer le mot de passe")
    public ResponseEntity<ApiResponse<Void>> changePassword(
            @PathVariable String id,
            @RequestParam String currentPassword,
            @RequestParam String newPassword) {
        
        userService.changePassword(id, currentPassword, newPassword);
        return ResponseEntity.ok(ApiResponse.success("Mot de passe changé", null));
    }
    
    @PostMapping("/request-password-reset")
    @Operation(summary = "Demander une réinitialisation de mot de passe")
    public ResponseEntity<ApiResponse<Void>> requestPasswordReset(@RequestParam String email) {
        userService.requestPasswordReset(email);
        return ResponseEntity.ok(ApiResponse.success("Demande de réinitialisation envoyée", null));
    }
    
    @PostMapping("/reset-password")
    @Operation(summary = "Réinitialiser le mot de passe")
    public ResponseEntity<ApiResponse<Void>> resetPassword(
            @RequestParam String token,
            @RequestParam String newPassword) {
        
        userService.resetPassword(token, newPassword);
        return ResponseEntity.ok(ApiResponse.success("Mot de passe réinitialisé", null));
    }
    
    @PostMapping("/{id}/deactivate")
    @Operation(summary = "Désactiver un utilisateur")
    public ResponseEntity<ApiResponse<Void>> deactivateUser(@PathVariable String id) {
        userService.deactivateUser(id);
        return ResponseEntity.ok(ApiResponse.success("Utilisateur désactivé", null));
    }
    
    @PostMapping("/{id}/activate")
    @Operation(summary = "Activer un utilisateur")
    public ResponseEntity<ApiResponse<Void>> activateUser(@PathVariable String id) {
        userService.activateUser(id);
        return ResponseEntity.ok(ApiResponse.success("Utilisateur activé", null));
    }
    
    @DeleteMapping("/{id}")
    @Operation(summary = "Supprimer un utilisateur")
    public ResponseEntity<ApiResponse<Void>> deleteUser(@PathVariable String id) {
        userService.deleteUser(id);
        return ResponseEntity.ok(ApiResponse.success("Utilisateur supprimé", null));
    }
}