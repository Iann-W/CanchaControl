<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<!DOCTYPE html>
<html lang="es">
<head>
  <meta charset="UTF-8" />
  <title>CanchaControl · Registro</title>
  <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700;800&display=swap" rel="stylesheet">
  <link rel="stylesheet" href="${pageContext.request.contextPath}/css/styles.css" />
</head>
<body class="auth-body">
  <header class="auth-header">
    <a href="index.jsp" class="logo"><span class="logo-badge">CC</span> CanchaControl</a>
    <div style="font-size:0.86rem; color:#64748B;">¿Ya tienes cuenta? <a href="login.jsp" style="color:#2563EB; font-weight:600; text-decoration:none;">Iniciar sesión &rarr;</a></div>
  </header>

  <main class="auth-container">
    <section class="left-panel">
      <span class="tag">RESERVA. JUEGA. REPITE.</span>
      <h1>Menos vueltas.<br/>Más cancha.</h1>
      <p>Tu cancha, tu equipo y tu próximo partido. Todo en un solo lugar.</p>
      <div style="font-size:0.82rem; color:#22C55E;">● Horarios disponibles en tiempo real</div>
    </section>

    <section class="form-card">
      <h2>Únete al juego</h2>
      <p class="sub">Crea tu cuenta y encuentra tu próxima cancha.</p>
      <% if (request.getAttribute("error") != null) { %>
        <div class="error-box"><%= request.getAttribute("error") %></div>
      <% } %>
      <form action="AuthServlet" method="POST">
        <input type="hidden" name="accion" value="registro" />
        <div class="field"><label>Nombre completo</label><input type="text" name="nombreCompleto" placeholder="Ej. Alejandro García" required /></div>
        <div class="field"><label>Teléfono</label><input type="tel" name="telefono" placeholder="Ej. +52 777 123 4567" required /></div>
        <div class="field"><label>Correo electrónico</label><input type="email" name="correo" placeholder="Ej. usuario@correo.com" required /></div>
        <div class="field"><label>Contraseña (mínimo 4 caracteres)</label><input type="password" name="password" minlength="4" placeholder="••••" required /></div>
        <button type="submit" class="btn-submit">Crear mi cuenta</button>
      </form>
      <div class="bottom-link">¿Ya tienes cuenta? <a href="login.jsp">Iniciar sesión</a></div>
    </section>
  </main>
</body>
</html>