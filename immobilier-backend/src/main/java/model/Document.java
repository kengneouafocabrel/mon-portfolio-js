package model;

import jakarta.persistence.*;
import lombok.*;
import org.hibernate.annotations.CreationTimestamp;
import org.hibernate.annotations.UpdateTimestamp;

import java.time.LocalDateTime;

@Entity
@Table(name = "documents")
@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class Document {
    
    @Id
    @GeneratedValue(strategy = GenerationType.UUID)
    private String id;
    
    @Column(nullable = false)
    private String nom;
    
    @Enumerated(EnumType.STRING)
    @Column(nullable = false)
    private Enums.TypeDocument type;
    
    @Column(nullable = false)
    private String cheminFichier;
    
    @Column
    private String description;
    
    @Column
    private Long taille; // Taille en octets
    
    @Column
    private String format; // PDF, JPG, PNG, etc.
    
    @Column(nullable = false)
    private boolean estSigne = false;
    
    @Column
    private LocalDateTime dateSignature;
    
    @CreationTimestamp
    @Column(updatable = false)
    private LocalDateTime createdAt;
    
    @UpdateTimestamp
    private LocalDateTime updatedAt;
    
    // Relations
    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "user_id", nullable = false)
    private User user;
    
    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "bien_id")
    private BienImmobilier bien;
    
    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "contrat_id")
    private ContratLocation contrat;
    
    // Méthodes utilitaires
    public String getUrlAcces() {
        return "/api/documents/" + id + "/download";
    }
    
    public String getTailleFormattee() {
        if (taille == null) return "0 B";
        
        if (taille < 1024) {
            return taille + " B";
        } else if (taille < 1024 * 1024) {
            return String.format("%.2f KB", taille / 1024.0);
        } else {
            return String.format("%.2f MB", taille / (1024.0 * 1024.0));
        }
    }
}