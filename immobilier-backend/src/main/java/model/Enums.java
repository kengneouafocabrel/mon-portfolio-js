package model;

/**
 * Enumérations utilisées dans toute l'application
 */
public class Enums {
    
    /**
     * Rôles des utilisateurs dans l'application
     */
    public enum Role {
        ROLE_ADMIN,      // Administrateur système
        ROLE_PROPRIETAIRE, // Propriétaire de biens
        ROLE_LOCATAIRE,   // Locataire
        ROLE_GESTIONNAIRE // Gestionnaire de biens
    }
    
    /**
     * Types de biens immobiliers
     */
    public enum TypeBien {
        APPARTEMENT,     // Appartement
        MAISON,          // Maison individuelle
        STUDIO,          // Studio
        T1, T2, T3, T4, // Types de logements
        VILLA,           // Villa
        BUREAU,          // Bureau
        COMMERCE,        // Local commercial
        GARAGE,          // Garage
        PARKING          // Place de parking
    }
    
    /**
     * Statuts des biens immobiliers
     */
    public enum StatutBien {
        DISPONIBLE,      // Bien disponible à la location
        OCCUPE,          // Bien actuellement occupé
        EN_MAINTENANCE,  // Bien en maintenance/rénovation
        VENDU,           // Bien vendu (si applicable)
        HORS_MARCHE      // Bien temporairement hors du marché
    }
    
    /**
     * Statuts des contrats de location
     */
    public enum StatutContrat {
        ACTIF,           // Contrat en cours
        TERMINE,         // Contrat arrivé à échéance
        RESILIE,         // Contrat résilié avant terme
        EN_ATTENTE,      // Contrat en attente de signature
        RENOUVELE        // Contrat renouvelé
    }
    
    /**
     * Statuts des paiements
     */
    public enum StatutPaiement {
        EN_ATTENTE,      // Paiement en attente
        PAYE,            // Paiement effectué
        EN_RETARD,       // Paiement en retard
        ANNULE,          // Paiement annulé
        REMBOURSE        // Paiement remboursé
    }
    
    /**
     * Méthodes de paiement acceptées
     */
    public enum MethodePaiement {
        CARTE_BANCAIRE,  // Carte bancaire
        VIREMENT,        // Virement bancaire
        ESPECES,         // Espèces
        CHEQUE,          // Chèque
        MOBILE_MONEY,    // Mobile Money (Orange Money, MTN, etc.)
        PAYPAL           // PayPal
    }
    
    /**
     * Types de documents
     */
    public enum TypeDocument {
        CONTRAT,         // Contrat de location
        QUITTANCE,       // Quittance de loyer
        ETAT_DES_LIEUX,  // État des lieux
        AVIS_IMPOT,      // Avis d'impôt
        FACTURE,         // Facture
        AUTRE            // Autre type de document
    }
    
    /**
     * Fréquences de paiement
     */
    public enum FrequencePaiement {
        MENSUEL,         // Paiement mensuel
        TRIMESTRIEL,     // Paiement trimestriel
        SEMESTRIEL,      // Paiement semestriel
        ANNUEL           // Paiement annuel
    }
    
    /**
     * Types de notifications
     */
    public enum TypeNotification {
        RAPPEL_PAIEMENT, // Rappel de paiement
        RENOUVELLEMENT,  // Renouvellement de contrat
        NOUVEAU_CONTRAT, // Nouveau contrat
        DOCUMENT_PRET,   // Document prêt
        MESSAGE          // Message général
    }
}