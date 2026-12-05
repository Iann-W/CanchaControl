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
    .content { padding: 28px 32px; max-width: 1120px; }
    .hero-banner { background: #0D172A; color: #FFF; border-radius: 18px; padding: 32px; display: flex; justify-content: space-between; align-items: center; margin-bottom: 24px; }
    .btn-blue { background: #2563EB; color: #FFF; padding: 12px 20px; border-radius: 10px; text-decoration: none; font-weight: 600; font-size: 0.9rem; }
    .stats { display: grid; grid-template-columns: repeat(3, 1fr); gap: 18px; margin-bottom: 24px; }
    .stat-card { background: #FFF; border: 1px solid #E2E8F0; border-radius: 14px; padding: 20px; }
    .stat-card small { color: #64748B; font-size: 0.82rem; }
    .stat-card h3 { font-size: 1.65rem; margin-top: 6px; }
    .card { background: #FFF; border: 1px solid #E2E8F0; border-radius: 16px; padding: 24px; }
    .chips { display: flex; gap: 10px; margin-top: 12px; }
    .chip { background: #EFF6FF; color: #2563EB; padding: 8px 16px; border-radius: 999px; font-weight: 600; font-size: 0.85rem; }
  </style>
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
    <a href="AuthServlet?accion=logout" class="nav-item">🚪 Cerrar sesión</a>
  </aside>

  <div class="main">
    <header class="topbar">
      <strong>Inicio</strong>
      <div><strong><%= usuario.getNombreCompleto() %></strong> · <span style="color:#64748B; font-size:0.82rem;"><%= usuario.getIdUsuario() %></span></div>
    </header>

    <main class="content">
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
        <div class="stat-card"><small>Sedes Activas</small><h3>3</h3></div>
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