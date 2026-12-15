package com.rassini.poliza;

import com.rassini.poliza.dto.*;
import com.rassini.poliza.service.EvaluacionProveedoresService;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.autoconfigure.web.servlet.AutoConfigureMockMvc;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.http.MediaType;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.test.web.servlet.MockMvc;

import java.math.BigDecimal;
import java.util.List;

import static org.junit.jupiter.api.Assertions.*;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

@SpringBootTest(properties = "app.poliza.workflow.base-url=http://127.0.0.1:19999")
@AutoConfigureMockMvc
@ActiveProfiles("test")
class PolizaEvaluacionIntegrationTest {

    @Autowired
    private MockMvc mockMvc;

    @Autowired
    private EvaluacionProveedoresService service;

    @Test
    void flujoEvaluacionProveedores_cotizacionesExcepcionPresupuestoAutorizacionesYPdf() throws Exception {
        // 1. Verificar que no existe emisor paralelo de tokens (solo Authorization Server corporativo)
        mockMvc.perform(post("/api/v1/auth/session-token")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("{\"username\":\"salvador.cisneros\",\"role\":\"POLIZA_SOLICITANTE\",\"costCenterCode\":\"9079\"}"))
                .andExpect(status().isUnauthorized());

        // 2. Crear requisición sin contrato (además verifica que cuando ms-workflow no corre en el test unitario aislado, se guarda en Transactional Outbox)
        CrearRequisicionRequest reqDto = CrearRequisicionRequest.builder()
                .tituloNecesidad("Solución Integral SD-WAN CATO Grupo Rassini")
                .descripcionNecesidad("Conectividad segura SD-WAN y SASE para plantas Plymouth, Bypasa, Piedras Negras, Xalostoc y Frenos")
                .alcanceTecnico("Enlaces redundantes 25-100 Mbps SASE + Sockets X1500/X1600 en HA por 36 meses")
                .centroCostoClave("9079")
                .moneda("USD")
                .montoEstimado(new BigDecimal("500000.00"))
                .existeContrato(false)
                .build();

        org.springframework.security.core.context.SecurityContextHolder.getContext().setAuthentication(
                new org.springframework.security.authentication.UsernamePasswordAuthenticationToken(
                        "salvador.cisneros", null,
                        java.util.List.of(new org.springframework.security.core.authority.SimpleGrantedAuthority("POLIZA_EV_REQUISICION_VER_TODAS"))));

        RequisicionDetalleResponse detalle = service.crearRequisicionEIniciarFlujo(reqDto, "salvador.cisneros");
        Long reqId = detalle.getRequisicion().getId();
        assertNotNull(reqId);
        assertEquals("REQ-2026-0001", detalle.getRequisicion().getFolio());
        assertTrue("SYNCED".equals(detalle.getRequisicion().getWorkflowSyncStatus())
                || "PENDING_SYNC".equals(detalle.getRequisicion().getWorkflowSyncStatus()));

        // 3. Extraer datos de cotización PDF mediante el servicio de IA (probando con cotización Solcomp y Eclipse)
        ExtraccionDocumentoIADTO extSolcomp = service.extraerDatosPdf(new byte[0], "040926 - Solcomp - Propuesta Final SDWAN Rassini CATO  V3.pdf", "COTIZACION");
        assertEquals("SCI980512AB1", extSolcomp.getRfc());
        assertEquals(new BigDecimal("536977.00"), extSolcomp.getPrecio());

        // 4. Registrar 2 cotizaciones (< 3 para ejercitar la ruta de Justificación de Excepción)
        service.agregarCotizacion(reqId, RegistrarCotizacionRequest.builder()
                .proveedorNombre(extSolcomp.getProveedorNombre())
                .rfc(extSolcomp.getRfc())
                .archivoNombre(extSolcomp.getArchivoNombre())
                .moneda("USD")
                .precio(new BigDecimal("536977.00"))
                .montoIva(new BigDecimal("85916.32"))
                .tiempoEntrega(extSolcomp.getTiempoEntrega())
                .condicionesComerciales(extSolcomp.getCondicionesComerciales())
                .diasCredito(30)
                .cumplimientoFiscalLegal(extSolcomp.getCumplimientoFiscalLegal())
                .build(), "salvador.cisneros");

        service.agregarCotizacion(reqId, RegistrarCotizacionRequest.builder()
                .proveedorNombre("Fortia Technology Solutions S.A. de C.V.")
                .rfc("FTS140211MN8")
                .archivoNombre("Rassini PN propuesta de solucion Fortia 22_octubre_2026.pdf")
                .moneda("USD")
                .precio(new BigDecimal("580000.00"))
                .montoIva(new BigDecimal("92800.00"))
                .tiempoEntrega("6 semanas")
                .condicionesComerciales("Pago 30 días")
                .diasCredito(30)
                .cumplimientoFiscalLegal("Cumple")
                .build(), "salvador.cisneros");

        // 5. Registrar Justificación de Excepción (< 3 cotizaciones)
        detalle = service.registrarJustificacionExcepcion(reqId,
                "Únicamente existen 2 integradores certificados con cobertura binacional México-EE.UU. para los sitios de Rassini.",
                "salvador.cisneros");
        assertEquals("COMPLETA_DATOS_EVALUACION", detalle.getRequisicion().getEtapaActual());

        // 6. Completar Datos Técnicos y Generar Matriz Comparativa
        Long cot1Id = detalle.getCotizaciones().get(0).getId();
        Long cot2Id = detalle.getCotizaciones().get(1).getId();

        detalle = service.completarDatosTecnicosYGenerarMatriz(reqId, List.of(
                CompletarDatosTecnicosRequest.builder()
                        .cotizacionId(cot1Id)
                        .calidadTecnica(96)
                        .capacidadOperativa(95)
                        .experiencia(98)
                        .garantia("Soporte 7x24 durante 36 meses sin límite de eventos")
                        .build(),
                CompletarDatosTecnicosRequest.builder()
                        .cotizacionId(cot2Id)
                        .calidadTecnica(82)
                        .capacidadOperativa(80)
                        .experiencia(85)
                        .garantia("Garantía estándar 12 meses")
                        .build()
        ), "salvador.cisneros");

        assertEquals("SELECCIONA_PARTIDA_PPTO", detalle.getRequisicion().getEtapaActual());
        assertEquals(cot1Id, detalle.getRequisicion().getCotizacionSeleccionadaId());

        // 7. Seleccionar Partida Presupuestal (el monto $536,977 excede el disponible de $450,000 -> activa Autorización Especial)
        Long partidaId = service.listarPartidasPresupuestales("9079").get(0).getId();
        detalle = service.seleccionarPartidaPresupuestal(reqId, SeleccionarPartidaPptoRequest.builder()
                .partidaPresupuestalId(partidaId)
                .cotizacionSeleccionadaId(cot1Id)
                .justificacionSeleccion("Mejor propuesta técnica y económica global a 36 meses")
                .build(), "salvador.cisneros");

        assertTrue(detalle.getRequisicion().getExcedeONoExistePpto());
        assertEquals("AUTORIZACION_ESPECIAL", detalle.getRequisicion().getEtapaActual());

        // 8. Sin ms-workflow disponible, la autorización debe rechazarse sin simular transiciones locales (H08)
        org.junit.jupiter.api.Assertions.assertThrows(RuntimeException.class, () -> service.ejecutarAutorizacion(reqId,
                EjecutarAutorizacionRequest.builder().action("APPROVE").comment("Excepción presupuestal aprobada").build(),
                "elena.torres", "ROLE_ESPECIAL"));
        assertEquals("AUTORIZACION_ESPECIAL", service.obtenerDetalleRequisicion(reqId).getRequisicion().getEtapaActual());

        // 9. Generar y validar PDF de Justificación de Proveedor
        byte[] pdfBytes = service.descargarFormatoJustificacionPdf(reqId);
        assertNotNull(pdfBytes);
        assertTrue(pdfBytes.length > 500);
    }
}
