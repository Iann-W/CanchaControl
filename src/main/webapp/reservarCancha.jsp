<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" isELIgnored="true" %>
<%@ page import="utez.edu.mx.canchacontrol.model.NodoUsuario" %>
<%
  NodoUsuario usuario = (NodoUsuario) session.getAttribute("usuarioActivo");
  if (usuario == null) {
    response.sendRedirect("login.jsp");
    return;
  }
%>
<!DOCTYPE html>
<html lang="es">
<head>
  <meta charset="UTF-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1.0" />
  <title>CanchaControl · Reservar cancha</title>
  <link rel="preconnect" href="https://fonts.googleapis.com">
  <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
  <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700;800&display=swap" rel="stylesheet">
  <style>
    :root {
      --sidebar-bg: #0D172A;
      --sidebar-hover: #172540;
      --blue-primary: #2563EB;
      --blue-hover: #1D4ED8;
      --blue-soft: #EFF6FF;
      --bg-page: #F8FAFC;
      --bg-white: #FFFFFF;
      --text-main: #0F172A;
      --text-muted: #64748B;
      --border-light: #E2E8F0;
      --green-bg: #DCFCE7;
      --green-text: #15803D;
      --red-bg: #FEE2E2;
      --red-text: #B91C1C;
    }

    * {
      margin: 0;
      padding: 0;
      box-sizing: border-box;
      font-family: 'Inter', -apple-system, BlinkMacSystemFont, sans-serif;
    }

    body {
      background-color: var(--bg-page);
      color: var(--text-main);
      display: flex;
      min-height: 100vh;
    }

    .sidebar {
      width: 250px;
      background-color: var(--sidebar-bg);
      color: #FFFFFF;
      display: flex;
      flex-direction: column;
      padding: 24px 16px;
      flex-shrink: 0;
    }

    .brand {
      display: flex;
      align-items: center;
      gap: 12px;
      padding: 0 8px;
      margin-bottom: 28px;
      text-decoration: none;
      color: #FFFFFF;
      font-weight: 700;
      font-size: 1.15rem;
    }

    .brand-icon {
      width: 36px;
      height: 36px;
      background-color: var(--blue-primary);
      border-radius: 9px;
      display: flex;
      align-items: center;
      justify-content: center;
    }

    .sidebar-label {
      font-size: 0.68rem;
      font-weight: 700;
      letter-spacing: 0.08em;
      color: #64748B;
      text-transform: uppercase;
      padding: 0 12px;
      margin-bottom: 10px;
    }

    .nav-menu {
      display: flex;
      flex-direction: column;
      gap: 4px;
      flex: 1;
    }

    .nav-item {
      display: flex;
      align-items: center;
      gap: 12px;
      padding: 11px 14px;
      border-radius: 10px;
      color: #94A3B8;
      text-decoration: none;
      font-size: 0.9rem;
      font-weight: 500;
      transition: all 0.2s;
    }

    .nav-item:hover {
      background-color: var(--sidebar-hover);
      color: #FFFFFF;
    }

    .nav-item.active {
      background-color: var(--blue-primary);
      color: #FFFFFF;
      font-weight: 600;
    }

    .help-box {
      background-color: rgba(255, 255, 255, 0.05);
      border: 1px solid rgba(255, 255, 255, 0.08);
      border-radius: 14px;
      padding: 16px;
      margin-bottom: 16px;
    }

    .help-box h4 {
      font-size: 0.85rem;
      margin: 8px 0 4px;
      color: #FFFFFF;
    }

    .help-box p {
      font-size: 0.76rem;
      color: #94A3B8;
      line-height: 1.4;
      margin-bottom: 10px;
    }

    .help-box a {
      font-size: 0.78rem;
      color: #60A5FA;
      text-decoration: none;
      font-weight: 600;
    }

    .logout-link {
      display: flex;
      align-items: center;
      gap: 12px;
      padding: 10px 14px;
      color: #94A3B8;
      text-decoration: none;
      font-size: 0.88rem;
      font-weight: 500;
    }

    .logout-link:hover {
      color: #FFFFFF;
    }

    .main-wrapper {
      flex: 1;
      display: flex;
      flex-direction: column;
    }

    .topbar {
      background-color: var(--bg-white);
      border-bottom: 1px solid var(--border-light);
      padding: 14px 32px;
      display: flex;
      justify-content: space-between;
      align-items: center;
    }

    .topbar-title {
      font-weight: 700;
      font-size: 0.98rem;
    }

    .user-profile {
      display: flex;
      align-items: center;
      gap: 16px;
    }

    .user-info {
      display: flex;
      align-items: center;
      gap: 10px;
      text-align: right;
    }

    .user-name {
      font-size: 0.85rem;
      font-weight: 600;
      display: block;
    }

    .user-role {
      font-size: 0.75rem;
      color: var(--text-muted);
    }

    .content {
      padding: 28px 32px;
      max-width: 1180px;
      width: 100%;
    }

    .page-header {
      margin-bottom: 24px;
    }

    .page-header h1 {
      font-size: 1.75rem;
      font-weight: 800;
      letter-spacing: -0.02em;
    }

    .page-header p {
      color: var(--text-muted);
      font-size: 0.92rem;
      margin-top: 4px;
    }

    .alert {
      padding: 14px 18px;
      border-radius: 12px;
      margin-bottom: 20px;
      font-size: 0.9rem;
      font-weight: 500;
      display: flex;
      align-items: center;
      gap: 10px;
    }

    .alert-success {
      background-color: var(--green-bg);
      color: var(--green-text);
      border: 1px solid #BBF7D0;
    }

    .alert-error {
      background-color: var(--red-bg);
      color: var(--red-text);
      border: 1px solid #FECACA;
    }

    .booking-grid {
      display: grid;
      grid-template-columns: 1.55fr 0.85fr;
      gap: 24px;
      align-items: start;
    }

    .card {
      background-color: var(--bg-white);
      border: 1px solid var(--border-light);
      border-radius: 16px;
      padding: 26px;
    }

    .card-title {
      font-size: 1.05rem;
      font-weight: 700;
      margin-bottom: 18px;
      padding-bottom: 12px;
      border-bottom: 1px solid #F1F5F9;
    }

    .sport-selector {
      display: grid;
      grid-template-columns: repeat(3, 1fr);
      gap: 12px;
      margin-bottom: 22px;
    }

    .sport-option {
      border: 1.5px solid var(--border-light);
      border-radius: 12px;
      padding: 14px 12px;
      text-align: center;
      cursor: pointer;
      transition: all 0.2s;
      background: #FFFFFF;
    }

    .sport-option:hover {
      border-color: #93C5FD;
    }

    .sport-option.selected {
      border-color: var(--blue-primary);
      background-color: var(--blue-soft);
      color: var(--blue-primary);
      font-weight: 700;
    }

    .sport-option span {
      display: block;
      font-size: 0.9rem;
      font-weight: 600;
    }

    .sport-option small {
      font-size: 0.75rem;
      color: var(--text-muted);
      font-weight: 400;
    }

    .form-grid {
      display: grid;
      grid-template-columns: 1fr 1fr;
      gap: 16px;
    }

    .form-group {
      display: flex;
      flex-direction: column;
      gap: 6px;
    }

    .form-group.full {
      grid-column: 1 / -1;
    }

    label {
      font-size: 0.84rem;
      font-weight: 600;
      color: var(--text-main);
    }

    input, select {
      padding: 11px 14px;
      border: 1px solid var(--border-light);
      border-radius: 10px;
      font-size: 0.9rem;
      color: var(--text-main);
      background-color: #FFFFFF;
      outline: none;
      transition: border-color 0.2s;
    }

    input:focus, select:focus {
      border-color: var(--blue-primary);
      box-shadow: 0 0 0 3px rgba(37, 99, 235, 0.12);
    }

    .summary-card {
      background-color: var(--bg-white);
      border: 1px solid var(--border-light);
      border-radius: 16px;
      padding: 24px;
      position: sticky;
      top: 24px;
    }

    .summary-banner {
      background-color: var(--sidebar-bg);
      color: #FFFFFF;
      border-radius: 12px;
      padding: 18px;
      margin-bottom: 18px;
    }

    .summary-banner small {
      color: #60A5FA;
      font-size: 0.72rem;
      font-weight: 700;
      text-transform: uppercase;
      letter-spacing: 0.06em;
    }

    .summary-banner h3 {
      font-size: 1.15rem;
      margin-top: 4px;
    }

    .summary-banner p {
      font-size: 0.82rem;
      color: #94A3B8;
      margin-top: 4px;
    }

    .summary-row {
      display: flex;
      justify-content: space-between;
      font-size: 0.88rem;
      padding: 9px 0;
      border-bottom: 1px solid #F1F5F9;
    }

    .summary-row span:first-child {
      color: var(--text-muted);
    }

    .summary-row span:last-child {
      font-weight: 600;
    }

    .total-box {
      margin-top: 16px;
      padding-top: 14px;
      border-top: 2px solid #E2E8F0;
      display: flex;
      justify-content: space-between;
      align-items: center;
    }

    .total-box span {
      font-size: 0.95rem;
      font-weight: 700;
    }

    .total-amount {
      font-size: 1.55rem;
      font-weight: 800;
      color: var(--blue-primary);
    }

    .btn-submit {
      width: 100%;
      margin-top: 20px;
      padding: 14px;
      background-color: var(--blue-primary);
      color: #FFFFFF;
      border: none;
      border-radius: 11px;
      font-size: 0.95rem;
      font-weight: 600;
      cursor: pointer;
      transition: background 0.2s;
    }

    .btn-submit:hover {
      background-color: var(--blue-hover);
    }

    .structure-note {
      margin-top: 14px;
      font-size: 0.76rem;
      color: var(--text-muted);
      text-align: center;
      line-height: 1.4;
    }

    @media (max-width: 960px) {
      .booking-grid {
        grid-template-columns: 1fr;
      }
      .sidebar {
        display: none;
      }
    }
  </style>
</head>
<body>

  <aside class="sidebar">
    <a href="dashboardCliente.jsp" class="brand">
      <div class="brand-icon">
        <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
          <rect x="3" y="5" width="18" height="14" rx="2"/>
          <line x1="12" y1="5" x2="12" y2="19"/>
          <circle cx="12" cy="12" r="2.5"/>
        </svg>
      </div>
      <span>CanchaControl</span>
    </a>

    <div class="sidebar-label">ESPACIO DEL CLIENTE</div>

    <nav class="nav-menu">
      <a href="dashboardCliente.jsp" class="nav-item">
        <span>🏠</span> Inicio
      </a>
      <a href="reservarCancha.jsp" class="nav-item active">
        <span>⊞</span> Reservar cancha
      </a>
      <a href="misReservas.jsp" class="nav-item">
        <span>📅</span> Mis reservas
      </a>
    </nav>

    <div class="help-box">
      <span>❓</span>
      <h4>¿Necesitas ayuda?</h4>
      <p>Estamos aquí para que solo pienses en jugar.</p>
      <a href="#">Contactar soporte &rarr;</a>
    </div>

    <a href="AuthServlet?accion=logout" class="logout-link">
      <span>🚪</span> Cerrar sesión
    </a>
  </aside>

  <div class="main-wrapper">
    <header class="topbar">
      <div class="topbar-title">Reservar cancha</div>
      <div class="user-profile">
        <span>🔔</span>
        <div class="user-info">
          <span>👤</span>
          <div>
            <span class="user-name"><%= usuario.getNombreCompleto() %></span>
            <span class="user-role"><%= usuario.getIdUsuario() %></span>
          </div>
        </div>
      </div>
    </header>

    <main class="content">
      <div class="page-header">
        <h1>Nueva reservación</h1>
        <p>Selecciona el tipo de cancha, ubicación y horario disponible en tiempo real.</p>
      </div>

      <%
        String mensaje = (String) request.getAttribute("mensaje");
        String tipoMensaje = (String) request.getAttribute("tipoMensaje");
        if (mensaje != null) {
      %>
        <div class="alert <%= "error".equals(tipoMensaje) ? "alert-error" : "alert-success" %>">
          <%= mensaje %>
        </div>
      <% } %>

      <form action="ReservaServlet" method="POST" class="booking-grid" id="formReserva">
        <div class="card">
          <div class="card-title">1. Tipo de cancha y ubicación</div>

          <input type="hidden" name="deporte" id="inputDeporte" value="Básquetbol" />
          <input type="hidden" name="nombreCancha" id="inputNombreCancha" value="Cancha Plaza Cuernavaca" />

          <div class="sport-selector">
            <div class="sport-option" data-sport="Fútbol" onclick="seleccionarDeporte('Fútbol', this)">
              <span>⚽ Fútbol</span>
              <small>Fútbol 5 y Fútbol 7</small>
            </div>
            <div class="sport-option selected" data-sport="Básquetbol" onclick="seleccionarDeporte('Básquetbol', this)">
              <span>🏀 Básquetbol</span>
              <small>Duela y exteriores</small>
            </div>
            <div class="sport-option" data-sport="Tenis" onclick="seleccionarDeporte('Tenis', this)">
              <span>🎾 Tenis</span>
              <small>Cancha rápida</small>
            </div>
          </div>

          <div class="form-grid">
            <div class="form-group full">
              <label for="selectCancha">Cancha y ubicación disponible *</label>
              <select name="idCancha" id="selectCancha" required onchange="actualizarResumen()">
              </select>
            </div>

            <div class="card-title full" style="margin-top: 12px; margin-bottom: 4px;">
              2. Datos del responsable y horario
            </div>

            <div class="form-group">
              <label for="nombreCompleto">Nombre completo *</label>
              <input type="text" id="nombreCompleto" name="nombreCompleto" placeholder="Ej. Alejandro García" required />
            </div>

            <div class="form-group">
              <label for="telefono">Teléfono de contacto *</label>
              <input type="tel" id="telefono" name="telefono" placeholder="Ej. +52 777 123 4567" required />
            </div>

            <div class="form-group">
              <label for="fecha">Fecha de reservación *</label>
              <input type="date" id="fecha" name="fecha" required onchange="actualizarResumen()" />
            </div>

            <div class="form-group">
              <label for="personas">Cantidad de personas *</label>
              <input type="number" id="personas" name="personas" min="2" max="22" placeholder="Ej. 10" required onchange="actualizarResumen()" />
            </div>

            <div class="form-group">
              <label for="horaInicio">Horario inicio *</label>
              <select id="horaInicio" name="horaInicio" required onchange="actualizarResumen()">
                <option value="08:00">08:00 AM</option>
                <option value="09:00">09:00 AM</option>
                <option value="10:00">10:00 AM</option>
                <option value="11:00">11:00 AM</option>
                <option value="12:00">12:00 PM</option>
                <option value="16:00">04:00 PM</option>
                <option value="17:00">05:00 PM</option>
                <option value="18:00" selected>06:00 PM</option>
                <option value="19:00">07:00 PM</option>
                <option value="20:00">08:00 PM</option>
              </select>
            </div>

            <div class="form-group">
              <label for="horaFin">Horario final *</label>
              <select id="horaFin" name="horaFin" required onchange="actualizarResumen()">
                <option value="09:00">09:00 AM</option>
                <option value="10:00">10:00 AM</option>
                <option value="11:00">11:00 AM</option>
                <option value="12:00">12:00 PM</option>
                <option value="13:00">01:00 PM</option>
                <option value="17:00">05:00 PM</option>
                <option value="18:00">06:00 PM</option>
                <option value="19:00">07:00 PM</option>
                <option value="20:00" selected>08:00 PM</option>
                <option value="21:00">09:00 PM</option>
              </select>
            </div>
          </div>
        </div>

        <aside class="summary-card">
          <div class="summary-banner">
            <small id="resumenDeporte">BÁSQUETBOL</small>
            <h3 id="resumenCancha">Cancha Plaza Cuernavaca</h3>
            <p id="resumenUbicacion">Sede Plaza Cuernavaca · Techada</p>
          </div>

          <div class="summary-row">
            <span>Fecha</span>
            <span id="resumenFecha">--/--/----</span>
          </div>
          <div class="summary-row">
            <span>Horario</span>
            <span id="resumenHorario">18:00 - 20:00 (2 hrs)</span>
          </div>
          <div class="summary-row">
            <span>Jugadores</span>
            <span id="resumenPersonas">0 personas</span>
          </div>
          <div class="summary-row">
            <span>Tarifa por hora</span>
            <span id="resumenTarifa">$350.00 MXN</span>
          </div>

          <input type="hidden" name="precioTotal" id="inputPrecioTotal" value="700" />

          <div class="total-box">
            <span>Total a pagar</span>
            <div class="total-amount" id="resumenTotal">$700.00 MXN</div>
          </div>

          <button type="submit" class="btn-submit">Confirmar reservación &rarr;</button>

          <p class="structure-note">
            El sistema verificará disponibilidad en el TAD <strong>ListaReservas</strong> para evitar traslapes de horario.
          </p>
        </aside>
      </form>
    </main>
  </div>

  <script>
    const catalogoCanchas = {
      "Fútbol": [
        { id: "CAN-FUT-01", nombre: "Cancha Plaza Cuernavaca (Fútbol 7)", sede: "Plaza Cuernavaca · Pasto Sintético", precio: 450 },
        { id: "CAN-FUT-02", nombre: "Cancha Av. Domingo Diez (Fútbol 5)", sede: "Av. Domingo Diez · Iluminación LED", precio: 400 },
        { id: "CAN-FUT-03", nombre: "Cancha Complejo Norte (Fútbol 7)", sede: "Zona Norte · Estacionamiento incluido", precio: 500 }
      ],
      "Básquetbol": [
        { id: "CAN-BAS-01", nombre: "Cancha Plaza Cuernavaca", sede: "Plaza Cuernavaca · Duela Techada", precio: 350 },
        { id: "CAN-BAS-02", nombre: "Cancha Av. Domingo Diez", sede: "Av. Domingo Diez · Tablero Profesional", precio: 320 },
        { id: "CAN-BAS-03", nombre: "Cancha Vista Hermosa", sede: "Col. Vista Hermosa · Semi-techada", precio: 300 }
      ],
      "Tenis": [
        { id: "CAN-TEN-01", nombre: "Cancha Plaza Cuernavaca (Pista 1)", sede: "Plaza Cuernavaca · Superficie Rápida", precio: 300 },
        { id: "CAN-TEN-02", nombre: "Cancha Av. Domingo Diez (Pista Central)", sede: "Av. Domingo Diez · Nocturna", precio: 340 }
      ]
    };

    function seleccionarDeporte(deporte, elemento) {
      document.getElementById("inputDeporte").value = deporte;
      document.querySelectorAll(".sport-option").forEach(el => el.classList.remove("selected"));
      elemento.classList.add("selected");

      const select = document.getElementById("selectCancha");
      select.innerHTML = "";
      catalogoCanchas[deporte].forEach(cancha => {
        const opt = document.createElement("option");
        opt.value = cancha.id;
        opt.textContent = `${cancha.nombre} — $${cancha.precio}/hr`;
        opt.dataset.nombre = cancha.nombre;
        opt.dataset.sede = cancha.sede;
        opt.dataset.precio = cancha.precio;
        select.appendChild(opt);
      });

      actualizarResumen();
    }

    function actualizarResumen() {
      const deporte = document.getElementById("inputDeporte").value;
      const select = document.getElementById("selectCancha");
      const opcion = select.options[select.selectedIndex];

      const nombreCancha = opcion.dataset.nombre;
      const sede = opcion.dataset.sede;
      const tarifa = parseFloat(opcion.dataset.precio);

      const fecha = document.getElementById("fecha").value || "--/--/----";
      const personas = document.getElementById("personas").value || 0;
      const hInicio = parseInt(document.getElementById("horaInicio").value.split(":")[0]);
      const hFin = parseInt(document.getElementById("horaFin").value.split(":")[0]);

      let horas = hFin - hInicio;
      if (horas <= 0) horas = 1;

      const total = tarifa * horas;

      document.getElementById("inputNombreCancha").value = nombreCancha;
      document.getElementById("resumenDeporte").textContent = deporte.toUpperCase();
      document.getElementById("resumenCancha").textContent = nombreCancha;
      document.getElementById("resumenUbicacion").textContent = sede;
      document.getElementById("resumenFecha").textContent = fecha;
      document.getElementById("resumenHorario").textContent =
        `${document.getElementById("horaInicio").value} - ${document.getElementById("horaFin").value} (${horas} ${horas === 1 ? 'hr' : 'hrs'})`;
      document.getElementById("resumenPersonas").textContent = `${personas} personas`;
      document.getElementById("resumenTarifa").textContent = `$${tarifa.toFixed(2)} MXN`;
      document.getElementById("resumenTotal").textContent = `$${total.toFixed(2)} MXN`;
      document.getElementById("inputPrecioTotal").value = total;
    }

    window.addEventListener("DOMContentLoaded", () => {
      const btnDefault = document.querySelector('.sport-option[data-sport="Básquetbol"]');
      seleccionarDeporte("Básquetbol", btnDefault);
    });
  </script>

</body>
</html>