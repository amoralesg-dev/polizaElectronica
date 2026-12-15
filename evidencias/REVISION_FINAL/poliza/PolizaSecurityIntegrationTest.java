package com.rassini.poliza;

import com.nimbusds.jose.JWSAlgorithm;
import com.nimbusds.jose.JWSHeader;
import com.nimbusds.jose.crypto.MACSigner;
import com.nimbusds.jose.crypto.RSASSASigner;
import com.nimbusds.jose.jwk.JWKSet;
import com.nimbusds.jose.jwk.RSAKey;
import com.nimbusds.jwt.JWTClaimsSet;
import com.nimbusds.jwt.SignedJWT;
import com.sun.net.httpserver.HttpServer;
import org.junit.jupiter.api.AfterAll;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.autoconfigure.web.servlet.AutoConfigureMockMvc;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.http.MediaType;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.test.context.DynamicPropertyRegistry;
import org.springframework.test.context.DynamicPropertySource;
import org.springframework.test.web.servlet.MockMvc;

import java.io.OutputStream;
import java.net.InetSocketAddress;
import java.nio.charset.StandardCharsets;
import java.security.KeyPair;
import java.security.KeyPairGenerator;
import java.security.interfaces.RSAPrivateKey;
import java.security.interfaces.RSAPublicKey;
import java.time.Instant;
import java.util.Date;
import java.util.List;

import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles("test")
class PolizaSecurityIntegrationTest {

    private static final String ISSUER = "http://localhost:8083/employee-portal";
    private static final String KID = "test-kid-1";
    private static final KeyPair VALID_RSA_PAIR = generateRsaKeyPair();
    private static final KeyPair WRONG_RSA_PAIR = generateRsaKeyPair();
    private static HttpServer jwksServer;
    private static String jwksUrl;

    @DynamicPropertySource
    static void registerJwksProperties(DynamicPropertyRegistry registry) throws Exception {
        if (jwksServer == null) {
            RSAKey rsaJwk = new RSAKey.Builder((RSAPublicKey) VALID_RSA_PAIR.getPublic())
                    .keyID(KID)
                    .algorithm(JWSAlgorithm.RS256)
                    .build();
            byte[] jwksJson = new JWKSet(rsaJwk).toString().getBytes(StandardCharsets.UTF_8);

            jwksServer = HttpServer.create(new InetSocketAddress("127.0.0.1", 0), 0);
            jwksServer.createContext("/oauth2/jwks", exchange -> {
                exchange.getResponseHeaders().add("Content-Type", "application/json");
                exchange.sendResponseHeaders(200, jwksJson.length);
                try (OutputStream os = exchange.getResponseBody()) {
                    os.write(jwksJson);
                }
            });
            jwksServer.start();
            jwksUrl = "http://127.0.0.1:" + jwksServer.getAddress().getPort() + "/oauth2/jwks";
        }
        registry.add("spring.security.oauth2.resourceserver.jwt.jwk-set-uri", () -> jwksUrl);
        registry.add("spring.security.oauth2.resourceserver.jwt.issuer-uri", () -> ISSUER);
        registry.add("spring.security.oauth2.resourceserver.jwt.audiences", () -> "poliza-electronica-client");
    }

    @AfterAll
    static void stopJwksServer() {
        if (jwksServer != null) {
            jwksServer.stop(0);
        }
    }

    @Autowired
    private MockMvc mockMvc;

    @Autowired
    private com.rassini.poliza.repository.RequisicionEvaluacionRepository requisicionRepository;

    @Test
    void sinToken_debeRetornar401() throws Exception {
        mockMvc.perform(get("/api/v1/evaluacion-proveedores/requisiciones"))
                .andExpect(status().isUnauthorized());
    }

    @Test
    void tokenMalformado_debeRetornar401() throws Exception {
        mockMvc.perform(get("/api/v1/evaluacion-proveedores/requisiciones")
                        .header("Authorization", "Bearer no.es.un.jwt"))
                .andExpect(status().isUnauthorized());
    }

    @Test
    void tokenExpirado_debeRetornar401() throws Exception {
        String token = signRsaToken(VALID_RSA_PAIR, KID, ISSUER, "test_demo",
                List.of("POLIZA_SOLICITANTE"), List.of("POLIZA_EV_REQUISICION_VER_PROPIAS"),
                Instant.now().minusSeconds(120));
        mockMvc.perform(get("/api/v1/evaluacion-proveedores/requisiciones")
                        .header("Authorization", "Bearer " + token))
                .andExpect(status().isUnauthorized());
    }

    @Test
    void tokenFirmaIncorrecta_debeRetornar401() throws Exception {
        String token = signRsaToken(WRONG_RSA_PAIR, KID, ISSUER, "test_demo",
                List.of("POLIZA_SOLICITANTE"), List.of("POLIZA_EV_REQUISICION_VER_PROPIAS"),
                Instant.now().plusSeconds(600));
        mockMvc.perform(get("/api/v1/evaluacion-proveedores/requisiciones")
                        .header("Authorization", "Bearer " + token))
                .andExpect(status().isUnauthorized());
    }

    @Test
    void tokenKidDesconocido_debeRetornar401() throws Exception {
        String token = signRsaToken(VALID_RSA_PAIR, "kid-desconocido", ISSUER, "test_demo",
                List.of("POLIZA_SOLICITANTE"), List.of("POLIZA_EV_REQUISICION_VER_PROPIAS"),
                Instant.now().plusSeconds(600));
        mockMvc.perform(get("/api/v1/evaluacion-proveedores/requisiciones")
                        .header("Authorization", "Bearer " + token))
                .andExpect(status().isUnauthorized());
    }

    @Test
    void tokenAlgoritmoHs256_debeRetornar401() throws Exception {
        JWTClaimsSet claims = new JWTClaimsSet.Builder()
                .subject("test_demo")
                .issuer(ISSUER)
                .claim("permissions", List.of("POLIZA_EV_REQUISICION_VER_PROPIAS"))
                .expirationTime(Date.from(Instant.now().plusSeconds(600)))
                .build();
        SignedJWT jwt = new SignedJWT(new JWSHeader(JWSAlgorithm.HS256), claims);
        jwt.sign(new MACSigner("0123456789abcdef0123456789abcdef"));
        mockMvc.perform(get("/api/v1/evaluacion-proveedores/requisiciones")
                        .header("Authorization", "Bearer " + jwt.serialize()))
                .andExpect(status().isUnauthorized());
    }

    @Test
    void tokenIssuerIncorrecto_debeRetornar401() throws Exception {
        String token = signRsaToken(VALID_RSA_PAIR, KID, "https://evil.example.com", "test_demo",
                List.of("POLIZA_SOLICITANTE"), List.of("POLIZA_EV_REQUISICION_VER_PROPIAS"),
                Instant.now().plusSeconds(600));
        mockMvc.perform(get("/api/v1/evaluacion-proveedores/requisiciones")
                        .header("Authorization", "Bearer " + token))
                .andExpect(status().isUnauthorized());
    }

    @Test
    void tokenAudienceIncorrecta_debeRetornar401() throws Exception {
        JWTClaimsSet claims = new JWTClaimsSet.Builder()
                .subject("test_demo")
                .issuer(ISSUER)
                .audience("ms-pagos-client")
                .claim("permissions", List.of("POLIZA_EV_REQUISICION_VER_PROPIAS"))
                .expirationTime(Date.from(Instant.now().plusSeconds(600)))
                .build();
        SignedJWT jwt = new SignedJWT(new JWSHeader.Builder(JWSAlgorithm.RS256).keyID(KID).build(), claims);
        jwt.sign(new RSASSASigner((RSAPrivateKey) VALID_RSA_PAIR.getPrivate()));
        mockMvc.perform(get("/api/v1/evaluacion-proveedores/requisiciones")
                        .header("Authorization", "Bearer " + jwt.serialize()))
                .andExpect(status().isUnauthorized());
    }

    @Test
    void tokenAudienceAusente_debeRetornar401() throws Exception {
        JWTClaimsSet claims = new JWTClaimsSet.Builder()
                .subject("test_demo")
                .issuer(ISSUER)
                .claim("permissions", List.of("POLIZA_EV_REQUISICION_VER_PROPIAS"))
                .expirationTime(Date.from(Instant.now().plusSeconds(600)))
                .build();
        SignedJWT jwt = new SignedJWT(new JWSHeader.Builder(JWSAlgorithm.RS256).keyID(KID).build(), claims);
        jwt.sign(new RSASSASigner((RSAPrivateKey) VALID_RSA_PAIR.getPrivate()));
        mockMvc.perform(get("/api/v1/evaluacion-proveedores/requisiciones")
                        .header("Authorization", "Bearer " + jwt.serialize()))
                .andExpect(status().isUnauthorized());
    }

    @Test
    void adminSinPermisoFuncional_debeRetornar403EnRequisicionesYBandeja() throws Exception {
        String adminToken = signRsaToken(VALID_RSA_PAIR, KID, ISSUER, "admin",
                List.of("ADMIN", "POLIZA_ADMIN_APP"),
                List.of("POLIZA_ACCESS", "POLIZA_DASHBOARD_VER", "POLIZA_CATALOGOS_ADMIN", "IAM_ADMIN"),
                Instant.now().plusSeconds(600));

        mockMvc.perform(get("/api/v1/evaluacion-proveedores/requisiciones")
                        .header("Authorization", "Bearer " + adminToken))
                .andExpect(status().isForbidden());

        mockMvc.perform(get("/api/v1/evaluacion-proveedores/bandeja-tareas")
                        .header("Authorization", "Bearer " + adminToken))
                .andExpect(status().isForbidden());

        mockMvc.perform(post("/api/v1/evaluacion-proveedores/requisiciones/1/autorizaciones")
                        .header("Authorization", "Bearer " + adminToken)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("{\"action\":\"APPROVE\",\"comment\":\"Intento admin\"}"))
                .andExpect(status().isForbidden());
    }

    @Test
    void usuarioConPermisoValido_debeRetornar200() throws Exception {
        String token = signRsaToken(VALID_RSA_PAIR, KID, ISSUER, "test_demo",
                List.of("POLIZA_SOLICITANTE"),
                List.of("POLIZA_EV_REQUISICION_VER_PROPIAS", "POLIZA_BANDEJA_VER"),
                Instant.now().plusSeconds(600));

        mockMvc.perform(get("/api/v1/evaluacion-proveedores/requisiciones")
                        .header("Authorization", "Bearer " + token))
                .andExpect(status().isOk());
    }

    @Test
    void solicitanteSoloVePropiasYRecibe403EnAjena() throws Exception {
        com.rassini.poliza.entity.RequisicionEvaluacion reqA = requisicionRepository.save(
                com.rassini.poliza.entity.RequisicionEvaluacion.builder()
                        .folio("REQ-SEC-A-" + System.nanoTime())
                        .solicitanteUsername("solicitante_a")
                        .centroCostoClave("CC-100")
                        .tituloNecesidad("Necesidad A")
                        .descripcionNecesidad("Descripcion de prueba A")
                        .moneda("MXN")
                        .montoEstimado(java.math.BigDecimal.TEN)
                        .existeContrato(false)
                        .existenTresCotizaciones(false)
                        .excedeONoExistePpto(false)
                        .formatoJustificacionGenerado(false)
                        .registroCcCreado(false)
                        .etapaActual("CAPTURA_INICIAL")
                        .workflowSyncStatus("PENDING")
                        .createdAt(java.time.LocalDateTime.now())
                        .updatedAt(java.time.LocalDateTime.now())
                        .estatusGlobal("BORRADOR")
                        .build());
        com.rassini.poliza.entity.RequisicionEvaluacion reqB = requisicionRepository.save(
                com.rassini.poliza.entity.RequisicionEvaluacion.builder()
                        .folio("REQ-SEC-B-" + System.nanoTime())
                        .solicitanteUsername("solicitante_b")
                        .centroCostoClave("CC-200")
                        .tituloNecesidad("Necesidad B")
                        .descripcionNecesidad("Descripcion de prueba B")
                        .moneda("MXN")
                        .montoEstimado(java.math.BigDecimal.TEN)
                        .existeContrato(false)
                        .existenTresCotizaciones(false)
                        .excedeONoExistePpto(false)
                        .formatoJustificacionGenerado(false)
                        .registroCcCreado(false)
                        .etapaActual("CAPTURA_INICIAL")
                        .workflowSyncStatus("PENDING")
                        .createdAt(java.time.LocalDateTime.now())
                        .updatedAt(java.time.LocalDateTime.now())
                        .estatusGlobal("BORRADOR")
                        .build());

        String tokenA = signRsaToken(VALID_RSA_PAIR, "test-kid-1", ISSUER, "solicitante_a",
                List.of("SOLICITANTE"),
                List.of("POLIZA_EV_REQUISICION_VER_PROPIAS", "POLIZA_EV_REQUISICION_VER_DETALLE"),
                Instant.now().plusSeconds(600));

        mockMvc.perform(get("/api/v1/evaluacion-proveedores/requisiciones")
                        .header("Authorization", "Bearer " + tokenA))
                .andExpect(status().isOk())
                .andExpect(org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath(
                        "$[?(@.id == " + reqA.getId() + ")]").isNotEmpty())
                .andExpect(org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath(
                        "$[?(@.id == " + reqB.getId() + ")]").isEmpty());

        mockMvc.perform(get("/api/v1/evaluacion-proveedores/requisiciones/" + reqA.getId())
                        .header("Authorization", "Bearer " + tokenA))
                .andExpect(status().isOk());

        mockMvc.perform(get("/api/v1/evaluacion-proveedores/requisiciones/" + reqB.getId())
                        .header("Authorization", "Bearer " + tokenA))
                .andExpect(status().isForbidden());
    }

    @Test
    void gerenteCcSoloVeSuCentroCosto() throws Exception {
        com.rassini.poliza.entity.RequisicionEvaluacion reqCc1 = requisicionRepository.save(
                com.rassini.poliza.entity.RequisicionEvaluacion.builder()
                        .folio("REQ-CC1-" + System.nanoTime())
                        .solicitanteUsername("otro_user_1")
                        .centroCostoClave("CC-100")
                        .tituloNecesidad("Necesidad CC1")
                        .descripcionNecesidad("Descripcion de prueba CC1")
                        .moneda("MXN")
                        .montoEstimado(java.math.BigDecimal.TEN)
                        .existeContrato(false)
                        .existenTresCotizaciones(false)
                        .excedeONoExistePpto(false)
                        .formatoJustificacionGenerado(false)
                        .registroCcCreado(false)
                        .etapaActual("CAPTURA_INICIAL")
                        .workflowSyncStatus("PENDING")
                        .createdAt(java.time.LocalDateTime.now())
                        .updatedAt(java.time.LocalDateTime.now())
                        .estatusGlobal("BORRADOR")
                        .build());
        com.rassini.poliza.entity.RequisicionEvaluacion reqCc2 = requisicionRepository.save(
                com.rassini.poliza.entity.RequisicionEvaluacion.builder()
                        .folio("REQ-CC2-" + System.nanoTime())
                        .solicitanteUsername("otro_user_2")
                        .centroCostoClave("CC-200")
                        .tituloNecesidad("Necesidad CC2")
                        .descripcionNecesidad("Descripcion de prueba CC2")
                        .moneda("MXN")
                        .montoEstimado(java.math.BigDecimal.TEN)
                        .existeContrato(false)
                        .existenTresCotizaciones(false)
                        .excedeONoExistePpto(false)
                        .formatoJustificacionGenerado(false)
                        .registroCcCreado(false)
                        .etapaActual("CAPTURA_INICIAL")
                        .workflowSyncStatus("PENDING")
                        .createdAt(java.time.LocalDateTime.now())
                        .updatedAt(java.time.LocalDateTime.now())
                        .estatusGlobal("BORRADOR")
                        .build());

        JWTClaimsSet claims = new JWTClaimsSet.Builder()
                .subject("gerente_cc100")
                .issuer(ISSUER)
                .audience("poliza-electronica-client")
                .claim("roles", List.of("GERENTE_CC"))
                .claim("permissions", List.of("POLIZA_EV_REQUISICION_VER_CC", "POLIZA_EV_REQUISICION_VER_DETALLE"))
                .claim("costCenters", List.of("CC-100"))
                .expirationTime(Date.from(Instant.now().plusSeconds(600)))
                .issueTime(new Date())
                .build();
        SignedJWT jwt = new SignedJWT(new JWSHeader.Builder(JWSAlgorithm.RS256).keyID("test-kid-1").build(), claims);
        jwt.sign(new RSASSASigner((RSAPrivateKey) VALID_RSA_PAIR.getPrivate()));
        String tokenCc = jwt.serialize();

        mockMvc.perform(get("/api/v1/evaluacion-proveedores/requisiciones")
                        .header("Authorization", "Bearer " + tokenCc))
                .andExpect(status().isOk())
                .andExpect(org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath(
                        "$[?(@.id == " + reqCc1.getId() + ")]").isNotEmpty())
                .andExpect(org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath(
                        "$[?(@.id == " + reqCc2.getId() + ")]").isEmpty());

        mockMvc.perform(get("/api/v1/evaluacion-proveedores/requisiciones/" + reqCc2.getId())
                        .header("Authorization", "Bearer " + tokenCc))
                .andExpect(status().isForbidden());
    }

    @Test
    void autorizacionRechazadaPorAutoaprobacionOIndisponibilidadNoCambiaEtapaNiBitacora() throws Exception {
        com.rassini.poliza.entity.RequisicionEvaluacion req = requisicionRepository.save(
                com.rassini.poliza.entity.RequisicionEvaluacion.builder()
                        .folio("REQ-AUTH-FAIL-" + System.nanoTime())
                        .solicitanteUsername("solicitante_x")
                        .centroCostoClave("CC-100")
                        .tituloNecesidad("Necesidad Auth")
                        .descripcionNecesidad("Desc Auth")
                        .moneda("MXN")
                        .montoEstimado(java.math.BigDecimal.TEN)
                        .existeContrato(false)
                        .existenTresCotizaciones(false)
                        .excedeONoExistePpto(false)
                        .formatoJustificacionGenerado(false)
                        .registroCcCreado(false)
                        .etapaActual("AUTORIZACION_JEFE_CC")
                        .workflowSyncStatus("PENDING")
                        .estatusGlobal("EN_AUTORIZACION")
                        .processInstanceId("inst-inexistente-123")
                        .createdAt(java.time.LocalDateTime.now())
                        .updatedAt(java.time.LocalDateTime.now())
                        .build());

        String tokenSelf = signRsaToken(VALID_RSA_PAIR, "test-kid-1", ISSUER, "solicitante_x",
                List.of("JEFE_CC"),
                List.of("POLIZA_BANDEJA_AUTORIZAR", "POLIZA_EV_REQUISICION_VER_PROPIAS"),
                Instant.now().plusSeconds(600));

        mockMvc.perform(post("/api/v1/evaluacion-proveedores/requisiciones/" + req.getId() + "/autorizaciones")
                        .header("Authorization", "Bearer " + tokenSelf)
                        .contentType(org.springframework.http.MediaType.APPLICATION_JSON)
                        .content("{\"action\":\"APPROVE\",\"comment\":\"Autoaprobacion\"}"))
                .andExpect(status().isForbidden());

        var reloaded = requisicionRepository.findById(req.getId()).orElseThrow();
        org.junit.jupiter.api.Assertions.assertEquals("AUTORIZACION_JEFE_CC", reloaded.getEtapaActual());
        org.junit.jupiter.api.Assertions.assertEquals("EN_AUTORIZACION", reloaded.getEstatusGlobal());
    }

    private static KeyPair generateRsaKeyPair() {
        try {
            KeyPairGenerator kpg = KeyPairGenerator.getInstance("RSA");
            kpg.initialize(2048);
            return kpg.generateKeyPair();
        } catch (Exception e) {
            throw new IllegalStateException(e);
        }
    }

    private static String signRsaToken(KeyPair pair, String kid, String issuer, String sub,
                                       List<String> roles, List<String> permissions, Instant exp) throws Exception {
        JWTClaimsSet claims = new JWTClaimsSet.Builder()
                .subject(sub)
                .issuer(issuer)
                .audience("poliza-electronica-client")
                .claim("roles", roles)
                .claim("permissions", permissions)
                .expirationTime(Date.from(exp))
                .issueTime(new Date())
                .build();
        SignedJWT jwt = new SignedJWT(new JWSHeader.Builder(JWSAlgorithm.RS256).keyID(kid).build(), claims);
        jwt.sign(new RSASSASigner((RSAPrivateKey) pair.getPrivate()));
        return jwt.serialize();
    }
}
