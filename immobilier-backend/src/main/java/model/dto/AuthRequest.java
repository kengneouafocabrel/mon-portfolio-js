package model.dto;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Pattern;
import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;

@Data
@NoArgsConstructor
@AllArgsConstructor
public class AuthRequest {
    
    @NotBlank(message = "Le numéro de téléphone est obligatoire")
    @Pattern(regexp = "^\\+?[1-9]\\d{1,14}$", 
             message = "Numéro de téléphone invalide")
    private String phone;
    
    @NotBlank(message = "Le code OTP est obligatoire")
    @Pattern(regexp = "^\\d{6}$", 
             message = "Le code OTP doit contenir 6 chiffres")
    private String otp;
    
    private String otpId;
}

@Data
@NoArgsConstructor
@AllArgsConstructor
class OtpRequest {
    
    @NotBlank(message = "Le numéro de téléphone est obligatoire")
    @Pattern(regexp = "^\\+?[1-9]\\d{1,14}$", 
             message = "Numéro de téléphone invalide")
    private String phone;
}

@Data
@NoArgsConstructor
@AllArgsConstructor
class RegisterRequest {
    
    @NotBlank(message = "Le prénom est obligatoire")
    private String firstName;
    
    @NotBlank(message = "Le nom est obligatoire")
    private String lastName;
    
    @NotBlank(message = "Le numéro de téléphone est obligatoire")
    @Pattern(regexp = "^\\+?[1-9]\\d{1,14}$", 
             message = "Numéro de téléphone invalide")
    private String phone;
    
    private String email;
    
    @NotBlank(message = "Le mot de passe est obligatoire")
    private String password;
    
    private String role;
}