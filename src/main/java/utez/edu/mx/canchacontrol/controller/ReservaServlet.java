package utez.edu.mx.canchacontrol.controller;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import utez.edu.mx.canchacontrol.model.NodoReserva;
import utez.edu.mx.canchacontrol.model.NodoUsuario;
import utez.edu.mx.canchacontrol.service.CanchaService;

import java.io.IOException;

@WebServlet(name = "ReservaServlet", urlPatterns = {"/ReservaServlet"})
public class ReservaServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        HttpSession session = request.getSession(false);
        NodoUsuario usuario = (session != null) ? (NodoUsuario) session.getAttribute("usuarioActivo") : null;

        if (usuario == null) {
            response.sendRedirect("login.jsp");
            return;
        }

        String accion = request.getParameter("accion");

        // 1. CANCELAR RESERVACIÓN Y DESENCOLAR SIGUIENTE EN ESPERA (FIFO)
        if ("cancelar".equals(accion)) {
            String idReserva = request.getParameter("idReserva");
            NodoReserva cancelada = CanchaService.getListaReservas().buscarReserva(idReserva);

            if (cancelada != null && cancelada.getIdCliente().equals(usuario.getIdUsuario())) {
                CanchaService.getListaReservas().cancelarReserva(idReserva);

                NodoReserva siguienteEnCola = CanchaService.getColaEspera().desencolarCompatible(
                        cancelada.getIdCancha(),
                        cancelada.getFecha(),
                        cancelada.getHoraInicio(),
                        cancelada.getHoraFin()
                );

                if (siguienteEnCola != null) {
                    siguienteEnCola.setEstado("Confirmada");
                    CanchaService.getListaReservas().agregarReserva(siguienteEnCola);
                    request.setAttribute("mensaje", "Se canceló " + idReserva + " y se promovió automáticamente el turno en espera (" + siguienteEnCola.getIdReserva() + ").");
                } else {
                    request.setAttribute("mensaje", "La reservación " + idReserva + " fue cancelada en tu cuenta.");
                }
            }
            request.getRequestDispatcher("misReservas.jsp").forward(request, response);
            return;
        }

        // 2. CREAR NUEVA RESERVACIÓN ASOCIADA AL USUARIO LOGUEADO
        try {
            String nombreCompleto = request.getParameter("nombreCompleto");
            String telefono = request.getParameter("telefono");
            String deporte = request.getParameter("deporte");
            String idCancha = request.getParameter("idCancha");
            String nombreCancha = request.getParameter("nombreCancha");
            String fecha = request.getParameter("fecha");
            String horaInicio = request.getParameter("horaInicio");
            String horaFin = request.getParameter("horaFin");

            int personas = Integer.parseInt(request.getParameter("personas"));
            double precioTotal = Double.parseDouble(request.getParameter("precioTotal"));
            String nuevoId = CanchaService.getListaReservas().generarSiguienteId();

            NodoReserva nuevaReserva = new NodoReserva(
                    nuevoId, usuario.getIdUsuario(), nombreCompleto, telefono,
                    deporte, idCancha,
                    (nombreCancha != null && !nombreCancha.isEmpty()) ? nombreCancha : idCancha,
                    fecha, horaInicio, horaFin, personas, precioTotal, "Confirmada"
            );

            boolean registrada = CanchaService.getListaReservas().agregarReserva(nuevaReserva);

            if (registrada) {
                request.setAttribute("mensaje", "¡Reservación " + nuevoId + " confirmada en tu cuenta!");
                request.getRequestDispatcher("misReservas.jsp").forward(request, response);
            } else {
                CanchaService.getColaEspera().encolar(nuevaReserva);
                request.setAttribute("mensaje", "Horario ocupado por otro usuario: tu solicitud (" + nuevoId + ") entró en la Cola de Espera (FIFO).");
                request.getRequestDispatcher("misReservas.jsp").forward(request, response);
            }
        } catch (Exception e) {
            request.setAttribute("mensaje", "Error al procesar la reservación: " + e.getMessage());
            request.setAttribute("tipoMensaje", "error");
            request.getRequestDispatcher("reservarCancha.jsp").forward(request, response);
        }
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        request.getRequestDispatcher("misReservas.jsp").forward(request, response);
    }
}