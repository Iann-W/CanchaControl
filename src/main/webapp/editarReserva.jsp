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

  String idReserva = request.getParameter("idReserva");
  NodoReserva reserva = CanchaService.getListaReservas().buscarReserva(idReserva);

  if (reserva == null || !"Confirmada".equalsIgnoreCase(reserva.getEstado()) ||
      (!"ADMIN".equalsIgnoreCase(usuario.getRol()) && !reserva.getIdCliente().equals(usuario.getIdUsuario()))) {
    response.sendRedirect("misReservas.jsp");
    return;
  }

  List<Cancha> catalogoDinamico = CanchaService.getCatalogoCanchas();
  String hoy = LocalDate.now().toString();
%>
<!DOCTYPE html>
<html lang="es">
<head>
  <meta charset="UTF-8" />
  <title>CanchaControl · Modificar Reservación</title>
  <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700;800&display=swap" rel="stylesheet">
  <link rel="stylesheet" href="css/styles.css" />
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
    <a href="AuthServlet?accion=logout" class="logout-link">🚪 Cerrar sesión</a>
  </aside>

  <div class="main-wrapper">
    <header class="topbar">
      <div class="topbar-title">Modificar reservación · <strong><%= reserva.getIdReserva() %></strong></div>
      <div class="user-profile">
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
        <h1>Editar reservación <%= reserva.getIdReserva() %></h1>
        <p>Actualiza la cancha, fecha u horario. El sistema verificará disponibilidad antes de guardar.</p>
      </div>

      <% if (request.getAttribute("mensaje") != null) { %>
        <div class="alert alert-error"><%= request.getAttribute("mensaje") %></div>
      <% } %>

      <form action="ReservaServlet" method="POST" class="booking-grid" onsubmit="return validarHorarioEnvio()">
        <input type="hidden" name="accion" value="actualizar" />
        <input type="hidden" name="idReserva" value="<%= reserva.getIdReserva() %>" />

        <div class="card">
          <div class="card-title">1. Tipo de cancha y ubicación</div>

          <input type="hidden" name="deporte" id="inputDeporte" value="<%= reserva.getDeporte() %>" />
          <input type="hidden" name="nombreCancha" id="inputNombreCancha" value="<%= reserva.getNombreCancha() %>" />

          <div class="sport-selector">
            <div class="sport-option <%= "Fútbol".equalsIgnoreCase(reserva.getDeporte()) ? "selected" : "" %>" data-sport="Fútbol" onclick="seleccionarDeporte('Fútbol', this)">
              <span>⚽ Fútbol</span>
              <small>Fútbol 5 y Fútbol 7</small>
            </div>
            <div class="sport-option <%= "Básquetbol".equalsIgnoreCase(reserva.getDeporte()) ? "selected" : "" %>" data-sport="Básquetbol" onclick="seleccionarDeporte('Básquetbol', this)">
              <span>🏀 Básquetbol</span>
              <small>Duela y exteriores</small>
            </div>
            <div class="sport-option <%= "Tenis".equalsIgnoreCase(reserva.getDeporte()) ? "selected" : "" %>" data-sport="Tenis" onclick="seleccionarDeporte('Tenis', this)">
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
              <input type="text" id="nombreCompleto" name="nombreCompleto" value="<%= reserva.getNombreCliente() %>" required />
            </div>

            <div class="form-group">
              <label for="telefono">Teléfono de contacto *</label>
              <input type="tel" id="telefono" name="telefono" value="<%= reserva.getTelefono() %>" required />
            </div>

            <div class="form-group">
              <label for="fecha">Fecha de reservación *</label>
              <input type="date" id="fecha" name="fecha" min="<%= hoy %>" value="<%= reserva.getFecha() %>" required onchange="actualizarResumen()" />
            </div>

            <div class="form-group">
              <label for="personas">Cantidad de personas *</label>
              <input type="number" id="personas" name="personas" min="2" max="22" value="<%= reserva.getPersonas() %>" required onchange="actualizarResumen()" />
            </div>

            <div class="form-group">
              <label for="horaInicio">Horario inicio *</label>
              <select id="horaInicio" name="horaInicio" required onchange="actualizarResumen()">
                <% String[] horasIni = {"08:00","09:00","10:00","11:00","12:00","16:00","17:00","18:00","19:00","20:00"};
                   for (String h : horasIni) { %>
                  <option value="<%= h %>" <%= h.equals(reserva.getHoraInicio()) ? "selected" : "" %>><%= h %> hrs</option>
                <% } %>
              </select>
            </div>

            <div class="form-group">
              <label for="horaFin">Horario final *</label>
              <select id="horaFin" name="horaFin" required onchange="actualizarResumen()">
                <% String[] horasFin = {"09:00","10:00","11:00","12:00","13:00","17:00","18:00","19:00","20:00","21:00"};
                   for (String h : horasFin) { %>
                  <option value="<%= h %>" <%= h.equals(reserva.getHoraFin()) ? "selected" : "" %>><%= h %> hrs</option>
                <% } %>
              </select>
            </div>
          </div>
        </div>

        <aside class="summary-card">
          <div class="summary-banner">
            <small id="resumenDeporte"><%= reserva.getDeporte().toUpperCase() %></small>
            <h3 id="resumenCancha"><%= reserva.getNombreCancha() %></h3>
            <p id="resumenUbicacion">Actualización de turno</p>
          </div>

          <div class="summary-row">
            <span>Folio</span>
            <span><strong><%= reserva.getIdReserva() %></strong></span>
          </div>
          <div class="summary-row">
            <span>Fecha</span>
            <span id="resumenFecha"><%= reserva.getFecha() %></span>
          </div>
          <div class="summary-row">
            <span>Horario</span>
            <span id="resumenHorario"><%= reserva.getHoraInicio() %> - <%= reserva.getHoraFin() %></span>
          </div>
          <div class="summary-row">
            <span>Jugadores</span>
            <span id="resumenPersonas"><%= reserva.getPersonas() %> personas</span>
          </div>
          <div class="summary-row">
            <span>Tarifa por hora</span>
            <span id="resumenTarifa">$0.00 MXN</span>
          </div>

          <input type="hidden" name="precioTotal" id="inputPrecioTotal" value="<%= reserva.getPrecioTotal() %>" />

          <div class="total-box">
            <span>Nuevo total</span>
            <div class="total-amount" id="resumenTotal">$<%= String.format("%.2f", reserva.getPrecioTotal()) %> MXN</div>
          </div>

          <button type="submit" id="btnSubmitReserva" class="btn-submit">Guardar cambios &rarr;</button>
          <a href="misReservas.jsp" class="btn-sort" style="display:block; text-align:center; margin-top:10px; text-decoration:none;">Cancelar edición</a>
        </aside>
      </form>
    </main>
  </div>

  <script>
    const canchaOriginalId = "<%= reserva.getIdCancha() %>";
    const deporteOriginal = "<%= reserva.getDeporte() %>";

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

    function seleccionarDeporte(deporte, elemento, seleccionarId) {
      document.getElementById("inputDeporte").value = deporte;
      document.querySelectorAll(".sport-option").forEach(el => el.classList.remove("selected"));
      if (elemento) elemento.classList.add("selected");

      const select = document.getElementById("selectCancha");
      select.innerHTML = "";
      catalogoCanchas[deporte].forEach(cancha => {
        const opt = document.createElement("option");
        opt.value = cancha.id;
        opt.textContent = `${cancha.nombre} — $${cancha.precio}/hr`;
        opt.dataset.nombre = cancha.nombre;
        opt.dataset.sede = cancha.sede;
        opt.dataset.precio = cancha.precio;
        if (seleccionarId && cancha.id === seleccionarId) {
          opt.selected = true;
        }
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
      const btnInit = document.querySelector(`.sport-option[data-sport="${deporteOriginal}"]`);
      seleccionarDeporte(deporteOriginal, btnInit, canchaOriginalId);
    });
  </script>
</body>
</html>