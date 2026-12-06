<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="utez.edu.mx.canchacontrol.service.CanchaService" %>
<%@ page import="utez.edu.mx.canchacontrol.model.NodoReserva" %>
<%@ page import="utez.edu.mx.canchacontrol.model.NodoUsuario" %>
<%@ page import="java.util.List" %>
<%
  NodoUsuario usuario = CanchaService.sincronizarUsuario((NodoUsuario) session.getAttribute("usuarioActivo"));
  if (usuario == null) {
    response.sendRedirect("login.jsp");
    return;
  }
  session.setAttribute("usuarioActivo", usuario);

  String ordenar = request.getParameter("ordenar");
  List<NodoReserva> lista = CanchaService.obtenerReservasDeUsuario(usuario.getIdUsuario(), ordenar);
  List<NodoReserva> cola = CanchaService.obtenerColaDeUsuario(usuario.getIdUsuario());

  String buscarId = request.getParameter("buscarId");
  boolean seBusco = (buscarId != null && !buscarId.trim().isEmpty());
  NodoReserva resultadoBinario = seBusco ? CanchaService.busquedaBinariaPorId(usuario.getIdUsuario(), buscarId) : null;
%>
<!DOCTYPE html>
<html lang="es">
<head>
  <meta charset="UTF-8" />
  <title>CanchaControl · Mis Reservas</title>
  <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700;800&display=swap" rel="stylesheet">
  <link rel="stylesheet" href="${pageContext.request.contextPath}/css/styles.css" />
</head>
<body>
  <aside class="sidebar">
    <a href="dashboardCliente.jsp" class="brand"><div class="brand-icon">CC</div><span>CanchaControl</span></a>
    <div class="sidebar-label">ESPACIO DEL CLIENTE</div>
    <nav class="nav-menu">
      <a href="dashboardCliente.jsp" class="nav-item">🏠 Inicio</a>
      <a href="reservarCancha.jsp" class="nav-item">⊞ Reservar cancha</a>
      <a href="misReservas.jsp" class="nav-item active">📅 Mis reservas</a>
    </nav>
    <a href="AuthServlet?accion=logout" class="nav-item">🚪 Cerrar sesión</a>
  </aside>

  <div class="main">
    <header class="topbar">
      <strong>Mis Reservaciones (Lista Simple + Cola FIFO + QuickSort + Búsqueda Binaria)</strong>
      <div><strong><%= usuario.getNombreCompleto() %></strong> · <span style="color:#64748B; font-size:0.82rem;"><%= usuario.getIdUsuario() %></span></div>
    </header>
    <main class="content">
      <% if (request.getAttribute("mensaje") != null) { %>
        <div class="alert"><%= request.getAttribute("mensaje") %></div>
      <% } %>

      <div class="card">
        <div style="display:flex; justify-content:space-between; align-items:center; flex-wrap:wrap; gap:12px;">
          <div>
            <h2>1. Mis Reservaciones (TAD ListaReservas)</h2>
            <p style="color:#64748B; font-size:0.86rem;">Nodos asociados a tu cuenta · Ordenamiento QuickSort y Búsqueda Binaria</p>
          </div>
          <div style="display:flex; gap:8px; align-items:center; flex-wrap:wrap;">
            <a href="misReservas.jsp" class="btn-sort <%= (ordenar == null) ? "active" : "" %>">Orden Inserción</a>
            <a href="misReservas.jsp?ordenar=hora" class="btn-sort <%= "hora".equals(ordenar) ? "active" : "" %>">QuickSort: Horario</a>
            <a href="misReservas.jsp?ordenar=precio" class="btn-sort <%= "precio".equals(ordenar) ? "active" : "" %>">QuickSort: Precio</a>
            <a href="reservarCancha.jsp" style="background:#2563EB; color:#FFF; padding:8px 14px; border-radius:8px; text-decoration:none; font-weight:600; font-size:0.84rem;">+ Nueva</a>
          </div>
        </div>

        <form method="GET" action="misReservas.jsp" style="display:flex; gap:8px; align-items:center; margin-top:16px; flex-wrap:wrap;">
          <input type="text" name="buscarId" class="input-search" placeholder="Buscar por ID (ej. RES-101)" value="<%= seBusco ? buscarId : "" %>" />
          <button type="submit" class="btn-search">Búsqueda Binaria</button>
          <% if (seBusco) { %>
            <a href="misReservas.jsp" style="font-size:0.82rem; color:#64748B; text-decoration:none; margin-left:4px;">Limpiar filtro</a>
          <% } %>
        </form>

        <% if (seBusco) { %>
          <% if (resultadoBinario != null) { %>
            <div class="search-box search-found">
              <strong>Nodo encontrado (Búsqueda Binaria):</strong>
              <strong><%= resultadoBinario.getIdReserva() %></strong> &middot;
              <%= resultadoBinario.getDeporte() %> (<%= resultadoBinario.getNombreCancha() %>) &middot;
              <%= resultadoBinario.getFecha() %> (<%= resultadoBinario.getHoraInicio() %> - <%= resultadoBinario.getHoraFin() %>) &middot;
              $<%= String.format("%.2f", resultadoBinario.getPrecioTotal()) %> &middot;
              <strong>Estado:</strong> <%= resultadoBinario.getEstado() %>
            </div>
          <% } else { %>
            <div class="search-box search-empty">
              No se encontró ninguna reservación tuya con el ID <strong><%= buscarId %></strong>.
            </div>
          <% } %>
        <% } %>

        <table>
          <thead>
            <tr>
              <th>ID Nodo</th>
              <th>Responsable</th>
              <th>Deporte / Cancha</th>
              <th>Fecha</th>
              <th>Horario</th>
              <th>Total</th>
              <th>Estado</th>
              <th>Acciones (CRUD)</th>
            </tr>
          </thead>
          <tbody>
            <% if (lista.isEmpty()) { %>
              <tr>
                <td colspan="8" style="text-align:center; padding: 28px; color: #64748B;">
                  Aún no tienes reservaciones registradas en tu cuenta.
                </td>
              </tr>
            <% } else { %>
              <% for (NodoReserva r : lista) { %>
                <tr>
                  <td><strong><%= r.getIdReserva() %></strong></td>
                  <td><%= r.getNombreCliente() %><br/><small style="color:#64748B;"><%= r.getTelefono() %></small></td>
                  <td><strong><%= r.getDeporte() %></strong><br/><small style="color:#64748B;"><%= r.getNombreCancha() %></small></td>
                  <td><%= r.getFecha() %></td>
                  <td><%= r.getHoraInicio() %> - <%= r.getHoraFin() %></td>
                  <td>$<%= String.format("%.2f", r.getPrecioTotal()) %></td>
                  <td>
                    <span class="<%= "Confirmada".equals(r.getEstado()) ? "badge-ok" : "badge-cancel" %>">
                      <%= r.getEstado() %>
                    </span>
                  </td>
                  <td>
                    <% if ("Confirmada".equals(r.getEstado())) { %>
                      <div style="display:flex; gap:6px; flex-wrap:wrap;">
                        <a href="editarReserva.jsp?idReserva=<%= r.getIdReserva() %>" class="btn-search" style="text-decoration:none; font-size:0.78rem; padding:6px 10px;">Modificar</a>
                        <form action="ReservaServlet" method="POST" style="display:inline;">
                          <input type="hidden" name="accion" value="cancelar" />
                          <input type="hidden" name="idReserva" value="<%= r.getIdReserva() %>" />
                          <button type="submit" class="btn-cancel">Cancelar</button>
                        </form>
                      </div>
                    <% } else { %>
                      <span style="color:#94A3B8; font-size:0.8rem;">—</span>
                    <% } %>
                  </td>
                </tr>
              <% } %>
            <% } %>
          </tbody>
        </table>
      </div>

      <div class="card">
        <div>
          <h2>2. Mis Turnos en Lista de Espera (TAD ColaEspera - FIFO)</h2>
          <p style="color:#64748B; font-size:0.86rem;">Si reservaste un horario ocupado por otra cuenta, subirás automáticamente cuando se libere.</p>
        </div>

        <table>
          <thead>
            <tr>
              <th>ID Nodo</th>
              <th>Responsable</th>
              <th>Deporte / Cancha</th>
              <th>Fecha</th>
              <th>Horario Solicitado</th>
              <th>Estado</th>
            </tr>
          </thead>
          <tbody>
            <% if (cola.isEmpty()) { %>
              <tr>
                <td colspan="6" style="text-align:center; padding: 24px; color: #64748B;">
                  No tienes solicitudes en cola de espera.
                </td>
              </tr>
            <% } else { %>
              <% for (NodoReserva c : cola) { %>
                <tr>
                  <td><strong><%= c.getIdReserva() %></strong></td>
                  <td><%= c.getNombreCliente() %><br/><small style="color:#64748B;"><%= c.getTelefono() %></small></td>
                  <td><strong><%= c.getDeporte() %></strong><br/><small style="color:#64748B;"><%= c.getNombreCancha() %></small></td>
                  <td><%= c.getFecha() %></td>
                  <td><%= c.getHoraInicio() %> - <%= c.getHoraFin() %></td>
                  <td><span class="badge-wait"><%= c.getEstado() %></span></td>
                </tr>
              <% } %>
            <% } %>
          </tbody>
        </table>
      </div>
    </main>
  </div>
</body>
</html>