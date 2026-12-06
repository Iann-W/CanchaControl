<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" isELIgnored="true" %>
<%@ page import="utez.edu.mx.canchacontrol.model.NodoUsuario" %>
<%@ page import="utez.edu.mx.canchacontrol.model.NodoReserva" %>
<%@ page import="utez.edu.mx.canchacontrol.model.Cancha" %>
<%@ page import="utez.edu.mx.canchacontrol.service.CanchaService" %>
<%@ page import="java.util.List" %>
<%@ page import="java.time.LocalDate" %>
<%
  NodoUsuario usuario = CanchaService.sincronizarUsuario((NodoUsuario) session.getAttribute("usuarioActivo"));
  if (usuario == null) {
    response.sendRedirect("login.jsp");
    return;
  }
  session.setAttribute("usuarioActivo", usuario);
  List<Cancha> catalogoDinamico = CanchaService.getCatalogoCanchas();
  String hoy = LocalDate.now().toString();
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
  <link rel="stylesheet" href="css/styles.css" />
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
      <a href="javascript:void(0)" onclick="alert('Soporte CanchaControl: Tel. 777 000 0000 · soporte@canchacontrol.com')">Contactar soporte &rarr;</a>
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
        Boolean horarioOcupado = (Boolean) request.getAttribute("horarioOcupado");
        NodoReserva pendiente = (NodoReserva) request.getAttribute("pendienteReserva");

        if (mensaje != null && Boolean.TRUE.equals(horarioOcupado) && pendiente != null) {
      %>
        <div class="alert alert-error" style="flex-direction:column; align-items:flex-start; gap:12px;">
          <div>
            <strong>⚠️ Horario no disponible:</strong> <%= mensaje %><br/>
            <span style="font-size:0.85rem;">¿Deseas entrar a la <strong>Cola de Espera (FIFO)</strong> por si el titular cancela, o prefieres agendar en otro horario?</span>
          </div>
          <div style="display:flex; gap:10px; flex-wrap:wrap;">
            <form action="ReservaServlet" method="POST" style="display:inline;">
              <input type="hidden" name="accion" value="confirmarCola" />
              <input type="hidden" name="nombreCompleto" value="<%= pendiente.getNombreCliente() %>" />
              <input type="hidden" name="telefono" value="<%= pendiente.getTelefono() %>" />
              <input type="hidden" name="deporte" value="<%= pendiente.getDeporte() %>" />
              <input type="hidden" name="idCancha" value="<%= pendiente.getIdCancha() %>" />
              <input type="hidden" name="nombreCancha" value="<%= pendiente.getNombreCancha() %>" />
              <input type="hidden" name="fecha" value="<%= pendiente.getFecha() %>" />
              <input type="hidden" name="horaInicio" value="<%= pendiente.getHoraInicio() %>" />
              <input type="hidden" name="horaFin" value="<%= pendiente.getHoraFin() %>" />
              <input type="hidden" name="personas" value="<%= pendiente.getPersonas() %>" />
              <input type="hidden" name="precioTotal" value="<%= pendiente.getPrecioTotal() %>" />
              <button type="submit" class="btn-primary">Sí, entrar a la Cola de Espera</button>
            </form>
            <a href="reservarCancha.jsp" class="btn-sort" style="text-decoration:none;">Elegir otro horario</a>
          </div>
        </div>
      <% } else if (mensaje != null) { %>
        <div class="alert <%= "error".equals(tipoMensaje) ? "alert-error" : "alert-success" %>">
          <%= mensaje %>
        </div>
      <% } %>

      <form action="ReservaServlet" method="POST" class="booking-grid" id="formReserva" onsubmit="return validarHorarioEnvio()">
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
              <input type="text" id="nombreCompleto" name="nombreCompleto" value="<%= usuario.getNombreCompleto() %>" required />
            </div>

            <div class="form-group">
              <label for="telefono">Teléfono de contacto *</label>
              <input type="tel" id="telefono" name="telefono" value="<%= usuario.getTelefono() %>" required />
            </div>

            <div class="form-group">
              <label for="fecha">Fecha de reservación *</label>
              <input type="date" id="fecha" name="fecha" min="<%= hoy %>" required onchange="actualizarResumen()" />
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

          <button type="submit" id="btnSubmitReserva" class="btn-submit">Confirmar reservación &rarr;</button>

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
        <% boolean primeroFut = true;
           for (Cancha c : catalogoDinamico) {
             if ("Fútbol".equalsIgnoreCase(c.getDeporte())) { %>
          <%= !primeroFut ? "," : "" %>{ id: "<%= c.getIdCancha() %>", nombre: "<%= c.getNombre().replace("\"", "\\\"") %>", sede: "<%= c.getSede().replace("\"", "\\\"") %>", precio: <%= c.getPrecioHora() %> }
        <%     primeroFut = false;
             }
           } %>
      ],
      "Básquetbol": [
        <% boolean primeroBas = true;
           for (Cancha c : catalogoDinamico) {
             if ("Básquetbol".equalsIgnoreCase(c.getDeporte())) { %>
          <%= !primeroBas ? "," : "" %>{ id: "<%= c.getIdCancha() %>", nombre: "<%= c.getNombre().replace("\"", "\\\"") %>", sede: "<%= c.getSede().replace("\"", "\\\"") %>", precio: <%= c.getPrecioHora() %> }
        <%     primeroBas = false;
             }
           } %>
      ],
      "Tenis": [
        <% boolean primeroTen = true;
           for (Cancha c : catalogoDinamico) {
             if ("Tenis".equalsIgnoreCase(c.getDeporte())) { %>
          <%= !primeroTen ? "," : "" %>{ id: "<%= c.getIdCancha() %>", nombre: "<%= c.getNombre().replace("\"", "\\\"") %>", sede: "<%= c.getSede().replace("\"", "\\\"") %>", precio: <%= c.getPrecioHora() %> }
        <%     primeroTen = false;
             }
           } %>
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
      const hInicioStr = document.getElementById("horaInicio").value;
      const hFinStr = document.getElementById("horaFin").value;
      const hInicio = parseInt(hInicioStr.split(":")[0]);
      const hFin = parseInt(hFinStr.split(":")[0]);

      const horas = hFin - hInicio;
      const btnSubmit = document.getElementById("btnSubmitReserva");

      document.getElementById("inputNombreCancha").value = nombreCancha;
      document.getElementById("resumenDeporte").textContent = deporte.toUpperCase();
      document.getElementById("resumenCancha").textContent = nombreCancha;
      document.getElementById("resumenUbicacion").textContent = sede;
      document.getElementById("resumenFecha").textContent = fecha;
      document.getElementById("resumenPersonas").textContent = `${personas} personas`;
      document.getElementById("resumenTarifa").textContent = `$${tarifa.toFixed(2)} MXN`;

      if (horas <= 0) {
        document.getElementById("resumenHorario").textContent = "Horario inválido (Fin <= Inicio)";
        document.getElementById("resumenTotal").textContent = "$0.00 MXN";
        btnSubmit.disabled = true;
        btnSubmit.style.opacity = "0.5";
      } else {
        const total = tarifa * horas;
        document.getElementById("resumenHorario").textContent =
          `${hInicioStr} - ${hFinStr} (${horas} ${horas === 1 ? 'hr' : 'hrs'})`;
        document.getElementById("resumenTotal").textContent = `$${total.toFixed(2)} MXN`;
        document.getElementById("inputPrecioTotal").value = total;
        btnSubmit.disabled = false;
        btnSubmit.style.opacity = "1";
      }
    }

    function validarHorarioEnvio() {
      const hInicio = parseInt(document.getElementById("horaInicio").value.split(":")[0]);
      const hFin = parseInt(document.getElementById("horaFin").value.split(":")[0]);
      if (hFin <= hInicio) {
        alert("La hora final debe ser mayor a la hora de inicio.");
        return false;
      }
      return true;
    }

    window.addEventListener("DOMContentLoaded", () => {
      const btnDefault = document.querySelector('.sport-option[data-sport="Básquetbol"]');
      seleccionarDeporte("Básquetbol", btnDefault);
    });
  </script>

</body>
</html>