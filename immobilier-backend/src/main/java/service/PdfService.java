package service;

import com.immobilier.model.ContratLocation;
import com.immobilier.model.Paiement;
import com.itextpdf.io.font.constants.StandardFonts;
import com.itextpdf.kernel.colors.ColorConstants;
import com.itextpdf.kernel.font.PdfFont;
import com.itextpdf.kernel.font.PdfFontFactory;
import com.itextpdf.kernel.pdf.PdfDocument;
import com.itextpdf.kernel.pdf.PdfWriter;
import com.itextpdf.layout.Document;
import com.itextpdf.layout.element.*;
import com.itextpdf.layout.properties.TextAlignment;
import com.itextpdf.layout.properties.UnitValue;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;

import java.io.File;
import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.text.NumberFormat;
import java.time.format.DateTimeFormatter;
import java.util.Locale;

@Service
@RequiredArgsConstructor
@Slf4j
public class PdfService {
    
    @Value("${app.pdf.storage-path}")
    private String storagePath;
    
    private static final DateTimeFormatter DATE_FORMATTER = 
            DateTimeFormatter.ofPattern("dd/MM/yyyy");
    private static final NumberFormat CURRENCY_FORMATTER = 
            NumberFormat.getCurrencyInstance(new Locale("fr", "FR"));
    
    /**
     * Générer un PDF de contrat de location
     */
    public String generateContratPdf(ContratLocation contrat) throws IOException {
        // Créer le répertoire de stockage s'il n'existe pas
        Path storageDir = Paths.get(storagePath);
        if (!Files.exists(storageDir)) {
            Files.createDirectories(storageDir);
        }
        
        // Nom du fichier
        String fileName = "contrat_" + contrat.getNumeroContrat() + ".pdf";
        Path filePath = storageDir.resolve(fileName);
        
        // Créer le document PDF
        PdfWriter writer = new PdfWriter(filePath.toString());
        PdfDocument pdf = new PdfDocument(writer);
        Document document = new Document(pdf);
        
        // Police
        PdfFont font = PdfFontFactory.createFont(StandardFonts.HELVETICA);
        PdfFont boldFont = PdfFontFactory.createFont(StandardFonts.HELVETICA_BOLD);
        
        // En-tête
        Paragraph header = new Paragraph("CONTRAT DE LOCATION")
                .setFont(boldFont)
                .setFontSize(18)
                .setTextAlignment(TextAlignment.CENTER)
                .setMarginBottom(20);
        document.add(header);
        
        // Informations générales
        document.add(createSectionTitle("INFORMATIONS GÉNÉRALES"));
        
        Table infoTable = new Table(2);
        infoTable.setWidth(UnitValue.createPercentValue(100));
        
        addTableRow(infoTable, "Numéro de contrat:", contrat.getNumeroContrat());
        addTableRow(infoTable, "Date de création:", 
                contrat.getCreatedAt().format(DATE_FORMATTER));
        
        document.add(infoTable);
        document.add(new Paragraph("\n"));
        
        // Parties
        document.add(createSectionTitle("PARTIES CONTRACTANTES"));
        
        Table partiesTable = new Table(2);
        partiesTable.setWidth(UnitValue.createPercentValue(100));
        
        // Propriétaire
        Cell propCell = new Cell();
        propCell.add(new Paragraph("LE PROPRIÉTAIRE").setFont(boldFont));
        propCell.add(new Paragraph("Nom: " + contrat.getProprietaire().getFullName()));
        propCell.add(new Paragraph("Téléphone: " + contrat.getPropriétaire().getPhone()));
        if (contrat.getProprietaire().getEmail() != null) {
            propCell.add(new Paragraph("Email: " + contrat.getProprietaire().getEmail()));
        }
        partiesTable.addCell(propCell);
        
        // Locataire
        Cell locCell = new Cell();
        locCell.add(new Paragraph("LE LOCATAIRE").setFont(boldFont));
        locCell.add(new Paragraph("Nom: " + contrat.getLocataire().getFullName()));
        locCell.add(new Paragraph("Téléphone: " + contrat.getLocataire().getPhone()));
        if (contrat.getLocataire().getEmail() != null) {
            locCell.add(new Paragraph("Email: " + contrat.getLocataire().getEmail()));
        }
        partiesTable.addCell(locCell);
        
        document.add(partiesTable);
        document.add(new Paragraph("\n"));
        
        // Bien loué
        document.add(createSectionTitle("BIEN LOUÉ"));
        
        Table bienTable = new Table(2);
        bienTable.setWidth(UnitValue.createPercentValue(100));
        
        addTableRow(bienTable, "Référence:", contrat.getBien().getReference());
        addTableRow(bienTable, "Type:", contrat.getBien().getType().toString());
        addTableRow(bienTable, "Adresse:", contrat.getBien().getAdresseComplete());
        addTableRow(bienTable, "Surface:", 
                String.format("%.2f m²", contrat.getBien().getSurface()));
        addTableRow(bienTable, "Nombre de pièces:", 
                contrat.getBien().getNombrePieces().toString());
        addTableRow(bienTable, "Nombre de chambres:", 
                contrat.getBien().getNombreChambres().toString());
        
        document.add(bienTable);
        document.add(new Paragraph("\n"));
        
        // Conditions de location
        document.add(createSectionTitle("CONDITIONS DE LOCATION"));
        
        Table conditionsTable = new Table(2);
        conditionsTable.setWidth(UnitValue.createPercentValue(100));
        
        addTableRow(conditionsTable, "Date de début:", 
                contrat.getDateDebut().format(DATE_FORMATTER));
        addTableRow(conditionsTable, "Date de fin:", 
                contrat.getDateFin().format(DATE_FORMATTER));
        addTableRow(conditionsTable, "Durée:", contrat.getDureeMois() + " mois");
        addTableRow(conditionsTable, "Loyer mensuel:", 
                CURRENCY_FORMATTER.format(contrat.getLoyerMensuel()));
        addTableRow(conditionsTable, "Charges mensuelles:", 
                CURRENCY_FORMATTER.format(contrat.getChargesMensuelles()));
        addTableRow(conditionsTable, "Loyer total:", 
                CURRENCY_FORMATTER.format(contrat.getLoyerTotal()));
        addTableRow(conditionsTable, "Dépôt de garantie:", 
                CURRENCY_FORMATTER.format(contrat.getDepotGarantie()));
        addTableRow(conditionsTable, "Jour de paiement:", 
                "Le " + contrat.getJourPaiement() + " de chaque mois");
        addTableRow(conditionsTable, "Méthode de paiement:", 
                contrat.getMethodePaiement().toString());
        addTableRow(conditionsTable, "Fréquence de paiement:", 
                contrat.getFrequencePaiement().toString());
        
        document.add(conditionsTable);
        
        // Conditions particulières
        if (contrat.getConditionsParticulieres() != null && 
            !contrat.getConditionsParticulieres().isEmpty()) {
            document.add(new Paragraph("\n"));
            document.add(createSectionTitle("CONDITIONS PARTICULIÈRES"));
            document.add(new Paragraph(contrat.getConditionsParticulieres()));
        }
        
        // Signature
        document.add(new Paragraph("\n\n\n"));
        
        Table signatureTable = new Table(2);
        signatureTable.setWidth(UnitValue.createPercentValue(100));
        
        Cell sigProp = new Cell();
        sigProp.add(new Paragraph("Pour le propriétaire").setFont(boldFont));
        sigProp.add(new Paragraph("\n\n"));
        sigProp.add(new Paragraph("Signature"));
        signatureTable.addCell(sigProp);
        
        Cell sigLoc = new Cell();
        sigLoc.add(new Paragraph("Pour le locataire").setFont(boldFont));
        sigLoc.add(new Paragraph("\n\n"));
        sigLoc.add(new Paragraph("Signature"));
        signatureTable.addCell(sigLoc);
        
        document.add(signatureTable);
        
        // Pied de page
        document.add(new Paragraph("\n\n"));
        Paragraph footer = new Paragraph(
                "Document généré le " + java.time.LocalDate.now().format(DATE_FORMATTER) + 
                " - Immobilier Pro")
                .setFontSize(10)
                .setTextAlignment(TextAlignment.CENTER)
                .setFontColor(ColorConstants.GRAY);
        document.add(footer);
        
        document.close();
        
        log.info("Contrat PDF généré: {}", filePath);
        
        return filePath.toString();
    }
    
    /**
     * Générer une quittance de loyer PDF
     */
    public String generateQuittancePdf(Paiement paiement) throws IOException {
        // Créer le répertoire de stockage s'il n'existe pas
        Path storageDir = Paths.get(storagePath);
        if (!Files.exists(storageDir)) {
            Files.createDirectories(storageDir);
        }
        
        // Nom du fichier
        String fileName = "quittance_" + paiement.getReference() + ".pdf";
        Path filePath = storageDir.resolve(fileName);
        
        // Créer le document PDF
        PdfWriter writer = new PdfWriter(filePath.toString());
        PdfDocument pdf = new PdfDocument(writer);
        Document document = new Document(pdf);
        
        // Police
        PdfFont font = PdfFontFactory.createFont(StandardFonts.HELVETICA);
        PdfFont boldFont = PdfFontFactory.createFont(StandardFonts.HELVETICA_BOLD);
        
        // En-tête
        Paragraph header = new Paragraph("QUITTANCE DE LOYER")
                .setFont(boldFont)
                .setFontSize(20)
                .setTextAlignment(TextAlignment.CENTER)
                .setMarginBottom(10);
        document.add(header);
        
        Paragraph subHeader = new Paragraph("Reçu de paiement")
                .setFontSize(14)
                .setTextAlignment(TextAlignment.CENTER)
                .setMarginBottom(20);
        document.add(subHeader);
        
        // Informations de la quittance
        Table infoTable = new Table(2);
        infoTable.setWidth(UnitValue.createPercentValue(100));
        
        addTableRow(infoTable, "Référence:", paiement.getReference());
        addTableRow(infoTable, "Date d'émission:", 
                java.time.LocalDate.now().format(DATE_FORMATTER));
        
        document.add(infoTable);
        document.add(new Paragraph("\n"));
        
        // Détails du paiement
        document.add(createSectionTitle("DÉTAILS DU PAIEMENT"));
        
        Table paymentTable = new Table(2);
        paymentTable.setWidth(UnitValue.createPercentValue(100));
        
        addTableRow(paymentTable, "Date d'échéance:", 
                paiement.getDateEcheance().format(DATE_FORMATTER));
        addTableRow(paymentTable, "Date de paiement:", 
                paiement.getDatePaiement().format(DATE_FORMATTER));
        addTableRow(paymentTable, "Montant:", 
                CURRENCY_FORMATTER.format(paiement.getMontant()));
        addTableRow(paymentTable, "Méthode de paiement:", 
                paiement.getMethodePaiement().toString());
        addTableRow(paymentTable, "Statut:", paiement.getStatut().toString());
        
        if (paiement.getTransactionId() != null) {
            addTableRow(paymentTable, "ID Transaction:", paiement.getTransactionId());
        }
        
        document.add(paymentTable);
        document.add(new Paragraph("\n"));
        
        // Informations du contrat
        document.add(createSectionTitle("INFORMATIONS DU CONTRAT"));
        
        Table contractTable = new Table(2);
        contractTable.setWidth(UnitValue.createPercentValue(100));
        
        ContratLocation contrat = paiement.getContrat();
        addTableRow(contractTable, "Contrat n°:", contrat.getNumeroContrat());
        addTableRow(contractTable, "Période:", 
                paiement.getDateEcheance().getMonth().toString() + " " + 
                paiement.getDateEcheance().getYear());
        
        document.add(contractTable);
        document.add(new Paragraph("\n"));
        
        // Informations des parties
        document.add(createSectionTitle("INFORMATIONS DES PARTIES"));
        
        Table partiesTable = new Table(2);
        partiesTable.setWidth(UnitValue.createPercentValue(100));
        
        // Propriétaire
        Cell propCell = new Cell();
        propCell.add(new Paragraph("PROPRIÉTAIRE").setFont(boldFont));
        propCell.add(new Paragraph(contrat.getProprietaire().getFullName()));
        propCell.add(new Paragraph(contrat.getBien().getAdresseComplete()));
        partiesTable.addCell(propCell);
        
        // Locataire
        Cell locCell = new Cell();
        locCell.add(new Paragraph("LOCATAIRE").setFont(boldFont));
        locCell.add(new Paragraph(contrat.getLocataire().getFullName()));
        if (contrat.getLocataire().getAddress() != null) {
            locCell.add(new Paragraph(contrat.getLocataire().getAddress()));
        }
        partiesTable.addCell(locCell);
        
        document.add(partiesTable);
        document.add(new Paragraph("\n"));
        
        // Détails du bien
        document.add(createSectionTitle("DÉTAILS DU BIEN"));
        
        Table bienTable = new Table(2);
        bienTable.setWidth(UnitValue.createPercentValue(100));
        
        BienImmobilier bien = contrat.getBien();
        addTableRow(bienTable, "Référence:", bien.getReference());
        addTableRow(bienTable, "Adresse:", bien.getAdresseComplete());
        addTableRow(bienTable, "Type:", bien.getType().toString());
        addTableRow(bienTable, "Loyer mensuel:", 
                CURRENCY_FORMATTER.format(contrat.getLoyerMensuel()));
        addTableRow(bienTable, "Charges:", 
                CURRENCY_FORMATTER.format(contrat.getChargesMensuelles()));
        addTableRow(bienTable, "Total:", 
                CURRENCY_FORMATTER.format(contrat.getLoyerTotal()));
        
        document.add(bienTable);
        
        // Notes
        if (paiement.getNotes() != null && !paiement.getNotes().isEmpty()) {
            document.add(new Paragraph("\n"));
            document.add(createSectionTitle("NOTES"));
            document.add(new Paragraph(paiement.getNotes()));
        }
        
        // Signature
        document.add(new Paragraph("\n\n\n"));
        
        Paragraph signature = new Paragraph("Quittance émise par Immobilier Pro")
                .setTextAlignment(TextAlignment.CENTER)
                .setFont(boldFont);
        document.add(signature);
        
        // Pied de page
        document.add(new Paragraph("\n"));
        Paragraph footer = new Paragraph(
                "Ce document fait foi de paiement. Conservez-le précieusement.")
                .setFontSize(10)
                .setTextAlignment(TextAlignment.CENTER)
                .setFontColor(ColorConstants.GRAY);
        document.add(footer);
        
        document.close();
        
        log.info("Quittance PDF générée: {}", filePath);
        
        return filePath.toString();
    }
    
    /**
     * Créer un titre de section
     */
    private Paragraph createSectionTitle(String title) {
        return new Paragraph(title)
                .setFontSize(14)
                .setBold()
                .setMarginTop(10)
                .setMarginBottom(5);
    }
    
    /**
     * Ajouter une ligne à un tableau
     */
    private void addTableRow(Table table, String label, String value) {
        table.addCell(new Cell().add(new Paragraph(label).setBold()));
        table.addCell(new Cell().add(new Paragraph(value != null ? value : "")));
    }
    
    /**
     * Supprimer un fichier PDF
     */
    public boolean deletePdfFile(String filePath) {
        try {
            File file = new File(filePath);
            if (file.exists()) {
                return file.delete();
            }
            return false;
        } catch (Exception e) {
            log.error("Erreur lors de la suppression du fichier PDF: {}", filePath, e);
            return false;
        }
    }
    
    /**
     * Vérifier si un fichier PDF existe
     */
    public boolean pdfFileExists(String filePath) {
        return Files.exists(Paths.get(filePath));
    }
    
    /**
     * Obtenir la taille d'un fichier PDF
     */
    public long getPdfFileSize(String filePath) {
        try {
            return Files.size(Paths.get(filePath));
        } catch (IOException e) {
            log.error("Erreur lors de la récupération de la taille du fichier: {}", filePath, e);
            return 0;
        }
    }
}