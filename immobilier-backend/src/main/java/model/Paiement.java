package model;

import jakarta.persistence.*;
import lombok.*;
import org.hibernate.annotations.CreationTimestamp;
import org.hibernate.annotations.UpdateTimestamp;

import java.time.LocalDate;
import java.time.LocalDateTime;

@Entity
@Table(name = "paiements")
@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class Paiement {
    
    @Id
    @GeneratedValue(strategy = GenerationType.UUID)
    private String id;
    
    @Column(nullable = false, unique = true)
    private String reference;
    
    @Column(precision = 10, scale = 2, nullable = false)
    private Double montant;
    
    @Column(nullable = false)
    private LocalDate dateEcheance;
    
    @Column
    private LocalDate datePaiement;
    
    @Enumerated(EnumType.STRING)
    @Column(nullable = false)
    private Enums.StatutPaiement statut;
    
    @Enumerated(EnumType.STRING)
    @Column(nullable = false)
    private Enums.MethodePaiement methodePaiement;
    
    @Column
    private String transactionId; // ID de transaction pour les paiements en ligne
    
    @Column
    private String preuvePaiement; // Chemin vers le justificatif de paiement
    
    @Column(columnDefinition = "TEXT")
    private String notes;
    
    @Column
    private String fichierQuittance; // Chemin vers le fichier PDF de la quittance
    
    @CreationTimestamp
    @Column(updatable = false)
    private LocalDateTime createdAt;
    
    @UpdateTimestamp
    private LocalDateTime updatedAt;
    
    // Relations
    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "contrat_id", nullable = false)
    private ContratLocation contrat;
    
    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "bien_id", nullable = false)
    private BienImmobilier bien;
    
    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "locataire_id", nullable = false)
    private User locataire;
    
    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "proprietaire_id", nullable = false)
    private User proprietaire;
    
    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "user_id", nullable = false)
    private User user; // Utilisateur qui a effectué le paiement
    
    // Méthodes utilitaires
    public boolean estEnRetard() {
        return statut == Enums.StatutPaiement.EN_RETARD || 
               (statut == Enums.StatutPaiement.EN_ATTENTE && dateEcheance.isBefore(LocalDate.now()));
    }
    
    public boolean estPaye() {
        return statut == Enums.StatutPaiement.PAYE;
    }
    
    public boolean estEnAttente() {
        return statut == Enums.StatutPaiement.EN_ATTENTE;
    }
    
    public int getJoursRetard() {
        if (estEnRetard()) {
            return (int) LocalDate.now().toEpochDay() - dateEcheance.toEpochDay();
        }
        return 0;
    }
    
    public String getMoisAnnee() {
        return dateEcheance.getMonth().toString() + " " + dateEcheance.getYear();
    }
}
