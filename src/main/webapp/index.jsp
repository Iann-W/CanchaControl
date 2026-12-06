<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<!DOCTYPE html>
<html lang="es">
<head>
  <meta charset="UTF-8" />
  <title>CanchaControl · Inicio</title>
  <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700;800&display=swap" rel="stylesheet">
  <link rel="stylesheet" href="${pageContext.request.contextPath}/css/styles.css" />
</head>
<body class="public-body">
  <header class="public-header">
    <a href="index.jsp" class="logo"><span class="logo-badge">CC</span> CanchaControl</a>
    <nav class="public-nav">
      <a href="index.jsp">Inicio</a>
      <a href="login.jsp">Explorar Canchas</a>
      <a href="#">Soporte</a>
      <a href="login.jsp" class="btn btn-primary">Iniciar Sesión</a>
      <a href="registro.jsp" class="btn btn-primary">Crear Cuenta</a>
    </nav>
  </header>

  <main class="hero">
    <section class="dark-card">
      <h1>¡Tu próximo partido, listo en segundos!</h1>
      <p>Consulta disponibilidad, reserva canchas y gestiona tu equipo todo desde un solo lugar.</p>
      <div class="court-box">
        <svg width="260" height="140" viewBox="0 0 260 140" fill="none" stroke="#3B82F6" stroke-width="1.5">
          <rect x="10" y="10" width="240" height="120" rx="4"/>
          <line x1="130" y1="10" x2="130" y2="130"/>
          <circle cx="130" cy="70" r="22"/>
          <rect x="10" y="42" width="32" height="56"/>
          <rect x="218" y="42" width="32" height="56"/>
        </svg>
      </div>
      <div class="steps">
        <span><strong>01</strong> Elige tu deporte</span>
        <span><strong>02</strong> Selecciona Horario</span>
        <span><strong>03</strong> Confirma tu Reserva</span>
      </div>
      <a href="login.jsp" class="btn btn-primary" style="display:block; text-align:center; padding:14px;">Comenzar Ahora</a>
    </section>

    <section class="join-card">
      <h2>Únete a CanchaControl</h2>
      <ul>
        <li>✓ Reservas 24/7</li>
        <li>✓ Historial de Reservaciones</li>
        <li>✓ Lista de Espera Automática</li>
      </ul>
      <a href="registro.jsp" class="btn btn-primary full-btn">Crear una Cuenta</a>
      <div class="login-hint">
        Ya tengo una cuenta<br/>
        <a href="login.jsp">Iniciar Sesión</a>
      </div>
    </section>
  </main>
</body>
</html>