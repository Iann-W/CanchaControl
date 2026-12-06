<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="utez.edu.mx.canchacontrol.service.CanchaService" %>
<%@ page import="utez.edu.mx.canchacontrol.model.NodoReserva" %>
<%@ page import="utez.edu.mx.canchacontrol.model.NodoUsuario" %>
<%@ page import="utez.edu.mx.canchacontrol.model.Cancha" %>
<%@ page import="java.util.List" %>
<%
  NodoUsuario usuario = CanchaService.sincronizarUsuario((NodoUsuario) session.getAttribute("usuarioActivo"));
  if (usuario == null || !"ADMIN".equalsIgnoreCase(usuario.getRol())) {
    response.sendRedirect("login.jsp");
    return;
  }
  session.setAttribute("usuarioActivo", usuario);

  String ordenar = request.getParameter("ordenar");
  List<NodoReserva> todasReservas = CanchaService.obtenerTodasLasReservas(ordenar);
  List<NodoReserva> todaCola = CanchaService.obtenerTodaLaCola();
  List<NodoUsuario> todosUsuarios = CanchaService.getListaUsuarios().mostrarUsuarios();
  List<Cancha> todasCanchas = CanchaService.getCatalogoCanchas();

  String buscarId = request.getParameter("buscarId");
  boolean seBusco = (buscarId != null && !buscarId.trim().isEmpty());
  NodoReserva resultadoBinario = seBusco ? CanchaService.busquedaBinariaGlobalPorId(buscarId) : null;

  double ingresosTotales = 0;
  int confirmadasCount = 0;
  for (NodoReserva r : todasReservas) {
    if ("Confirmada".equals(r.getEstado())) {
      ingresosTotales += r.getPrecioTotal();
      confirmadasCount++;
    }
  }
%>
<!DOCTYPE html>
<html lang="es">
<head>
  <meta charset="UTF-8" />
  <title>CanchaControl · Panel Administrador</title>
  <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700;800&display=swap" rel="stylesheet">
  <link rel="stylesheet" href="${pageContext.request.contextPath}/css/styles.css" />
</head>
<body>
  <aside class="sidebar">
    <a href="dashboardAdmin.jsp" class="brand"><div class="brand-icon">CC</div><span>CanchaControl</span></a>
    <div class="sidebar-label">ADMINISTRACIÓN</div>
    <nav class="nav-menu">
      <a href="dashboardAdmin.jsp" class="nav-item active">🛡️ Panel General</a>
      <a href="#reservas" class="nav-item">📅 Todas las Reservas</a>
      <a href="#cola" class="nav-item">⏳ Cola de Espera</a>
      <a href="#usuarios" class="nav-item">👥 Usuarios</a>
      <a href="#canchas" class="nav-item">🏟️ Gestión de Canchas</a>
    </nav>
    <a href="AuthServlet?accion=logout" class="nav-item">🚪 Cerrar sesión</a>
  </aside>

  <div class="main">
    <header class="topbar">
      <strong>Panel de Administrador (Control Global de Estructuras)</strong>
      <div>
        <span class="badge-ok" style="margin-right:8px;">ADMIN</span>
        <strong><%= usuario.getNombreCompleto() %></strong> · <span style="color:#64748B; font-size:0.82rem;"><%= usuario.getIdUsuario() %></span>
      </div>
    </header>

    <main class="content">
      <% if (request.getAttribute("mensaje") != null) { %>
        <div class="alert"><%= request.getAttribute("mensaje") %></div>
      <% } %>

      <section class="stats">
        <div class="stat-card"><small>Reservas Confirmadas</small><h3><%= confirmadasCount %></h3></div>
        <div class="stat-card"><small>Turnos en Cola FIFO</small><h3><%= todaCola.size() %></h3></div>
        <div class="stat-card"><small>Ingresos Activos</small><h3>$<%= String.format("%.2f", ingresosTotales) %></h3></div>
      </section>

      <div class="card" id="reservas">
        <div style="display:flex; justify-content:space-between; align-items:center; flex-wrap:wrap; gap:12px;">
          <div>
            <h2>1. Reservaciones Globales (TAD ListaReservas)</h2>
            <p style="color:#64748B; font-size:0.86rem;">Control total de canchas · Ordenamiento QuickSort y Búsqueda Binaria Global</p>
          </div>
          <div style="display:flex; gap:8px; align-items:center; flex-wrap:wrap;">
            <a href="dashboardAdmin.jsp" class="btn-sort <%= (ordenar == null) ? "active" : "" %>">Orden Inserción</a>
            <a href="dashboardAdmin.jsp?ordenar=hora" class="btn-sort <%= "hora".equals(ordenar) ? "active" : "" %>">QuickSort: Horario</a>
            <a href="dashboardAdmin.jsp?ordenar=precio" class="btn-sort <%= "precio".equals(ordenar) ? "active" : "" %>">QuickSort: Precio</a>
          </div>
        </div>

        <form method="GET" action="dashboardAdmin.jsp" style="display:flex; gap:8px; align-items:center; margin-top:16px; flex-wrap:wrap;">
          <input type="text" name="buscarId" class="input-search" placeholder="Buscar ID global (ej. RES-101)" value="<%= seBusco ? buscarId : "" %>" />
          <button type="submit" class="btn-search">Búsqueda Binaria</button>
          <% if (seBusco) { %>
            <a href="dashboardAdmin.jsp" style="font-size:0.82rem; color:#64748B; text-decoration:none; margin-left:4px;">Limpiar filtro</a>
          <% } %>
        </form>

        <% if (seBusco) { %>
          <% if (resultadoBinario != null) { %>
            <div class="search-box search-found">
              <strong>Nodo encontrado (Búsqueda Binaria Global):</strong>
              <strong><%= resultadoBinario.getIdReserva() %></strong> &middot;
              Cliente: <%= resultadoBinario.getNombreCliente() %> (<%= resultadoBinario.getIdCliente() %>) &middot;
              <%= resultadoBinario.getDeporte() %> (<%= resultadoBinario.getNombreCancha() %>) &middot;
              <%= resultadoBinario.getFecha() %> (<%= resultadoBinario.getHoraInicio() %> - <%= resultadoBinario.getHoraFin() %>) &middot;
              <strong>Estado:</strong> <%= resultadoBinario.getEstado() %>
            </div>
          <% } else { %>
            <div class="search-box search-empty">
              No existe ninguna reservación en el sistema con el ID <strong><%= buscarId %></strong>.
            </div>
          <% } %>
        <% } %>

        <table>
          <thead>
            <tr>
              <th>ID Nodo</th>
              <th>Cliente (ID)</th>
              <th>Deporte / Cancha</th>
              <th>Fecha</th>
              <th>Horario</th>
              <th>Total</th>
              <th>Estado</th>
              <th>Acción Admin</th>
            </tr>
          </thead>
          <tbody>
            <% if (todasReservas.isEmpty()) { %>
              <tr>
                <td colspan="8" style="text-align:center; padding: 28px; color: #64748B;">
                  No hay reservaciones registradas en el sistema.
                </td>
              </tr>
            <% } else { %>
              <% for (NodoReserva r : todasReservas) { %>
                <tr>
                  <td><strong><%= r.getIdReserva() %></strong></td>
                  <td><%= r.getNombreCliente() %><br/><small style="color:#64748B;"><%= r.getIdCliente() %> · <%= r.getTelefono() %></small></td>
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
                        <button type="submit" class="btn-cancel">Liberar Cancha</button>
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

      <div class="card" id="cola">
        <div>
          <h2>2. Cola de Espera Global (TAD ColaEspera - FIFO)</h2>
          <p style="color:#64748B; font-size:0.86rem;">Turnos en espera ordenados por orden de llegada. Al liberar una cancha arriba, el primero compatible sube automáticamente.</p>
        </div>
        <table>
          <thead>
            <tr>
              <th>ID Nodo</th>
              <th>Cliente</th>
              <th>Deporte / Cancha</th>
              <th>Fecha</th>
              <th>Horario</th>
              <th>Estado</th>
            </tr>
          </thead>
          <tbody>
            <% if (todaCola.isEmpty()) { %>
              <tr><td colspan="6" style="text-align:center; padding: 24px; color: #64748B;">La cola de espera está vacía.</td></tr>
            <% } else { %>
              <% for (NodoReserva c : todaCola) { %>
                <tr>
                  <td><strong><%= c.getIdReserva() %></strong></td>
                  <td><%= c.getNombreCliente() %><br/><small style="color:#64748B;"><%= c.getIdCliente() %></small></td>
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

      <div class="card" id="usuarios">
        <div>
          <h2>3. Usuarios Registrados (TAD ListaUsuarios)</h2>
          <p style="color:#64748B; font-size:0.86rem;">Todos los usuarios registrados inician como Cliente. Desde aquí puedes promoverlos a Trabajador (Recepción).</p>
        </div>
        <table>
          <thead>
            <tr>
              <th>ID Usuario</th>
              <th>Nombre Completo</th>
              <th>Correo</th>
              <th>Teléfono</th>
              <th>Rol Actual</th>
              <th>Gestión de Rol</th>
            </tr>
          </thead>
          <tbody>
            <% for (NodoUsuario u : todosUsuarios) { %>
              <tr>
                <td><strong><%= u.getIdUsuario() %></strong></td>
                <td><%= u.getNombreCompleto() %></td>
                <td><%= u.getCorreo() %></td>
                <td><%= u.getTelefono() %></td>
                <td>
                  <% if ("ADMIN".equalsIgnoreCase(u.getRol())) { %>
                    <span class="badge-ok">ADMIN</span>
                  <% } else if ("RECEPCION".equalsIgnoreCase(u.getRol())) { %>
                    <span class="badge-wait">RECEPCION (Trabajador)</span>
                  <% } else { %>
                    <span class="badge-sort">CLIENTE</span>
                  <% } %>
                </td>
                <td>
                  <% if ("CLIENTE".equalsIgnoreCase(u.getRol())) { %>
                    <form action="AuthServlet" method="POST" style="display:inline;">
                      <input type="hidden" name="accion" value="cambiarRol" />
                      <input type="hidden" name="idUsuario" value="<%= u.getIdUsuario() %>" />
                      <input type="hidden" name="nuevoRol" value="RECEPCION" />
                      <button type="submit" class="btn-primary">Hacer Trabajador</button>
                    </form>
                  <% } else if ("RECEPCION".equalsIgnoreCase(u.getRol())) { %>
                    <form action="AuthServlet" method="POST" style="display:inline;">
                      <input type="hidden" name="accion" value="cambiarRol" />
                      <input type="hidden" name="idUsuario" value="<%= u.getIdUsuario() %>" />
                      <input type="hidden" name="nuevoRol" value="CLIENTE" />
                      <button type="submit" class="btn-cancel">Regresar a Cliente</button>
                    </form>
                  <% } else { %>
                    <span style="color:#94A3B8; font-size:0.8rem;">Protegido</span>
                  <% } %>
                </td>
              </tr>
            <% } %>
          </tbody>
        </table>
      </div>

      <div class="card" id="canchas">
        <div>
          <h2>4. Catálogo y Gestión de Canchas (CRUD)</h2>
          <p style="color:#64748B; font-size:0.86rem;">Crea, edita o elimina canchas en memoria; los cambios se reflejan de inmediato en las reservas de los clientes.</p>
        </div>

        <form action="ReservaServlet" method="POST" style="display:grid; grid-template-columns: repeat(auto-fit, minmax(180px, 1fr)); gap:12px; margin-top:16px; align-items:end;">
          <input type="hidden" name="accion" value="crearCancha" />
          <div class="form-group">
            <label>Deporte *</label>
            <select name="deporte" required>
              <option value="Fútbol">⚽ Fútbol</option>
              <option value="Básquetbol">🏀 Básquetbol</option>
              <option value="Tenis">🎾 Tenis</option>
            </select>
          </div>
          <div class="form-group">
            <label>Nombre de la cancha *</label>
            <input type="text" name="nombre" placeholder="Ej. Cancha Sur (Fútbol 7)" required />
          </div>
          <div class="form-group">
            <label>Sede / Características *</label>
            <input type="text" name="sede" placeholder="Ej. Zona Sur · Techada" required />
          </div>
          <div class="form-group">
            <label>Tarifa por hora (MXN) *</label>
            <input type="number" name="precioHora" min="50" step="10" placeholder="Ej. 450" required />
          </div>
          <button type="submit" class="btn-primary" style="height:42px;">+ Registrar Cancha</button>
        </form>

        <table>
          <thead>
            <tr>
              <th>ID Cancha</th>
              <th>Deporte</th>
              <th>Nombre</th>
              <th>Sede / Características</th>
              <th>Tarifa / Hora</th>
              <th>Acciones</th>
            </tr>
          </thead>
          <tbody>
            <% for (Cancha can : todasCanchas) {
                 String formId = "edit-" + can.getIdCancha(); %>
              <tr>
                <form id="<%= formId %>" action="ReservaServlet" method="POST">
                  <input type="hidden" name="accion" value="editarCancha" />
                  <input type="hidden" name="idCancha" value="<%= can.getIdCancha() %>" />
                </form>
                <td><strong><%= can.getIdCancha() %></strong></td>
                <td>
                  <select form="<%= formId %>" name="deporte" style="padding:6px 8px; border:1px solid #CBD5E1; border-radius:6px;">
                    <option value="Fútbol" <%= "Fútbol".equalsIgnoreCase(can.getDeporte()) ? "selected" : "" %>>Fútbol</option>
                    <option value="Básquetbol" <%= "Básquetbol".equalsIgnoreCase(can.getDeporte()) ? "selected" : "" %>>Básquetbol</option>
                    <option value="Tenis" <%= "Tenis".equalsIgnoreCase(can.getDeporte()) ? "selected" : "" %>>Tenis</option>
                  </select>
                </td>
                <td>
                  <input form="<%= formId %>" type="text" name="nombre" value="<%= can.getNombre() %>" required style="width:100%; padding:6px 8px; border:1px solid #CBD5E1; border-radius:6px;" />
                </td>
                <td>
                  <input form="<%= formId %>" type="text" name="sede" value="<%= can.getSede() %>" required style="width:100%; padding:6px 8px; border:1px solid #CBD5E1; border-radius:6px;" />
                </td>
                <td>
                  <input form="<%= formId %>" type="number" name="precioHora" min="50" step="10" value="<%= (int) can.getPrecioHora() %>" required style="width:95px; padding:6px 8px; border:1px solid #CBD5E1; border-radius:6px;" />
                </td>
                <td>
                  <div style="display:flex; gap:6px; flex-wrap:wrap;">
                    <button form="<%= formId %>" type="submit" class="btn-search" style="padding:6px 10px; font-size:0.78rem;">Guardar</button>
                    <form action="ReservaServlet" method="POST" style="display:inline;" onsubmit="return confirm('¿Eliminar esta cancha del catálogo?');">
                      <input type="hidden" name="accion" value="eliminarCancha" />
                      <input type="hidden" name="idCancha" value="<%= can.getIdCancha() %>" />
                      <button type="submit" class="btn-cancel" style="padding:6px 10px; font-size:0.78rem;">Eliminar</button>
                    </form>
                  </div>
                </td>
              </tr>
            <% } %>
          </tbody>
        </table>
      </div>
    </main>
  </div>
</body>
</html>