package model.dto;

import com.immobilier.model.Enums;
import jakarta.validation.constraints.*;
import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.time.LocalDate;

@Data
@NoArgsConstructor
@AllArgsConstructor
public class ContratRequest {
    
    @NotBlank(message = "L'ID du bien est obligatoire")
    private String bienId;
    
    @NotBlank(message = "L'ID du locataire est obligatoire")
    private String locataireId;
    
    @NotNull(message = "La date de début est obligatoire")
    @FutureOrPresent(message = "La date de début doit être aujourd'hui ou dans le futur")
    private LocalDate dateDebut;
    
    @NotNull(message = "La date de fin est obligatoire")
    @Future(message = "La date de fin doit être dans le futur")
    private LocalDate dateFin;
    
    @NotNull(message = "Le loyer mensuel est obligatoire")
    @DecimalMin(value = "0.0", inclusive = false, message = "Le loyer doit être positif")
    private Double loyerMensuel;
    
    @DecimalMin(value = "0.0", message = "Les charges ne peuvent pas être négatives")
    private Double chargesMensuelles;
    
    @DecimalMin(value = "0.0", message = "Le dépôt de garantie ne peut pas être négatif")
    private Double depotGarantie;
    
    @Min(value = 1, message = "Le jour de paiement doit être entre 1 et 31")
    @Max(value = 31, message = "Le jour de paiement doit être entre 1 et 31")
    private Integer jourPaiement;
    
    @NotNull(message = "La méthode de paiement est obligatoire")
    private Enums.MethodePaiement methodePaiement;
    
    @NotNull(message = "La fréquence de paiement est obligatoire")
    private Enums.FrequencePaiement frequencePaiement;
    
    private String conditionsParticulieres;
}

@Data
@NoArgsConstructor
@AllArgsConstructor
class ContratRenouvellementRequest {
    
    @NotNull(message = "La nouvelle date de fin est obligatoire")
    @Future(message = "La date de fin doit être dans le futur")
    private LocalDate nouvelleDateFin;
    
    private Double nouveauLoyer;
}

@Data
@NoArgsConstructor
@AllArgsConstructor
class ContratResiliationRequest {
    
    @NotBlank(message = "La raison de la résiliation est obligatoire")
    private String raison;
    
    @NotNull(message = "La date de résiliation est obligatoire")
    @FutureOrPresent(message = "La date de résiliation doit être aujourd'hui ou dans le futur")
    private LocalDate dateResiliation;
}
