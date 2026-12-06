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
  if ("ADMIN".equalsIgnoreCase(usuario.getRol())) {
    response.sendRedirect("dashboardAdmin.jsp");
    return;
  } else if ("RECEPCION".equalsIgnoreCase(usuario.getRol())) {
    response.sendRedirect("dashboardRecepcion.jsp");
    return;
  }

  List<NodoReserva> misReservas = CanchaService.obtenerReservasDeUsuario(usuario.getIdUsuario(), null);
  String[] deportes = CanchaService.getDeportes();
  String primerNombre = usuario.getNombreCompleto().split(" ")[0];
%>
<!DOCTYPE html>
<html lang="es">
<head>
  <meta charset="UTF-8" />
  <title>CanchaControl · Inicio</title>
  <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700;800&display=swap" rel="stylesheet">
  <link rel="stylesheet" href="${pageContext.request.contextPath}/css/styles.css" />
</head>
<body>
  <aside class="sidebar">
    <a href="dashboardCliente.jsp" class="brand"><div class="brand-icon">CC</div><span>CanchaControl</span></a>
    <div class="sidebar-label">ESPACIO DEL CLIENTE</div>
    <nav class="nav-menu">
      <a href="dashboardCliente.jsp" class="nav-item active">🏠 Inicio</a>
      <a href="reservarCancha.jsp" class="nav-item">⊞ Reservar cancha</a>
      <a href="misReservas.jsp" class="nav-item">📅 Mis reservas</a>
    </nav>

    <div class="help-box">
      <span>❓</span>
      <h4>¿Necesitas ayuda?</h4>
      <p>Estamos aquí para que solo pienses en jugar.</p>
      <a href="javascript:void(0)" onclick="document.getElementById('avisoSoporte').style.display='flex'">Contactar soporte &rarr;</a>
    </div>

    <a href="AuthServlet?accion=logout" class="nav-item">🚪 Cerrar sesión</a>
  </aside>

  <div class="main">
    <header class="topbar">
      <strong>Inicio</strong>
      <div><strong><%= usuario.getNombreCompleto() %></strong> · <span style="color:#64748B; font-size:0.82rem;"><%= usuario.getIdUsuario() %></span></div>
    </header>

    <main class="content">
      <div id="avisoSoporte" class="alert" style="display:none; justify-content:space-between; align-items:center;">
        <span>📞 <strong>Atención a Clientes CanchaControl:</strong> Tel. 777 000 0000 · Correo: soporte@canchacontrol.com (Horario 08:00 a 21:00 hrs).</span>
        <button type="button" onclick="this.parentElement.style.display='none'" class="btn-sort">Cerrar</button>
      </div>

      <div style="margin-bottom:20px;">
        <h1 style="font-size:1.75rem;">¡Hola, <%= primerNombre %>! 👋</h1>
        <p style="color:#64748B;">Tu cancha está lista. Aquí tienes el resumen de tu cuenta.</p>
      </div>

      <section class="hero-banner">
        <div>
          <span style="color:#60A5FA; font-size:0.74rem; font-weight:700;">RESERVAS EN MEMORIA (TAD LISTARESERVAS)</span>
          <h2 style="font-size:1.5rem; margin:8px 0;">¿Listo para tu próximo partido?</h2>
          <p style="color:#94A3B8; font-size:0.9rem;">Consulta disponibilidad en tiempo real y evita traslapes de horario.</p>
        </div>
        <a href="reservarCancha.jsp" class="btn-blue">+ Reservar una cancha &rarr;</a>
      </section>

      <section class="stats">
        <div class="stat-card"><small>Mis Reservaciones</small><h3><%= misReservas.size() %></h3></div>
        <div class="stat-card"><small>Deportes en Arreglo</small><h3><%= deportes.length %></h3></div>
        <div class="stat-card"><small>Sedes Activas</small><h3><%= CanchaService.getCatalogoCanchas().size() %></h3></div>
      </section>

      <section class="card">
        <h3>Catálogo de deportes (Arreglo fijo en memoria)</h3>
        <div class="chips">
          <% for (String dep : deportes) { %>
            <span class="chip"><%= dep %></span>
          <% } %>
        </div>
      </section>
    </main>
  </div>
</body>
</html>