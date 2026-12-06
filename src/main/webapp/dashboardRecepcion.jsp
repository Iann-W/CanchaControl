<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="utez.edu.mx.canchacontrol.service.CanchaService" %>
<%@ page import="utez.edu.mx.canchacontrol.model.NodoReserva" %>
<%@ page import="utez.edu.mx.canchacontrol.model.NodoUsuario" %>
<%@ page import="java.util.List" %>
<%
  NodoUsuario usuario = CanchaService.sincronizarUsuario((NodoUsuario) session.getAttribute("usuarioActivo"));
  if (usuario == null || !"RECEPCION".equalsIgnoreCase(usuario.getRol())) {
    response.sendRedirect("login.jsp");
    return;
  }
  session.setAttribute("usuarioActivo", usuario);

  String ordenar = request.getParameter("ordenar");
  List<NodoReserva> reservas = CanchaService.obtenerTodasLasReservas(ordenar != null ? ordenar : "hora");
  List<NodoReserva> cola = CanchaService.obtenerTodaLaCola();

  String buscarId = request.getParameter("buscarId");
  boolean seBusco = (buscarId != null && !buscarId.trim().isEmpty());
  NodoReserva resultadoBinario = seBusco ? CanchaService.busquedaBinariaGlobalPorId(buscarId) : null;

  int pendientesCheckIn = 0;
  int enCurso = 0;
  for (NodoReserva r : reservas) {
    if ("Confirmada".equals(r.getEstado())) pendientesCheckIn++;
    if ("En curso (Check-In)".equals(r.getEstado())) enCurso++;
  }
%>
<!DOCTYPE html>
<html lang="es">
<head>
  <meta charset="UTF-8" />
  <title>CanchaControl · Recepción y Operación</title>
  <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700;800&display=swap" rel="stylesheet">
  <link rel="stylesheet" href="${pageContext.request.contextPath}/css/styles.css" />
</head>
<body>
  <aside class="sidebar">
    <a href="dashboardRecepcion.jsp" class="brand"><div class="brand-icon">CC</div><span>CanchaControl</span></a>
    <div class="sidebar-label">OPERACIÓN Y RECEPCIÓN</div>
    <nav class="nav-menu">
      <a href="#control-canchas" id="nav-canchas" class="nav-item active" onclick="activarVistaRecepcion('canchas')">📋 Control de Canchas</a>
      <a href="#cola-recepcion" id="nav-cola" class="nav-item" onclick="activarVistaRecepcion('cola')">⏳ Lista de Espera (<%= cola.size() %>)</a>
    </nav>
    <a href="AuthServlet?accion=logout" class="nav-item">🚪 Cerrar sesión</a>
  </aside>

  <div class="main">
    <header class="topbar">
      <strong>Módulo de Recepción (Check-In / Entrega de Equipo)</strong>
      <div>
        <span class="badge-wait" style="margin-right:8px;">RECEPCIÓN</span>
        <strong><%= usuario.getNombreCompleto() %></strong> · <span style="color:#64748B; font-size:0.82rem;"><%= usuario.getIdUsuario() %></span>
      </div>
    </header>

    <main class="content">
      <% if (request.getAttribute("mensaje") != null) { %>
        <div class="alert"><%= request.getAttribute("mensaje") %></div>
      <% } %>

      <section class="stats">
        <div class="stat-card"><small>Por Ingresar (Confirmadas)</small><h3><%= pendientesCheckIn %></h3></div>
        <div class="stat-card"><small>Jugando en Cancha (Check-In)</small><h3><%= enCurso %></h3></div>
        <div class="stat-card"><small>En Cola de Espera</small><h3><%= cola.size() %></h3></div>
      </section>

      <div class="card" id="control-canchas">
        <div style="display:flex; justify-content:space-between; align-items:center; flex-wrap:wrap; gap:12px;">
          <div>
            <h2>1. Control de Accesos y Entrega de Equipo</h2>
            <p style="color:#64748B; font-size:0.86rem;">Verifica el folio del cliente y registra entrada o salida de cancha</p>
          </div>
          <div style="display:flex; gap:8px; align-items:center; flex-wrap:wrap;">
            <a href="dashboardRecepcion.jsp?ordenar=hora" class="btn-sort <%= (ordenar == null || "hora".equals(ordenar)) ? "active" : "" %>">QuickSort: Horario</a>
            <a href="dashboardRecepcion.jsp?ordenar=precio" class="btn-sort <%= "precio".equals(ordenar) ? "active" : "" %>">QuickSort: Tarifa</a>
          </div>
        </div>

        <form method="GET" action="dashboardRecepcion.jsp" style="display:flex; gap:8px; align-items:center; margin-top:16px; flex-wrap:wrap;">
          <input type="text" name="buscarId" class="input-search" placeholder="Verificar folio (ej. RES-101)" value="<%= seBusco ? buscarId : "" %>" />
          <button type="submit" class="btn-search">Búsqueda Binaria</button>
          <% if (seBusco) { %>
            <a href="dashboardRecepcion.jsp" style="font-size:0.82rem; color:#64748B; text-decoration:none; margin-left:4px;">Limpiar</a>
          <% } %>
        </form>

        <% if (seBusco) { %>
          <% if (resultadoBinario != null) { %>
            <div class="search-box search-found">
              <strong>Folio verificado (Búsqueda Binaria):</strong>
              <strong><%= resultadoBinario.getIdReserva() %></strong> &middot;
              Titular: <%= resultadoBinario.getNombreCliente() %> (<%= resultadoBinario.getTelefono() %>) &middot;
              <%= resultadoBinario.getDeporte() %> - <%= resultadoBinario.getNombreCancha() %> &middot;
              <%= resultadoBinario.getFecha() %> (<%= resultadoBinario.getHoraInicio() %> - <%= resultadoBinario.getHoraFin() %>) &middot;
              <strong>Estado:</strong> <%= resultadoBinario.getEstado() %>
            </div>
          <% } else { %>
            <div class="search-box search-empty">
              Folio no encontrado en el sistema: <strong><%= buscarId %></strong>.
            </div>
          <% } %>
        <% } %>

        <table>
          <thead>
            <tr>
              <th>Folio</th>
              <th>Cliente / Contacto</th>
              <th>Deporte / Cancha</th>
              <th>Fecha y Horario</th>
              <th>Monto</th>
              <th>Estado</th>
              <th>Operación Mostrador</th>
            </tr>
          </thead>
          <tbody>
            <% if (reservas.isEmpty()) { %>
              <tr>
                <td colspan="7" style="text-align:center; padding: 28px; color: #64748B;">
                  No hay reservaciones programadas por el momento.
                </td>
              </tr>
            <% } else { %>
              <% for (NodoReserva r : reservas) { %>
                <tr>
                  <td><strong><%= r.getIdReserva() %></strong></td>
                  <td><%= r.getNombreCliente() %><br/><small style="color:#64748B;"><%= r.getTelefono() %></small></td>
                  <td><strong><%= r.getDeporte() %></strong><br/><small style="color:#64748B;"><%= r.getNombreCancha() %></small></td>
                  <td><%= r.getFecha() %><br/><small style="color:#64748B;"><%= r.getHoraInicio() %> - <%= r.getHoraFin() %></small></td>
                  <td>$<%= String.format("%.2f", r.getPrecioTotal()) %></td>
                  <td>
                    <% if ("Confirmada".equals(r.getEstado())) { %>
                      <span class="badge-ok">Confirmada</span>
                    <% } else if ("En curso (Check-In)".equals(r.getEstado())) { %>
                      <span class="badge-wait">En curso (Check-In)</span>
                    <% } else { %>
                      <span class="badge-cancel"><%= r.getEstado() %></span>
                    <% } %>
                  </td>
                  <td>
                    <% if ("Confirmada".equals(r.getEstado())) { %>
                      <form action="ReservaServlet" method="POST" style="display:inline;">
                        <input type="hidden" name="accion" value="checkin" />
                        <input type="hidden" name="idReserva" value="<%= r.getIdReserva() %>" />
                        <button type="submit" class="btn-primary">Dar Check-In</button>
                      </form>
                    <% } else if ("En curso (Check-In)".equals(r.getEstado())) { %>
                      <form action="ReservaServlet" method="POST" style="display:inline;">
                        <input type="hidden" name="accion" value="finalizar" />
                        <input type="hidden" name="idReserva" value="<%= r.getIdReserva() %>" />
                        <button type="submit" class="btn-search">Finalizar / Devolución</button>
                      </form>
                    <% } else { %>
                      <span style="color:#94A3B8; font-size:0.8rem;">Cerrado</span>
                    <% } %>
                  </td>
                </tr>
              <% } %>
            <% } %>
          </tbody>
        </table>
      </div>

      <div class="card" id="cola-recepcion">
        <div>
          <h2>2. Turnos en Cola de Espera (Consulta de Mostrador)</h2>
          <p style="color:#64748B; font-size:0.86rem;">Clientes en fila FIFO esperando liberación de horario.</p>
        </div>
        <table>
          <thead>
            <tr>
              <th>Folio</th>
              <th>Cliente</th>
              <th>Deporte / Cancha</th>
              <th>Fecha</th>
              <th>Horario</th>
              <th>Estado</th>
            </tr>
          </thead>
          <tbody>
            <% if (cola.isEmpty()) { %>
              <tr><td colspan="6" style="text-align:center; padding: 24px; color: #64748B;">Sin clientes en fila de espera.</td></tr>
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

  <script>
    function activarVistaRecepcion(seccion) {
      document.getElementById("nav-canchas").classList.remove("active");
      document.getElementById("nav-cola").classList.remove("active");

      if (seccion === "cola") {
        document.getElementById("nav-cola").classList.add("active");
        const cardCola = document.getElementById("cola-recepcion");
        cardCola.scrollIntoView({ behavior: "smooth", block: "start" });
        cardCola.style.borderColor = "#2563EB";
        setTimeout(() => { cardCola.style.borderColor = "#E2E8F0"; }, 1800);
      } else {
        document.getElementById("nav-canchas").classList.add("active");
        document.getElementById("control-canchas").scrollIntoView({ behavior: "smooth", block: "start" });
      }
    }
  </script>
</body>
</html>