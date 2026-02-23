package model;

import jakarta.persistence.*;
import lombok.*;
import org.hibernate.annotations.CreationTimestamp;
import org.hibernate.annotations.UpdateTimestamp;

import java.time.LocalDate;
import java.time.LocalDateTime;
import java.util.HashSet;
import java.util.Set;

@Entity
@Table(name = "contrats_location")
@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class ContratLocation {
    
    @Id
    @GeneratedValue(strategy = GenerationType.UUID)
    private String id;
    
    @Column(nullable = false, unique = true)
    private String numeroContrat;
    
    @Column(nullable = false)
    private LocalDate dateDebut;
    
    @Column(nullable = false)
    private LocalDate dateFin;
    
    @Column
    private Integer dureeMois;
    
    @Column(precision = 10, scale = 2, nullable = false)
    private Double loyerMensuel;
    
    @Column(precision = 10, scale = 2)
    private Double chargesMensuelles;
    
    @Column(precision = 10, scale = 2)
    private Double depotGarantie;
    
    @Column
    private Integer jourPaiement; // Jour du mois pour le paiement (1-31)
    
    @Enumerated(EnumType.STRING)
    @Column(nullable = false)
    private Enums.MethodePaiement methodePaiement;
    
    @Enumerated(EnumType.STRING)
    @Column(nullable = false)
    private Enums.FrequencePaiement frequencePaiement;
    
    @Enumerated(EnumType.STRING)
    @Column(nullable = false)
    private Enums.StatutContrat statut;
    
    @Column(columnDefinition = "TEXT")
    private String conditionsParticulieres;
    
    @Column
    private LocalDate dateRenouvellement;
    
    @Column
    private LocalDate dateResiliation;
    
    @Column(columnDefinition = "TEXT")
    private String raisonResiliation;
    
    @Column
    private String fichierContrat; // Chemin vers le fichier PDF du contrat
    
    @CreationTimestamp
    @Column(updatable = false)
    private LocalDateTime createdAt;
    
    @UpdateTimestamp
    private LocalDateTime updatedAt;
    
    // Relations
    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "bien_id", nullable = false)
    private BienImmobilier bien;
    
    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "locataire_id", nullable = false)
    private User locataire;
    
    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "proprietaire_id", nullable = false)
    private User proprietaire;
    
    @OneToMany(mappedBy = "contrat", cascade = CascadeType.ALL, fetch = FetchType.LAZY)
    private Set<Paiement> paiements = new HashSet<>();
    
    @OneToMany(mappedBy = "contrat", cascade = CascadeType.ALL, fetch = FetchType.LAZY)
    private Set<Document> documents = new HashSet<>();
    
    // Méthodes utilitaires
    public boolean isActif() {
        return statut == Enums.StatutContrat.ACTIF;
    }
    
    public boolean isTermine() {
        return statut == Enums.StatutContrat.TERMINE;
    }
    
    public boolean isResilie() {
        return statut == Enums.StatutContrat.RESILIE;
    }
    
    public boolean estExpire() {
        return dateFin.isBefore(LocalDate.now());
    }
    
    public boolean doitEtreRenouvelle() {
        LocalDate maintenant = LocalDate.now();
        LocalDate dateRenouvellement = dateFin.minusDays(30); // 30 jours avant la fin
        return !estExpire() && maintenant.isAfter(dateRenouvellement);
    }
    
    public Double getLoyerTotal() {
        return loyerMensuel + (chargesMensuelles != null ? chargesMensuelles : 0);
    }
}
