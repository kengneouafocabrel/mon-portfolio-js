package controller;

import com.fasterxml.jackson.databind.ObjectMapper;
import com.immobilier.model.dto.*;
import com.immobilier.service.AuthService;
import com.immobilier.service.UserService;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.autoconfigure.web.servlet.WebMvcTest;
import org.springframework.boot.test.mock.mockito.MockBean;
import org.springframework.http.MediaType;
import org.springframework.test.web.servlet.MockMvc;

import java.time.LocalDateTime;

import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.when;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.*;

@WebMvcTest(AuthController.class)
class AuthControllerTest {
    
    @Autowired
    private MockMvc mockMvc;
    
    @Autowired
    private ObjectMapper objectMapper;
    
    @MockBean
    private AuthService authService;
    
    @MockBean
    private UserService userService;
    
    @Test
    void testRequestOtp_Success() throws Exception {
        // Arrange
        OtpRequest request = new OtpRequest();
        request.setPhone("+33612345678");
        
        OtpResponse response = new OtpResponse(true, "Code envoyé", "otp-id", 
                LocalDateTime.now().plusMinutes(10));
        
        when(authService.requestOtp(any(String.class))).thenReturn(response);
        
        // Act & Assert
        mockMvc.perform(post("/api/auth/request-otp")
                .contentType(MediaType.APPLICATION_JSON)
                .content(objectMapper.writeValueAsString(request)))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.success").value(true))
                .andExpect(jsonPath("$.message").value("Code OTP envoyé"))
                .andExpect(jsonPath("$.data.success").value(true));
    }
    
    @Test
    void testVerifyOtp_Success() throws Exception {
        // Arrange
        AuthRequest request = new AuthRequest();
        request.setPhone("+33612345678");
        request.setOtp("123456");
        request.setOtpId("otp-id-123");
        
        AuthResponse.UserDto userDto = AuthResponse.UserDto.builder()
                .id("user-123")
                .firstName("Test")
                .lastName("User")
                .phone("+33612345678")
                .role(com.immobilier.model.Enums.Role.ROLE_LOCATAIRE)
                .isVerified(true)
                .createdAt(LocalDateTime.now())
                .build();
        
        AuthResponse authResponse = AuthResponse.builder()
                .token("jwt-token")
                .refreshToken("refresh-token")
                .user(userDto)
                .build();
        
        when(authService.verifyOtp(any(AuthRequest.class))).thenReturn(authResponse);
        
        // Act & Assert
        mockMvc.perform(post("/api/auth/verify-otp")
                .contentType(MediaType.APPLICATION_JSON)
                .content(objectMapper.writeValueAsString(request)))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.success").value(true))
                .andExpect(jsonPath("$.message").value("Authentification réussie"))
                .andExpect(jsonPath("$.data.token").value("jwt-token"))
                .andExpect(jsonPath("$.data.user.phone").value("+33612345678"));
    }
    
    @Test
    void testRegister_Success() throws Exception {
        // Arrange
        RegisterRequest request = new RegisterRequest();
        request.setFirstName("John");
        request.setLastName("Doe");
        request.setPhone("+33612345678");
        request.setEmail("john.doe@example.com");
        request.setPassword("Password123!");
        request.setRole("ROLE_LOCATAIRE");
        
        AuthResponse.UserDto userDto = AuthResponse.UserDto.builder()
                .id("user-123")
                .firstName("John")
                .lastName("Doe")
                .phone("+33612345678")
                .email("john.doe@example.com")
                .role(com.immobilier.model.Enums.Role.ROLE_LOCATAIRE)
                .isVerified(false)
                .createdAt(LocalDateTime.now())
                .build();
        
        when(userService.register(any(RegisterRequest.class))).thenReturn(userDto);
        
        // Act & Assert
        mockMvc.perform(post("/api/auth/register")
                .contentType(MediaType.APPLICATION_JSON)
                .content(objectMapper.writeValueAsString(request)))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.success").value(true))
                .andExpect(jsonPath("$.message").value("Utilisateur enregistré"))
                .andExpect(jsonPath("$.data.firstName").value("John"))
                .andExpect(jsonPath("$.data.lastName").value("Doe"));
    }
    
    @Test
    void testRefreshToken_Success() throws Exception {
        // Arrange
        RefreshTokenRequest request = new RefreshTokenRequest();
        request.setRefreshToken("refresh-token");
        
        AuthResponse.UserDto userDto = AuthResponse.UserDto.builder()
                .id("user-123")
                .firstName("Test")
                .lastName("User")
                .phone("+33612345678")
                .role(com.immobilier.model.Enums.Role.ROLE_LOCATAIRE)
                .isVerified(true)
                .createdAt(LocalDateTime.now())
                .build();
        
        AuthResponse authResponse = AuthResponse.builder()
                .token("new-jwt-token")
                .refreshToken("new-refresh-token")
                .user(userDto)
                .build();
        
        when(authService.refreshToken(any(String.class))).thenReturn(authResponse);
        
        // Act & Assert
        mockMvc.perform(post("/api/auth/refresh-token")
                .contentType(MediaType.APPLICATION_JSON)
                .content(objectMapper.writeValueAsString(request)))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.success").value(true))
                .andExpect(jsonPath("$.message").value("Token rafraîchi"))
                .andExpect(jsonPath("$.data.token").value("new-jwt-token"));
    }
    
    @Test
    void testLogout_Success() throws Exception {
        // Act & Assert
        mockMvc.perform(post("/api/auth/logout"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.success").value(true))
                .andExpect(jsonPath("$.message").value("Déconnexion réussie"));
    }
}
