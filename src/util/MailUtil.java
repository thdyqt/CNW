package util;

import com.fasterxml.jackson.databind.ObjectMapper;
import java.io.BufferedReader;
import java.io.InputStream;
import java.io.InputStreamReader;
import java.io.OutputStream;
import java.net.HttpURLConnection;
import java.net.URL;
import java.nio.charset.StandardCharsets;
import java.util.Collections;
import java.util.HashMap;
import java.util.Map;
import java.util.Properties;
import javax.mail.Authenticator;
import javax.mail.Message;
import javax.mail.PasswordAuthentication;
import javax.mail.Session;
import javax.mail.Transport;
import javax.mail.internet.InternetAddress;
import javax.mail.internet.MimeMessage;

public class MailUtil {
    private static final ObjectMapper objectMapper = new ObjectMapper();

    private static String getSmtpHost() {
        return EnvUtil.get("EMAIL_HOST", "smtp.gmail.com");
    }

    private static int getSmtpPort() {
        return EnvUtil.getInt("EMAIL_PORT", 587);
    }

    private static String getEmailUser() {
        return EnvUtil.get("EMAIL_USER", "");
    }

    private static String getEmailPass() {
        return EnvUtil.get("EMAIL_PASS", "");
    }

    private static String getBrevoApiKey() {
        return EnvUtil.get("BREVO_API_KEY", "");
    }

    public static boolean sendMail(String toEmail, String subject, String htmlContent) {
        if (toEmail == null || toEmail.trim().isEmpty()) {
            System.err.println("[MailUtil] Destination email is null or empty!");
            return false;
        }

        // Ưu tiên gửi qua Brevo HTTPS API (port 443) để không bị Railway chặn SMTP port 587
        String brevoApiKey = getBrevoApiKey();
        if (brevoApiKey != null && !brevoApiKey.trim().isEmpty()) {
            return sendViaBrevo(brevoApiKey.trim(), toEmail.trim(), subject, htmlContent);
        }

        final String user = getEmailUser();
        final String pass = getEmailPass();
        if (user.trim().isEmpty() || pass.trim().isEmpty()) {
            System.err.println("[MailUtil] Chua cau hinh EMAIL_USER/EMAIL_PASS hoac BREVO_API_KEY trong .env / bien moi truong!");
            return false;
        }
        final String host = getSmtpHost();
        final int port = getSmtpPort();

        Properties props = new Properties();
        props.put("mail.smtp.auth", "true");
        props.put("mail.smtp.starttls.enable", "true");
        props.put("mail.smtp.host", host);
        props.put("mail.smtp.port", String.valueOf(port));
        props.put("mail.smtp.ssl.protocols", "TLSv1.2");
        props.put("mail.smtp.connectiontimeout", "10000");
        props.put("mail.smtp.timeout", "10000");

        try {
            Session session = Session.getInstance(props, new Authenticator() {
                @Override
                protected PasswordAuthentication getPasswordAuthentication() {
                    return new PasswordAuthentication(user, pass);
                }
            });

            MimeMessage message = new MimeMessage(session);
            message.setFrom(new InternetAddress(user, "DUT Travel"));
            message.setRecipient(Message.RecipientType.TO, new InternetAddress(toEmail));
            message.setSubject(subject, "UTF-8");
            message.setContent(htmlContent, "text/html; charset=UTF-8");

            Transport.send(message);
            return true;
        } catch (Exception e) {
            System.err.println("[MailUtil] Loi khi gui email toi " + toEmail + ": " + e.getMessage());
            e.printStackTrace();
            return false;
        }
    }

    private static boolean sendViaBrevo(String apiKey, String toEmail, String subject, String htmlContent) {
        String senderEmail = getEmailUser();
        if (senderEmail == null || senderEmail.trim().isEmpty()) {
            System.err.println("[MailUtil] Chua cau hinh EMAIL_USER (email nguoi gui da xac minh tren Brevo)!");
            return false;
        }

        try {
            Map<String, Object> sender = new HashMap<>();
            sender.put("name", "DUT Travel");
            sender.put("email", senderEmail.trim());

            Map<String, Object> recipient = new HashMap<>();
            recipient.put("email", toEmail);

            Map<String, Object> payload = new HashMap<>();
            payload.put("sender", sender);
            payload.put("to", Collections.singletonList(recipient));
            payload.put("subject", subject);
            payload.put("htmlContent", htmlContent);

            byte[] jsonBytes = objectMapper.writeValueAsBytes(payload);

            URL url = new URL("https://api.brevo.com/v3/smtp/email");
            HttpURLConnection conn = (HttpURLConnection) url.openConnection();
            conn.setRequestMethod("POST");
            conn.setDoOutput(true);
            conn.setConnectTimeout(10000);
            conn.setReadTimeout(15000);
            conn.setRequestProperty("accept", "application/json");
            conn.setRequestProperty("content-type", "application/json; charset=UTF-8");
            conn.setRequestProperty("api-key", apiKey);

            try (OutputStream os = conn.getOutputStream()) {
                os.write(jsonBytes);
            }

            int status = conn.getResponseCode();
            if (status >= 200 && status < 300) {
                return true;
            }

            InputStream errStream = conn.getErrorStream() != null ? conn.getErrorStream() : conn.getInputStream();
            StringBuilder errBody = new StringBuilder();
            if (errStream != null) {
                try (BufferedReader br = new BufferedReader(new InputStreamReader(errStream, StandardCharsets.UTF_8))) {
                    String line;
                    while ((line = br.readLine()) != null) {
                        errBody.append(line);
                    }
                }
            }
            System.err.println("[MailUtil] Brevo API loi (" + status + ") khi gui toi " + toEmail + ": " + errBody);
            return false;
        } catch (Exception e) {
            System.err.println("[MailUtil] Loi khi goi Brevo API toi " + toEmail + ": " + e.getMessage());
            e.printStackTrace();
            return false;
        }
    }

    public static void sendMailAsync(String toEmail, String subject, String htmlContent) {
        new Thread(() -> {
            sendMail(toEmail, subject, htmlContent);
        }).start();
    }
}
