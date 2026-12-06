<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<!DOCTYPE html>
<html lang="es">
<head>
  <meta charset="UTF-8" />
  <title>CanchaControl · Iniciar Sesión</title>
  <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700;800&display=swap" rel="stylesheet">
  <link rel="stylesheet" href="${pageContext.request.contextPath}/css/styles.css" />
</head>
<body class="auth-body">
  <header class="auth-header">
    <a href="index.jsp" class="logo"><span class="logo-badge">CC</span> CanchaControl</a>
    <div style="font-size:0.86rem; color:#64748B;">¿Eres nuevo? <a href="registro.jsp" style="color:#2563EB; font-weight:600; text-decoration:none;">Crear cuenta &rarr;</a></div>
  </header>

  <main class="auth-container">
    <section class="left-panel">
      <span class="tag">RESERVA. JUEGA. REPITE.</span>
      <h1>Menos vueltas.<br/>Más cancha.</h1>
      <p>Tu cancha, tu equipo y tu próximo partido. Todo en un solo lugar.</p>
      <div style="border:1px solid #1E293B; border-radius:14px; padding:24px; text-align:center; margin-bottom:20px;">
        <svg width="240" height="120" viewBox="0 0 260 140" fill="none" stroke="#3B82F6" stroke-width="1.5">
          <rect x="10" y="10" width="240" height="120" rx="4"/>
          <line x1="130" y1="10" x2="130" y2="130"/>
          <circle cx="130" cy="70" r="22"/>
        </svg>
      </div>
      <div style="font-size:0.82rem; color:#22C55E;">● Horarios disponibles en tiempo real</div>
    </section>

    <section class="form-card">
      <h2>Bienvenido de nuevo</h2>
      <p class="sub">Inicia sesión para reservar tu próximo partido.</p>
      <% if (request.getAttribute("error") != null) { %>
        <div class="error-box"><%= request.getAttribute("error") %></div>
      <% } %>
      <form action="AuthServlet" method="POST">
        <input type="hidden" name="accion" value="login" />
        <div class="field">
          <label>Correo electrónico</label>
          <input type="email" name="correo" placeholder="Ej. usuario@correo.com" required />
        </div>
        <div class="field">
          <label>Contraseña (mínimo 4 caracteres)</label>
          <input type="password" name="password" minlength="4" placeholder="••••" required />
        </div>
        <button type="submit" class="btn-submit">Iniciar sesión &rarr;</button>
      </form>
      <div class="bottom-link">
        ¿Aún no tienes cuenta? <a href="registro.jsp">Regístrate gratis</a>
      </div>
    </section>
  </main>
</body>
</html>