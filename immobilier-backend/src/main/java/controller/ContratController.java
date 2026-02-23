package controller;

import com.immobilier.model.ContratLocation;
import com.immobilier.model.dto.ContratRenouvellementRequest;
import com.immobilier.model.dto.ContratRequest;
import com.immobilier.model.dto.ContratResiliationRequest;
import com.immobilier.service.ContratService;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/contrats")
@RequiredArgsConstructor
@Tag(name = "Contrats de Location", description = "API de gestion des contrats de location")
public class ContratController {
    
    private final ContratService contratService;
    
    @PostMapping
    @Operation(summary = "Créer un nouveau contrat de location")
    public ResponseEntity<ApiResponse<ContratLocation>> createContrat(
            @Valid @RequestBody ContratRequest request) {
        
        ContratLocation contrat = contratService.createContrat(request);
        return ResponseEntity.ok(ApiResponse.success("Contrat créé avec succès", contrat));
    }
    
    @GetMapping("/{id}")
    @Operation(summary = "Obtenir un contrat par son ID")
    public ResponseEntity<ApiResponse<ContratLocation>> getContratById(@PathVariable String id) {
        ContratLocation contrat = contratService.getContratById(id);
        return ResponseEntity.ok(ApiResponse.success("Contrat récupéré", contrat));
    }
    
    @GetMapping("/numero/{numeroContrat}")
    @Operation(summary = "Obtenir un contrat par son numéro")
    public ResponseEntity<ApiResponse<ContratLocation>> getContratByNumero(
            @PathVariable String numeroContrat) {
        
        ContratLocation contrat = contratService.getContratByNumero(numeroContrat);
        return ResponseEntity.ok(ApiResponse.success("Contrat récupéré", contrat));
    }
    
    @GetMapping
    @Operation(summary = "Lister tous les contrats")
    public ResponseEntity<ApiResponse<Page<ContratLocation>>> getAllContrats(Pageable pageable) {
        Page<ContratLocation> contrats = contratService.getAllContrats(pageable);
        return ResponseEntity.ok(ApiResponse.success("Contrats récupérés", contrats));
    }
    
    @GetMapping("/bien/{bienId}")
    @Operation(summary = "Lister les contrats d'un bien")
    public ResponseEntity<ApiResponse<Page<ContratLocation>>> getContratsByBien(
            @PathVariable String bienId, Pageable pageable) {
        
        Page<ContratLocation> contrats = contratService.getContratsByBien(bienId, pageable);
        return ResponseEntity.ok(ApiResponse.success("Contrats récupérés", contrats));
    }
    
    @GetMapping("/locataire/{locataireId}")
    @Operation(summary = "Lister les contrats d'un locataire")
    public ResponseEntity<ApiResponse<Page<ContratLocation>>> getContratsByLocataire(
            @PathVariable String locataireId, Pageable pageable) {
        
        Page<ContratLocation> contrats = contratService.getContratsByLocataire(locataireId, pageable);
        return ResponseEntity.ok(ApiResponse.success("Contrats récupérés", contrats));
    }
    
    @GetMapping("/actifs")
    @Operation(summary = "Lister les contrats actifs")
    public ResponseEntity<ApiResponse<Page<ContratLocation>>> getContratsActifs(Pageable pageable) {
        Page<ContratLocation> contrats = contratService.getContratsActifs(pageable);
        return ResponseEntity.ok(ApiResponse.success("Contrats actifs récupérés", contrats));
    }
    
    @GetMapping("/expirant")
    @Operation(summary = "Lister les contrats expirant bientôt")
    public ResponseEntity<ApiResponse<Object>> getContratsExpirantBientot(
            @RequestParam(defaultValue = "30") int jours) {
        
        var contrats = contratService.getContratsExpirantBientot(jours);
        return ResponseEntity.ok(ApiResponse.success("Contrats expirant récupérés", contrats));
    }
    
    @PostMapping("/{id}/renouveler")
    @Operation(summary = "Renouveler un contrat")
    public ResponseEntity<ApiResponse<ContratLocation>> renouvelerContrat(
            @PathVariable String id,
            @Valid @RequestBody ContratRenouvellementRequest request) {
        
        ContratLocation contrat = contratService.renouvelerContrat(id, request);
        return ResponseEntity.ok(ApiResponse.success("Contrat renouvelé", contrat));
    }
    
    @PostMapping("/{id}/resilier")
    @Operation(summary = "Résilier un contrat")
    public ResponseEntity<ApiResponse<ContratLocation>> resilierContrat(
            @PathVariable String id,
            @Valid @RequestBody ContratResiliationRequest request) {
        
        ContratLocation contrat = contratService.resilierContrat(id, request);
        return ResponseEntity.ok(ApiResponse.success("Contrat résilié", contrat));
    }
    
    @GetMapping("/statistiques")
    @Operation(summary = "Obtenir les statistiques des contrats")
    public ResponseEntity<ApiResponse<Object>> getStatistiques() {
        Object statistiques = contratService.getStatistiques();
        return ResponseEntity.ok(ApiResponse.success("Statistiques récupérées", statistiques));
    }
}