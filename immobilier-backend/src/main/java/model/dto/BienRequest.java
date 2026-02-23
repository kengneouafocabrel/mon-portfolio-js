package model.dto;

import com.immobilier.model.Enums;
import jakarta.validation.constraints.*;
import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.time.LocalDateTime;
import java.util.Set;

@Data
@NoArgsConstructor
@AllArgsConstructor
public class BienRequest {
    
    @NotBlank(message = "La référence est obligatoire")
    private String reference;
    
    @NotNull(message = "Le type de bien est obligatoire")
    private Enums.TypeBien type;
    
    @NotBlank(message = "L'adresse est obligatoire")
    private String adresse;
    
    @NotBlank(message = "La ville est obligatoire")
    private String ville;
    
    @NotBlank(message = "Le code postal est obligatoire")
    private String codePostal;
    
    @NotBlank(message = "Le pays est obligatoire")
    private String pays;
    
    @DecimalMin(value = "0.0", inclusive = false, message = "La surface doit être positive")
    private Double surface;
    
    @Min(value = 0, message = "Le nombre de pièces doit être positif")
    private Integer nombrePieces;
    
    @Min(value = 0, message = "Le nombre de chambres doit être positif")
    private Integer nombreChambres;
    
    @Min(value = 0, message = "Le nombre de salles de bain doit être positif")
    private Integer nombreSallesDeBain;
    
    private String description;
    
    private Set<String> equipements;
    
    private Set<String> images;
    
    @NotNull(message = "Le statut du bien est obligatoire")
    private Enums.StatutBien statut;
    
    @NotNull(message = "Le loyer mensuel est obligatoire")
    @DecimalMin(value = "0.0", inclusive = false, message = "Le loyer doit être positif")
    private Double loyerMensuel;
    
    @DecimalMin(value = "0.0", message = "Les charges ne peuvent pas être négatives")
    private Double chargesMensuelles;
    
    @DecimalMin(value = "0.0", message = "Le dépôt de garantie ne peut pas être négatif")
    private Double depotGarantie;
    
    private LocalDateTime dateDisponibilite;
    
    private Double lat;
    
    private Double lng;
}

@Data
@NoArgsConstructor
@AllArgsConstructor
class BienUpdateRequest {
    
    private Enums.TypeBien type;
    private String adresse;
    private String ville;
    private String codePostal;
    private String pays;
    private Double surface;
    private Integer nombrePieces;
    private Integer nombreChambres;
    private Integer nombreSallesDeBain;
    private String description;
    private Set<String> equipements;
    private Set<String> images;
    private Enums.StatutBien statut;
    private Double loyerMensuel;
    private Double chargesMensuelles;
    private Double depotGarantie;
    private LocalDateTime dateDisponibilite;
    private Double lat;
    private Double lng;
}
