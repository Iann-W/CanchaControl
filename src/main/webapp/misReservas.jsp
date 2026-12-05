<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="utez.edu.mx.canchacontrol.service.CanchaService" %>
<%@ page import="utez.edu.mx.canchacontrol.model.NodoReserva" %>
<%@ page import="utez.edu.mx.canchacontrol.model.NodoUsuario" %>
<%@ page import="java.util.List" %>
<%
  NodoUsuario usuario = (NodoUsuario) session.getAttribute("usuarioActivo");
  if (usuario == null) {
    response.sendRedirect("login.jsp");
    return;
  }
  String ordenar = request.getParameter("ordenar");
  List<NodoReserva> lista = CanchaService.obtenerReservasDeUsuario(usuario.getIdUsuario(), ordenar);
  List<NodoReserva> cola = CanchaService.obtenerColaDeUsuario(usuario.getIdUsuario());
%>
<!DOCTYPE html>
<html lang="es">
<head>
  <meta charset="UTF-8" />
  <title>CanchaControl · Mis Reservas</title>
  <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700;800&display=swap" rel="stylesheet">
  <style>
    * { margin: 0; padding: 0; box-sizing: border-box; font-family: 'Inter', sans-serif; }
    body { background: #F8FAFC; color: #0F172A; display: flex; min-height: 100vh; }
    .sidebar { width: 250px; background: #0D172A; color: #FFF; padding: 24px 16px; display: flex; flex-direction: column; }
    .brand { display: flex; align-items: center; gap: 12px; color: #FFF; text-decoration: none; font-weight: 700; font-size: 1.15rem; margin-bottom: 28px; padding: 0 8px; }
    .brand-icon { width: 36px; height: 36px; background: #2563EB; border-radius: 9px; display: flex; align-items: center; justify-content: center; }
    .sidebar-label { font-size: 0.68rem; font-weight: 700; color: #64748B; padding: 0 12px; margin-bottom: 10px; }
    .nav-menu { display: flex; flex-direction: column; gap: 4px; flex: 1; }
    .nav-item { display: flex; align-items: center; gap: 12px; padding: 11px 14px; border-radius: 10px; color: #94A3B8; text-decoration: none; font-size: 0.9rem; font-weight: 500; }
    .nav-item.active { background: #2563EB; color: #FFF; font-weight: 600; }
    .main { flex: 1; display: flex; flex-direction: column; }
    .topbar { background: #FFF; border-bottom: 1px solid #E2E8F0; padding: 14px 32px; display: flex; justify-content: space-between; align-items: center; }
    .content { padding: 28px 32px; max-width: 1180px; }
    .card { background: #FFF; border: 1px solid #E2E8F0; border-radius: 16px; padding: 24px; overflow-x: auto; margin-bottom: 24px; }
    table { width: 100%; border-collapse: collapse; margin-top: 14px; font-size: 0.88rem; }
    th, td { text-align: left; padding: 13px 12px; border-bottom: 1px solid #E2E8F0; }
    th { color: #64748B; font-size: 0.78rem; text-transform: uppercase; }
    .badge-ok { background: #DCFCE7; color: #15803D; padding: 4px 10px; border-radius: 999px; font-weight: 600; font-size: 0.78rem; }
    .badge-cancel { background: #FEE2E2; color: #B91C1C; padding: 4px 10px; border-radius: 999px; font-weight: 600; font-size: 0.78rem; }
    .badge-wait { background: #FEF3C7; color: #B45309; padding: 4px 10px; border-radius: 999px; font-weight: 600; font-size: 0.78rem; }
    .btn-cancel { background: #EF4444; color: #FFF; border: none; padding: 6px 12px; border-radius: 8px; cursor: pointer; font-size: 0.8rem; font-weight: 600; }
    .btn-sort { background: #EFF6FF; color: #2563EB; border: 1px solid #BFDBFE; padding: 7px 12px; border-radius: 8px; text-decoration: none; font-size: 0.8rem; font-weight: 600; }
    .btn-sort.active { background: #2563EB; color: #FFF; }
    .alert { background: #DCFCE7; color: #15803D; padding: 12px 16px; border-radius: 10px; margin-bottom: 16px; font-weight: 500; }
  </style>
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
      <strong>Mis Reservaciones (Lista Simple + Cola FIFO + QuickSort)</strong>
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
            <p style="color:#64748B; font-size:0.86rem;">Nodos asociados a tu cuenta e implementación de QuickSort</p>
          </div>
          <div style="display:flex; gap:8px; align-items:center;">
            <a href="misReservas.jsp" class="btn-sort <%= (ordenar == null) ? "active" : "" %>">Orden Inserción</a>
            <a href="misReservas.jsp?ordenar=hora" class="btn-sort <%= "hora".equals(ordenar) ? "active" : "" %>">QuickSort: Horario</a>
            <a href="misReservas.jsp?ordenar=precio" class="btn-sort <%= "precio".equals(ordenar) ? "active" : "" %>">QuickSort: Precio</a>
            <a href="reservarCancha.jsp" style="background:#2563EB; color:#FFF; padding:8px 14px; border-radius:8px; text-decoration:none; font-weight:600; font-size:0.84rem;">+ Nueva</a>
          </div>
        </div>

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
              <th>Acción</th>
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
                      <form action="ReservaServlet" method="POST" style="display:inline;">
                        <input type="hidden" name="accion" value="cancelar" />
                        <input type="hidden" name="idReserva" value="<%= r.getIdReserva() %>" />
                        <button type="submit" class="btn-cancel">Cancelar</button>
                      </form>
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