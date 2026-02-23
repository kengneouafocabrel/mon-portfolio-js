package service;

import com.twilio.Twilio;
import com.twilio.rest.api.v2010.account.Message;
import com.twilio.type.PhoneNumber;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;

@Service
@Slf4j
public class SmsService {
    
    @Value("${app.sms.account-sid}")
    private String accountSid;
    
    @Value("${app.sms.auth-token}")
    private String authToken;
    
    @Value("${app.sms.from-number}")
    private String fromNumber;
    
    private boolean initialized = false;
    
    /**
     * Initialiser le service SMS (Twilio)
     */
    private void initialize() {
        if (!initialized && accountSid != null && !accountSid.isEmpty() &&
            authToken != null && !authToken.isEmpty()) {
            try {
                Twilio.init(accountSid, authToken);
                initialized = true;
                log.info("Service SMS initialisé avec Twilio");
            } catch (Exception e) {
                log.error("Erreur lors de l'initialisation de Twilio", e);
            }
        }
    }
    
    /**
     * Envoyer un code OTP par SMS
     */
    public boolean sendOtp(String toPhoneNumber, String otpCode) {
        try {
            // Initialiser si nécessaire
            if (!initialized) {
                initialize();
            }
            
            // Si Twilio n'est pas configuré, on simule l'envoi pour le développement
            if (!initialized || fromNumber == null || fromNumber.isEmpty()) {
                log.info("SMS simulé - OTP {} envoyé à {}", otpCode, toPhoneNumber);
                return true;
            }
            
            // Formater le numéro de téléphone
            String formattedTo = formatPhoneNumber(toPhoneNumber);
            
            // Message à envoyer
            String messageBody = "Votre code de vérification Immobilier Pro est: " + otpCode + 
                               "\nCe code expire dans 10 minutes.";
            
            // Envoyer le SMS via Twilio
            Message message = Message.creator(
                    new PhoneNumber(formattedTo),
                    new PhoneNumber(fromNumber),
                    messageBody
            ).create();
            
            log.info("SMS OTP envoyé à {} avec SID: {}", toPhoneNumber, message.getSid());
            return true;
            
        } catch (Exception e) {
            log.error("Erreur lors de l'envoi du SMS OTP à {}", toPhoneNumber, e);
            return false;
        }
    }
    
    /**
     * Envoyer un rappel de paiement par SMS
     */
    public boolean sendPaymentReminder(String toPhoneNumber, String nomLocataire, 
                                      double montant, String dateEcheance) {
        try {
            if (!initialized) {
                initialize();
            }
            
            if (!initialized || fromNumber == null || fromNumber.isEmpty()) {
                log.info("SMS simulé - Rappel de paiement à {}", toPhoneNumber);
                return true;
            }
            
            String formattedTo = formatPhoneNumber(toPhoneNumber);
            
            String messageBody = "Bonjour " + nomLocataire + ",\n" +
                               "Rappel: Votre loyer de " + String.format("%.2f", montant) + 
                               " € est dû pour le " + dateEcheance + ".\n" +
                               "Merci de régulariser votre situation.\n" +
                               "Immobilier Pro";
            
            Message message = Message.creator(
                    new PhoneNumber(formattedTo),
                    new PhoneNumber(fromNumber),
                    messageBody
            ).create();
            
            log.info("SMS rappel de paiement envoyé à {}", toPhoneNumber);
            return true;
            
        } catch (Exception e) {
            log.error("Erreur lors de l'envoi du rappel de paiement à {}", toPhoneNumber, e);
            return false;
        }
    }
    
    /**
     * Envoyer une notification de contrat par SMS
     */
    public boolean sendContractNotification(String toPhoneNumber, String typeNotification, 
                                          String details) {
        try {
            if (!initialized) {
                initialize();
            }
            
            if (!initialized || fromNumber == null || fromNumber.isEmpty()) {
                log.info("SMS simulé - Notification de contrat à {}", toPhoneNumber);
                return true;
            }
            
            String formattedTo = formatPhoneNumber(toPhoneNumber);
            
            String messageBody = "Notification Immobilier Pro\n" +
                               "Type: " + typeNotification + "\n" +
                               "Détails: " + details + "\n" +
                               "Consultez votre application pour plus d'informations.";
            
            Message message = Message.creator(
                    new PhoneNumber(formattedTo),
                    new PhoneNumber(fromNumber),
                    messageBody
            ).create();
            
            log.info("SMS notification de contrat envoyé à {}", toPhoneNumber);
            return true;
            
        } catch (Exception e) {
            log.error("Erreur lors de l'envoi de la notification de contrat à {}", 
                     toPhoneNumber, e);
            return false;
        }
    }
    
    /**
     * Formater un numéro de téléphone pour Twilio
     */
    private String formatPhoneNumber(String phoneNumber) {
        // Supprimer tous les caractères non numériques
        String cleaned = phoneNumber.replaceAll("[^0-9+]", "");
        
        // Ajouter l'indicatif + si absent
        if (!cleaned.startsWith("+")) {
            // Si c'est un numéro français, ajouter +33
            if (cleaned.startsWith("0")) {
                cleaned = "+33" + cleaned.substring(1);
            } else {
                cleaned = "+" + cleaned;
            }
        }
        
        return cleaned;
    }
    
    /**
     * Vérifier si le service SMS est opérationnel
     */
    public boolean isOperational() {
        return initialized && fromNumber != null && !fromNumber.isEmpty();
    }
}