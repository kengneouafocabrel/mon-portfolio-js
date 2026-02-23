package model;

import jakarta.persistence.*;
import lombok.*;
import org.hibernate.annotations.CreationTimestamp;
import org.hibernate.annotations.UpdateTimestamp;

import java.time.LocalDateTime;
import java.util.HashSet;
import java.util.Set;

@Entity
@Table(name = "biens_immobiliers")
@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class BienImmobilier {
    
    @Id
    @GeneratedValue(strategy = GenerationType.UUID)
    private String id;
    
    @Column(nullable = false, unique = true)
    private String reference;
    
    @Enumerated(EnumType.STRING)
    @Column(nullable = false)
    private Enums.TypeBien type;
    
    @Column(nullable = false)
    private String adresse;
    
    @Column(nullable = false)
    private String ville;
    
    @Column(nullable = false)
    private String codePostal;
    
    @Column(nullable = false)
    private String pays;
    
    @Column(precision = 10, scale = 2)
    private Double surface; // en m²
    
    @Column
    private Integer nombrePieces;
    
    @Column
    private Integer nombreChambres;
    
    @Column
    private Integer nombreSallesDeBain;
    
    @Column(columnDefinition = "TEXT")
    private String description;
    
    @ElementCollection
    @CollectionTable(name = "bien_equipements", joinColumns = @JoinColumn(name = "bien_id"))
    @Column(name = "equipement")
    private Set<String> equipements = new HashSet<>();
    
    @ElementCollection
    @CollectionTable(name = "bien_images", joinColumns = @JoinColumn(name = "bien_id"))
    @Column(name = "image_url")
    private Set<String> images = new HashSet<>();
    
    @Enumerated(EnumType.STRING)
    @Column(nullable = false)
    private Enums.StatutBien statut;
    
    @Column(precision = 10, scale = 2, nullable = false)
    private Double loyerMensuel;
    
    @Column(precision = 10, scale = 2)
    private Double chargesMensuelles;
    
    @Column(precision = 10, scale = 2)
    private Double depotGarantie;
    
    @Column
    private LocalDateTime dateDisponibilite;
    
    @Column(precision = 10, scale = 2)
    private Double lat; // Latitude pour la carte
    
    @Column(precision = 10, scale = 2)
    private Double lng; // Longitude pour la carte
    
    @CreationTimestamp
    @Column(updatable = false)
    private LocalDateTime createdAt;
    
    @UpdateTimestamp
    private LocalDateTime updatedAt;
    
    // Relations
    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "proprietaire_id", nullable = false)
    private User proprietaire;
    
    @OneToMany(mappedBy = "bien", cascade = CascadeType.ALL, fetch = FetchType.LAZY)
    private Set<ContratLocation> contrats = new HashSet<>();
    
    @OneToMany(mappedBy = "bien", cascade = CascadeType.ALL, fetch = FetchType.LAZY)
    private Set<Paiement> paiements = new HashSet<>();
    
    @OneToMany(mappedBy = "bien", cascade = CascadeType.ALL, fetch = FetchType.LAZY)
    private Set<Document> documents = new HashSet<>();
    
    // Méthodes utilitaires
    public String getAdresseComplete() {
        return adresse + ", " + codePostal + " " + ville + ", " + pays;
    }
    
    public Double getLoyerTotal() {
        return loyerMensuel + (chargesMensuelles != null ? chargesMensuelles : 0);
    }
    
    public boolean isDisponible() {
        return statut == Enums.StatutBien.DISPONIBLE;
    }
    
    public boolean isOccupe() {
        return statut == Enums.StatutBien.OCCUPE;
    }
}
