package controller;

import com.immobilier.model.Document;
import com.immobilier.service.PdfService;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import lombok.RequiredArgsConstructor;
import org.springframework.core.io.InputStreamResource;
import org.springframework.http.HttpHeaders;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.io.File;
import java.io.FileInputStream;
import java.io.IOException;

@RestController
@RequestMapping("/api/documents")
@RequiredArgsConstructor
@Tag(name = "Documents", description = "API de gestion des documents")
public class DocumentController {
    
    private final PdfService pdfService;
    
    @GetMapping("/contrat/{contratId}/download")
    @Operation(summary = "Télécharger le contrat PDF")
    public ResponseEntity<InputStreamResource> downloadContratPdf(@PathVariable String contratId) 
            throws IOException {
        
        // Ici, vous devriez récupérer le chemin du fichier depuis la base de données
        // Pour l'exemple, on utilise un chemin fictif
        String filePath = "./uploads/pdf/contrat_" + contratId + ".pdf";
        
        if (!pdfService.pdfFileExists(filePath)) {
            return ResponseEntity.notFound().build();
        }
        
        File file = new File(filePath);
        InputStreamResource resource = new InputStreamResource(new FileInputStream(file));
        
        HttpHeaders headers = new HttpHeaders();
        headers.add(HttpHeaders.CONTENT_DISPOSITION, 
                   "attachment; filename=contrat_" + contratId + ".pdf");
        headers.add(HttpHeaders.CONTENT_TYPE, MediaType.APPLICATION_PDF_VALUE);
        
        return ResponseEntity.ok()
                .headers(headers)
                .contentLength(file.length())
                .body(resource);
    }
    
    @GetMapping("/quittance/{paiementId}/download")
    @Operation(summary = "Télécharger la quittance PDF")
    public ResponseEntity<InputStreamResource> downloadQuittancePdf(@PathVariable String paiementId) 
            throws IOException {
        
        String filePath = "./uploads/pdf/quittance_" + paiementId + ".pdf";
        
        if (!pdfService.pdfFileExists(filePath)) {
            return ResponseEntity.notFound().build();
        }
        
        File file = new File(filePath);
        InputStreamResource resource = new InputStreamResource(new FileInputStream(file));
        
        HttpHeaders headers = new HttpHeaders();
        headers.add(HttpHeaders.CONTENT_DISPOSITION, 
                   "attachment; filename=quittance_" + paiementId + ".pdf");
        headers.add(HttpHeaders.CONTENT_TYPE, MediaType.APPLICATION_PDF_VALUE);
        
        return ResponseEntity.ok()
                .headers(headers)
                .contentLength(file.length())
                .body(resource);
    }
}
