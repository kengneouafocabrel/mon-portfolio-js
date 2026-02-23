package controller;

import com.immobilier.model.BienImmobilier;
import com.immobilier.model.dto.BienRequest;
import com.immobilier.model.dto.BienUpdateRequest;
import com.immobilier.service.BienService;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/biens")
@RequiredArgsConstructor
@Tag(name = "Biens Immobiliers", description = "API de gestion des biens immobiliers")
public class BienController {
    
    private final BienService bienService;
    
    @PostMapping
    @Operation(summary = "Créer un nouveau bien immobilier")
    public ResponseEntity<ApiResponse<BienImmobilier>> createBien(
            @Valid @RequestBody BienRequest request) {
        
        BienImmobilier bien = bienService.createBien(request);
        return ResponseEntity.ok(ApiResponse.success("Bien créé avec succès", bien));
    }
    
    @GetMapping("/{id}")
    @Operation(summary = "Obtenir un bien par son ID")
    public ResponseEntity<ApiResponse<BienImmobilier>> getBienById(@PathVariable String id) {
        BienImmobilier bien = bienService.getBienById(id);
        return ResponseEntity.ok(ApiResponse.success("Bien récupéré", bien));
    }
    
    @GetMapping("/reference/{reference}")
    @Operation(summary = "Obtenir un bien par sa référence")
    public ResponseEntity<ApiResponse<BienImmobilier>> getBienByReference(
            @PathVariable String reference) {
        
        BienImmobilier bien = bienService.getBienByReference(reference);
        return ResponseEntity.ok(ApiResponse.success("Bien récupéré", bien));
    }
    
    @GetMapping
    @Operation(summary = "Lister tous les biens")
    public ResponseEntity<ApiResponse<Page<BienImmobilier>>> getAllBiens(Pageable pageable) {
        Page<BienImmobilier> biens = bienService.getAllBiens(pageable);
        return ResponseEntity.ok(ApiResponse.success("Biens récupérés", biens));
    }
    
    @GetMapping("/proprietaire/{proprietaireId}")
    @Operation(summary = "Lister les biens d'un propriétaire")
    public ResponseEntity<ApiResponse<Page<BienImmobilier>>> getBiensByProprietaire(
            @PathVariable String proprietaireId, Pageable pageable) {
        
        Page<BienImmobilier> biens = bienService.getBiensByProprietaire(proprietaireId, pageable);
        return ResponseEntity.ok(ApiResponse.success("Biens récupérés", biens));
    }
    
    @GetMapping("/disponibles")
    @Operation(summary = "Lister les biens disponibles")
    public ResponseEntity<ApiResponse<Page<BienImmobilier>>> getBiensDisponibles(Pageable pageable) {
        Page<BienImmobilier> biens = bienService.getBiensDisponibles(pageable);
        return ResponseEntity.ok(ApiResponse.success("Biens disponibles récupérés", biens));
    }
    
    @GetMapping("/ville/{ville}")
    @Operation(summary = "Lister les biens par ville")
    public ResponseEntity<ApiResponse<Page<BienImmobilier>>> getBiensByVille(
            @PathVariable String ville, Pageable pageable) {
        
        Page<BienImmobilier> biens = bienService.getBiensByVille(ville, pageable);
        return ResponseEntity.ok(ApiResponse.success("Biens récupérés", biens));
    }
    
    @GetMapping("/search")
    @Operation(summary = "Rechercher des biens")
    public ResponseEntity<ApiResponse<Page<BienImmobilier>>> searchBiens(
            @RequestParam String keyword, Pageable pageable) {
        
        Page<BienImmobilier> biens = bienService.searchBiens(keyword, pageable);
        return ResponseEntity.ok(ApiResponse.success("Résultats de recherche", biens));
    }
    
    @PutMapping("/{id}")
    @Operation(summary = "Mettre à jour un bien")
    public ResponseEntity<ApiResponse<BienImmobilier>> updateBien(
            @PathVariable String id,
            @Valid @RequestBody BienUpdateRequest request) {
        
        BienImmobilier bien = bienService.updateBien(id, request);
        return ResponseEntity.ok(ApiResponse.success("Bien mis à jour", bien));
    }
    
    @DeleteMapping("/{id}")
    @Operation(summary = "Supprimer un bien")
    public ResponseEntity<ApiResponse<Void>> deleteBien(@PathVariable String id) {
        bienService.deleteBien(id);
        return ResponseEntity.ok(ApiResponse.success("Bien supprimé", null));
    }
    
    @GetMapping("/statistiques")
    @Operation(summary = "Obtenir les statistiques des biens")
    public ResponseEntity<ApiResponse<Object>> getStatistiques() {
        Object statistiques = bienService.getStatistiques();
        return ResponseEntity.ok(ApiResponse.success("Statistiques récupérées", statistiques));
    }
    
    @PostMapping("/{id}/images")
    @Operation(summary = "Ajouter une image à un bien")
    public ResponseEntity<ApiResponse<BienImmobilier>> addImage(
            @PathVariable String id,
            @RequestParam String imageUrl) {
        
        BienImmobilier bien = bienService.addImage(id, imageUrl);
        return ResponseEntity.ok(ApiResponse.success("Image ajoutée", bien));
    }
    
    @DeleteMapping("/{id}/images")
    @Operation(summary = "Supprimer une image d'un bien")
    public ResponseEntity<ApiResponse<BienImmobilier>> removeImage(
            @PathVariable String id,
            @RequestParam String imageUrl) {
        
        BienImmobilier bien = bienService.removeImage(id, imageUrl);
        return ResponseEntity.ok(ApiResponse.success("Image supprimée", bien));
    }
}
