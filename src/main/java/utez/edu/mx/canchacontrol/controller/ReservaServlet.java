package utez.edu.mx.canchacontrol.controller;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import utez.edu.mx.canchacontrol.model.Cancha;
import utez.edu.mx.canchacontrol.model.NodoReserva;
import utez.edu.mx.canchacontrol.model.NodoUsuario;
import utez.edu.mx.canchacontrol.service.CanchaService;

import java.io.IOException;
import java.time.LocalDate;

@WebServlet(name = "ReservaServlet", urlPatterns = {"/ReservaServlet"})
public class ReservaServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        HttpSession session = request.getSession(false);
        NodoUsuario usuario = (session != null) ? CanchaService.sincronizarUsuario((NodoUsuario) session.getAttribute("usuarioActivo")) : null;

        if (usuario == null) {
            response.sendRedirect("login.jsp");
            return;
        }
        session.setAttribute("usuarioActivo", usuario);

        boolean esAdmin = "ADMIN".equalsIgnoreCase(usuario.getRol());
        boolean esRecepcion = "RECEPCION".equalsIgnoreCase(usuario.getRol());
        String vistaDestino = esAdmin ? "dashboardAdmin.jsp" : (esRecepcion ? "dashboardRecepcion.jsp" : "misReservas.jsp");
        String accion = request.getParameter("accion");

        // 0A. CREAR NUEVA CANCHA (EXCLUSIVO ADMINISTRADOR)
        if ("crearCancha".equals(accion) && esAdmin) {
            try {
                String deporte = request.getParameter("deporte");
                String nombre = request.getParameter("nombre");
                String sede = request.getParameter("sede");
                double precioHora = Double.parseDouble(request.getParameter("precioHora"));

                Cancha nueva = CanchaService.registrarNuevaCancha(deporte, nombre, sede, precioHora);
                request.setAttribute("mensaje", "Cancha registrada exitosamente: " + nueva.getNombre() + " (" + nueva.getIdCancha() + ") a $" + String.format("%.2f", nueva.getPrecioHora()) + "/hr.");
            } catch (Exception e) {
                request.setAttribute("mensaje", "Error al registrar la cancha: verifica los datos ingresados.");
            }
            request.getRequestDispatcher("dashboardAdmin.jsp").forward(request, response);
            return;
        }

        // 0B. EDITAR CANCHA EXISTENTE (EXCLUSIVO ADMINISTRADOR)
        if ("editarCancha".equals(accion) && esAdmin) {
            try {
                String idCancha = request.getParameter("idCancha");
                String deporte = request.getParameter("deporte");
                String nombre = request.getParameter("nombre");
                String sede = request.getParameter("sede");
                double precioHora = Double.parseDouble(request.getParameter("precioHora"));

                boolean editada = CanchaService.editarCancha(idCancha, deporte, nombre, sede, precioHora);
                if (editada) {
                    request.setAttribute("mensaje", "Cancha " + idCancha + " actualizada correctamente.");
                }
            } catch (Exception e) {
                request.setAttribute("mensaje", "Error al actualizar la cancha.");
            }
            request.getRequestDispatcher("dashboardAdmin.jsp").forward(request, response);
            return;
        }

        // 0C. ELIMINAR CANCHA DEL CATÁLOGO (EXCLUSIVO ADMINISTRADOR)
        if ("eliminarCancha".equals(accion) && esAdmin) {
            String idCancha = request.getParameter("idCancha");
            boolean eliminada = CanchaService.eliminarCancha(idCancha);
            if (eliminada) {
                request.setAttribute("mensaje", "Cancha " + idCancha + " eliminada del catálogo activo.");
            }
            request.getRequestDispatcher("dashboardAdmin.jsp").forward(request, response);
            return;
        }

        // 1A. CANCELAR RESERVACIÓN Y DESENCOLAR SIGUIENTE EN ESPERA (FIFO)
        if ("cancelar".equals(accion)) {
            String idReserva = request.getParameter("idReserva");
            NodoReserva cancelada = CanchaService.getListaReservas().buscarReserva(idReserva);

            if (cancelada != null && (esAdmin || cancelada.getIdCliente().equals(usuario.getIdUsuario()))) {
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
                    request.setAttribute("mensaje", "La reservación " + idReserva + " fue cancelada y la cancha quedó disponible.");
                }
            }
            request.getRequestDispatcher(vistaDestino).forward(request, response);
            return;
        }

        // 1B. CHECK-IN / ENTREGA DE CANCHA Y EQUIPO (ROL RECEPCIÓN / TRABAJADOR)
        if ("checkin".equals(accion) && (esRecepcion || esAdmin)) {
            String idReserva = request.getParameter("idReserva");
            NodoReserva reserva = CanchaService.getListaReservas().buscarReserva(idReserva);
            if (reserva != null && "Confirmada".equals(reserva.getEstado())) {
                reserva.setEstado("En curso (Check-In)");
                request.setAttribute("mensaje", "Check-In registrado para " + idReserva + ". Cancha y equipo entregados al cliente.");
            }
            request.getRequestDispatcher(vistaDestino).forward(request, response);
            return;
        }

        // 1C. FINALIZAR TURNO Y DEVOLUCIÓN DE EQUIPO (ROL RECEPCIÓN / TRABAJADOR)
        if ("finalizar".equals(accion) && (esRecepcion || esAdmin)) {
            String idReserva = request.getParameter("idReserva");
            NodoReserva reserva = CanchaService.getListaReservas().buscarReserva(idReserva);
            if (reserva != null && "En curso (Check-In)".equals(reserva.getEstado())) {
                reserva.setEstado("Finalizada");
                request.setAttribute("mensaje", "Turno " + idReserva + " finalizado y equipo recibido conforme.");
            }
            request.getRequestDispatcher(vistaDestino).forward(request, response);
            return;
        }

        // 1D. MODIFICAR RESERVACIÓN EXISTENTE (UPDATE DEL CRUD)
        if ("actualizar".equals(accion)) {
            String idReserva = request.getParameter("idReserva");
            try {
                NodoReserva existente = CanchaService.getListaReservas().buscarReserva(idReserva);
                if (existente == null || (!esAdmin && !existente.getIdCliente().equals(usuario.getIdUsuario()))) {
                    response.sendRedirect(vistaDestino);
                    return;
                }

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

                if (LocalDate.parse(fecha).isBefore(LocalDate.now())) {
                    request.setAttribute("mensaje", "No puedes reagendar a una fecha pasada.");
                    request.setAttribute("tipoMensaje", "error");
                    request.getRequestDispatcher("editarReserva.jsp?idReserva=" + idReserva).forward(request, response);
                    return;
                }

                if (horaFin.compareTo(horaInicio) <= 0) {
                    request.setAttribute("mensaje", "La hora de finalización debe ser mayor a la hora de inicio.");
                    request.setAttribute("tipoMensaje", "error");
                    request.getRequestDispatcher("editarReserva.jsp?idReserva=" + idReserva).forward(request, response);
                    return;
                }

                boolean actualizada = CanchaService.getListaReservas().actualizarReserva(
                        idReserva, nombreCompleto, telefono, deporte, idCancha,
                        (nombreCancha != null && !nombreCancha.isEmpty()) ? nombreCancha : idCancha,
                        fecha, horaInicio, horaFin, personas, precioTotal
                );

                if (actualizada) {
                    request.setAttribute("mensaje", "¡Reservación " + idReserva + " actualizada con éxito!");
                    request.getRequestDispatcher(vistaDestino).forward(request, response);
                } else {
                    request.setAttribute("mensaje", "El nuevo horario elegido ya está ocupado por otra reservación.");
                    request.setAttribute("tipoMensaje", "error");
                    request.getRequestDispatcher("editarReserva.jsp?idReserva=" + idReserva).forward(request, response);
                }
            } catch (Exception e) {
                request.setAttribute("mensaje", "Error al modificar la reservación: " + e.getMessage());
                request.setAttribute("tipoMensaje", "error");
                request.getRequestDispatcher("editarReserva.jsp?idReserva=" + idReserva).forward(request, response);
            }
            return;
        }

        // 2A. CONFIRMAR INGRESO A LA COLA DE ESPERA (CUANDO EL USUARIO ACEPTÓ)
        if ("confirmarCola".equals(accion)) {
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
                NodoReserva reservaEnCola = new NodoReserva(
                        nuevoId, usuario.getIdUsuario(), nombreCompleto, telefono,
                        deporte, idCancha,
                        (nombreCancha != null && !nombreCancha.isEmpty()) ? nombreCancha : idCancha,
                        fecha, horaInicio, horaFin, personas, precioTotal, "En espera (Cola FIFO)"
                );

                CanchaService.getColaEspera().encolar(reservaEnCola);
                request.setAttribute("mensaje", "¡Listo! Tu solicitud (" + nuevoId + ") quedó formada en la Cola de Espera (FIFO). Si se desocupa la cancha, se te asignará automáticamente.");
                request.getRequestDispatcher(vistaDestino).forward(request, response);
            } catch (Exception e) {
                request.setAttribute("mensaje", "Error al encolar: " + e.getMessage());
                request.setAttribute("tipoMensaje", "error");
                request.getRequestDispatcher("reservarCancha.jsp").forward(request, response);
            }
            return;
        }

        // 2B. CREAR NUEVA RESERVACIÓN ASOCIADA AL USUARIO LOGUEADO
        try {
            String nombreCompleto = request.getParameter("nombreCompleto");
            String telefono = request.getParameter("telefono");
            String deporte = request.getParameter("deporte");
            String idCancha = request.getParameter("idCancha");
            String nombreCancha = request.getParameter("nombreCancha");
            String fecha = request.getParameter("fecha");
            String horaInicio = request.getParameter("horaInicio");
            String horaFin = request.getParameter("horaFin");

            if (LocalDate.parse(fecha).isBefore(LocalDate.now())) {
                request.setAttribute("mensaje", "No puedes reservar en una fecha anterior a hoy.");
                request.setAttribute("tipoMensaje", "error");
                request.getRequestDispatcher("reservarCancha.jsp").forward(request, response);
                return;
            }

            if (horaFin.compareTo(horaInicio) <= 0) {
                request.setAttribute("mensaje", "Horario inválido: la hora final (" + horaFin + ") debe ser posterior a la hora de inicio (" + horaInicio + ").");
                request.setAttribute("tipoMensaje", "error");
                request.getRequestDispatcher("reservarCancha.jsp").forward(request, response);
                return;
            }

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
                request.setAttribute("mensaje", "¡Reservación " + nuevoId + " confirmada!");
                request.getRequestDispatcher(vistaDestino).forward(request, response);
            } else {
                request.setAttribute("horarioOcupado", true);
                request.setAttribute("pendienteReserva", nuevaReserva);
                request.setAttribute("mensaje", "La cancha " + nuevaReserva.getNombreCancha() + " ya está reservada el " + fecha + " de " + horaInicio + " a " + horaFin + ".");
                request.setAttribute("tipoMensaje", "error");
                request.getRequestDispatcher("reservarCancha.jsp").forward(request, response);
            }
        } catch (Exception e) {
            request.setAttribute("mensaje", "Error al procesar la reservación: " + e.getMessage());
            request.setAttribute("tipoMensaje", "error");
            request.getRequestDispatcher("reservarCancha.jsp").forward(request, response);
        }
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        HttpSession session = request.getSession(false);
        NodoUsuario usuario = (session != null) ? CanchaService.sincronizarUsuario((NodoUsuario) session.getAttribute("usuarioActivo")) : null;
        if (usuario != null && "ADMIN".equalsIgnoreCase(usuario.getRol())) {
            request.getRequestDispatcher("dashboardAdmin.jsp").forward(request, response);
        } else if (usuario != null && "RECEPCION".equalsIgnoreCase(usuario.getRol())) {
            request.getRequestDispatcher("dashboardRecepcion.jsp").forward(request, response);
        } else {
            request.getRequestDispatcher("misReservas.jsp").forward(request, response);
        }
    }
}