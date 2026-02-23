package controller;

import com.immobilier.model.Paiement;
import com.immobilier.model.dto.PaiementRequest;
import com.immobilier.model.dto.PaiementStatistiquesRequest;
import com.immobilier.model.dto.PaiementValidationRequest;
import com.immobilier.service.PaiementService;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/paiements")
@RequiredArgsConstructor
@Tag(name = "Paiements", description = "API de gestion des paiements de loyer")
public class PaiementController {
    
    private final PaiementService paiementService;
    
    @PostMapping
    @Operation(summary = "Créer un nouveau paiement")
    public ResponseEntity<ApiResponse<Paiement>> createPaiement(
            @Valid @RequestBody PaiementRequest request) {
        
        Paiement paiement = paiementService.createPaiement(request);
        return ResponseEntity.ok(ApiResponse.success("Paiement créé avec succès", paiement));
    }
    
    @GetMapping("/{id}")
    @Operation(summary = "Obtenir un paiement par son ID")
    public ResponseEntity<ApiResponse<Paiement>> getPaiementById(@PathVariable String id) {
        Paiement paiement = paiementService.getPaiementById(id);
        return ResponseEntity.ok(ApiResponse.success("Paiement récupéré", paiement));
    }
    
    @GetMapping("/reference/{reference}")
    @Operation(summary = "Obtenir un paiement par sa référence")
    public ResponseEntity<ApiResponse<Paiement>> getPaiementByReference(
            @PathVariable String reference) {
        
        Paiement paiement = paiementService.getPaiementByReference(reference);
        return ResponseEntity.ok(ApiResponse.success("Paiement récupéré", paiement));
    }
    
    @GetMapping
    @Operation(summary = "Lister tous les paiements")
    public ResponseEntity<ApiResponse<Page<Paiement>>> getAllPaiements(Pageable pageable) {
        Page<Paiement> paiements = paiementService.getAllPaiements(pageable);
        return ResponseEntity.ok(ApiResponse.success("Paiements récupérés", paiements));
    }
    
    @GetMapping("/contrat/{contratId}")
    @Operation(summary = "Lister les paiements d'un contrat")
    public ResponseEntity<ApiResponse<Page<Paiement>>> getPaiementsByContrat(
            @PathVariable String contratId, Pageable pageable) {
        
        Page<Paiement> paiements = paiementService.getPaiementsByContrat(contratId, pageable);
        return ResponseEntity.ok(ApiResponse.success("Paiements récupérés", paiements));
    }
    
    @GetMapping("/locataire/{locataireId}")
    @Operation(summary = "Lister les paiements d'un locataire")
    public ResponseEntity<ApiResponse<Page<Paiement>>> getPaiementsByLocataire(
            @PathVariable String locataireId, Pageable pageable) {
        
        Page<Paiement> paiements = paiementService.getPaiementsByLocataire(locataireId, pageable);
        return ResponseEntity.ok(ApiResponse.success("Paiements récupérés", paiements));
    }
    
    @GetMapping("/retard")
    @Operation(summary = "Lister les paiements en retard")
    public ResponseEntity<ApiResponse<Page<Paiement>>> getPaiementsEnRetard(Pageable pageable) {
        Page<Paiement> paiements = paiementService.getPaiementsEnRetard(pageable);
        return ResponseEntity.ok(ApiResponse.success("Paiements en retard récupérés", paiements));
    }
    
    @GetMapping("/periode")
    @Operation(summary = "Lister les paiements par période")
    public ResponseEntity<ApiResponse<Page<Paiement>>> getPaiementsByPeriode(
            @RequestParam String dateDebut,
            @RequestParam String dateFin,
            Pageable pageable) {
        
        var debut = java.time.LocalDate.parse(dateDebut);
        var fin = java.time.LocalDate.parse(dateFin);
        
        Page<Paiement> paiements = paiementService.getPaiementsByPeriode(debut, fin, pageable);
        return ResponseEntity.ok(ApiResponse.success("Paiements récupérés", paiements));
    }
    
    @PostMapping("/{id}/valider")
    @Operation(summary = "Valider un paiement (marquer comme payé)")
    public ResponseEntity<ApiResponse<Paiement>> validerPaiement(
            @PathVariable String id,
            @Valid @RequestBody PaiementValidationRequest request) {
        
        Paiement paiement = paiementService.validerPaiement(id, request);
        return ResponseEntity.ok(ApiResponse.success("Paiement validé", paiement));
    }
    
    @PostMapping("/{id}/annuler")
    @Operation(summary = "Annuler un paiement")
    public ResponseEntity<ApiResponse<Paiement>> annulerPaiement(
            @PathVariable String id,
            @RequestParam String raison) {
        
        Paiement paiement = paiementService.annulerPaiement(id, raison);
        return ResponseEntity.ok(ApiResponse.success("Paiement annulé", paiement));
    }
    
    @PostMapping("/statistiques")
    @Operation(summary = "Obtenir les statistiques des paiements")
    public ResponseEntity<ApiResponse<Object>> getStatistiques(
            @Valid @RequestBody PaiementStatistiquesRequest request) {
        
        Object statistiques = paiementService.getStatistiques(request);
        return ResponseEntity.ok(ApiResponse.success("Statistiques récupérées", statistiques));
    }
}