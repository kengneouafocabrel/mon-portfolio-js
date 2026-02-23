package service;

import com.immobilier.model.ContratLocation;
import com.immobilier.model.Paiement;
import com.immobilier.model.User;
import jakarta.mail.MessagingException;
import jakarta.mail.internet.MimeMessage;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.core.io.ClassPathResource;
import org.springframework.mail.javamail.JavaMailSender;
import org.springframework.mail.javamail.MimeMessageHelper;
import org.springframework.scheduling.annotation.Async;
import org.springframework.stereotype.Service;
import org.thymeleaf.TemplateEngine;
import org.thymeleaf.context.Context;

import java.time.format.DateTimeFormatter;
import java.util.HashMap;
import java.util.Map;

@Service
@RequiredArgsConstructor
@Slf4j
public class EmailService {
    
    private final JavaMailSender mailSender;
    private final TemplateEngine templateEngine;
    
    @Value("${spring.mail.username}")
    private String fromEmail;
    
    private static final DateTimeFormatter DATE_FORMATTER = 
            DateTimeFormatter.ofPattern("dd/MM/yyyy");
    
    /**
     * Envoyer un email de confirmation de paiement
     */
    @Async
    public void sendPaymentConfirmation(Paiement paiement) {
        try {
            User locataire = paiement.getLocataire();
            if (locataire.getEmail() == null || locataire.getEmail().isEmpty()) {
                log.warn("Aucun email défini pour le locataire {}", locataire.getId());
                return;
            }
            
            // Préparer le contexte du template
            Context context = new Context();
            context.setVariable("locataire", locataire);
            context.setVariable("paiement", paiement);
            context.setVariable("contrat", paiement.getContrat());
            context.setVariable("bien", paiement.getBien());
            context.setVariable("datePaiement", 
                    paiement.getDatePaiement().format(DATE_FORMATTER));
            context.setVariable("montant", String.format("%.2f €", paiement.getMontant()));
            context.setVariable("reference", paiement.getReference());
            
            // Générer le contenu HTML
            String htmlContent = templateEngine.process("payment-confirmation", context);
            
            // Créer le message
            MimeMessage message = mailSender.createMimeMessage();
            MimeMessageHelper helper = new MimeMessageHelper(message, true, "UTF-8");
            
            helper.setFrom(fromEmail, "Immobilier Pro");
            helper.setTo(locataire.getEmail());
            helper.setSubject("Confirmation de paiement - " + paiement.getReference());
            helper.setText(htmlContent, true);
            
            // Ajouter le logo
            ClassPathResource logo = new ClassPathResource("static/logo.png");
            helper.addInline("logo", logo);
            
            // Envoyer l'email
            mailSender.send(message);
            
            log.info("Email de confirmation de paiement envoyé à {}", locataire.getEmail());
            
        } catch (Exception e) {
            log.error("Erreur lors de l'envoi de l'email de confirmation de paiement", e);
        }
    }
    
    /**
     * Envoyer un rappel de paiement en retard
     */
    @Async
    public void sendPaymentOverdueReminder(Paiement paiement) {
        try {
            User locataire = paiement.getLocataire();
            if (locataire.getEmail() == null || locataire.getEmail().isEmpty()) {
                return;
            }
            
            Context context = new Context();
            context.setVariable("locataire", locataire);
            context.setVariable("paiement", paiement);
            context.setVariable("joursRetard", paiement.getJoursRetard());
            context.setVariable("dateEcheance", 
                    paiement.getDateEcheance().format(DATE_FORMATTER));
            context.setVariable("montant", String.format("%.2f €", paiement.getMontant()));
            
            String htmlContent = templateEngine.process("payment-overdue-reminder", context);
            
            MimeMessage message = mailSender.createMimeMessage();
            MimeMessageHelper helper = new MimeMessageHelper(message, true, "UTF-8");
            
            helper.setFrom(fromEmail, "Immobilier Pro");
            helper.setTo(locataire.getEmail());
            helper.setSubject("Rappel: Paiement en retard - " + paiement.getReference());
            helper.setText(htmlContent, true);
            
            mailSender.send(message);
            
            log.info("Email de rappel de paiement en retard envoyé à {}", locataire.getEmail());
            
        } catch (Exception e) {
            log.error("Erreur lors de l'envoi de l'email de rappel de paiement en retard", e);
        }
    }
    
    /**
     * Envoyer une notification de renouvellement de contrat
     */
    @Async
    public void sendContractRenewalReminder(ContratLocation contrat) {
        try {
            User locataire = contrat.getLocataire();
            User proprietaire = contrat.getProprietaire();
            
            // Envoyer au locataire
            if (locataire.getEmail() != null && !locataire.getEmail().isEmpty()) {
                sendContractRenewalEmail(locataire, contrat, "locataire");
            }
            
            // Envoyer au propriétaire
            if (proprietaire.getEmail() != null && !proprietaire.getEmail().isEmpty()) {
                sendContractRenewalEmail(proprietaire, contrat, "proprietaire");
            }
            
        } catch (Exception e) {
            log.error("Erreur lors de l'envoi des emails de renouvellement de contrat", e);
        }
    }
    
    private void sendContractRenewalEmail(User user, ContratLocation contrat, String role) 
            throws MessagingException {
        Context context = new Context();
        context.setVariable("user", user);
        context.setVariable("contrat", contrat);
        context.setVariable("role", role);
        context.setVariable("bien", contrat.getBien());
        context.setVariable("joursRestants", 
                java.time.temporal.ChronoUnit.DAYS.between(
                        java.time.LocalDate.now(), contrat.getDateFin()));
        
        String template = "contract-renewal-reminder";
        String subject = "Votre contrat arrive à échéance";
        
        String htmlContent = templateEngine.process(template, context);
        
        MimeMessage message = mailSender.createMimeMessage();
        MimeMessageHelper helper = new MimeMessageHelper(message, true, "UTF-8");
        
        helper.setFrom(fromEmail, "Immobilier Pro");
        helper.setTo(user.getEmail());
        helper.setSubject(subject);
        helper.setText(htmlContent, true);
        
        mailSender.send(message);
        
        log.info("Email de renouvellement de contrat envoyé à {} ({})", 
                user.getEmail(), role);
    }
    
    /**
     * Envoyer un email de bienvenue
     */
    @Async
    public void sendWelcomeEmail(User user) {
        try {
            if (user.getEmail() == null || user.getEmail().isEmpty()) {
                return;
            }
            
            Context context = new Context();
            context.setVariable("user", user);
            context.setVariable("role", user.getRole().toString());
            
            String htmlContent = templateEngine.process("welcome-email", context);
            
            MimeMessage message = mailSender.createMimeMessage();
            MimeMessageHelper helper = new MimeMessageHelper(message, true, "UTF-8");
            
            helper.setFrom(fromEmail, "Immobilier Pro");
            helper.setTo(user.getEmail());
            helper.setSubject("Bienvenue sur Immobilier Pro !");
            helper.setText(htmlContent, true);
            
            mailSender.send(message);
            
            log.info("Email de bienvenue envoyé à {}", user.getEmail());
            
        } catch (Exception e) {
            log.error("Erreur lors de l'envoi de l'email de bienvenue", e);
        }
    }
    
    /**
     * Envoyer un email de réinitialisation de mot de passe
     */
    @Async
    public void sendPasswordResetEmail(User user, String resetToken) {
        try {
            if (user.getEmail() == null || user.getEmail().isEmpty()) {
                return;
            }
            
            Context context = new Context();
            context.setVariable("user", user);
            context.setVariable("resetToken", resetToken);
            context.setVariable("resetUrl", 
                    "https://votre-app.com/reset-password?token=" + resetToken);
            
            String htmlContent = templateEngine.process("password-reset", context);
            
            MimeMessage message = mailSender.createMimeMessage();
            MimeMessageHelper helper = new MimeMessageHelper(message, true, "UTF-8");
            
            helper.setFrom(fromEmail, "Immobilier Pro");
            helper.setTo(user.getEmail());
            helper.setSubject("Réinitialisation de votre mot de passe");
            helper.setText(htmlContent, true);
            
            mailSender.send(message);
            
            log.info("Email de réinitialisation de mot de passe envoyé à {}", user.getEmail());
            
        } catch (Exception e) {
            log.error("Erreur lors de l'envoi de l'email de réinitialisation", e);
        }
    }
    
    /**
     * Vérifier si le service email est configuré
     */
    public boolean isConfigured() {
        return fromEmail != null && !fromEmail.isEmpty();
    }
}