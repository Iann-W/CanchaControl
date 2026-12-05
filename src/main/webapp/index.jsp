<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<!DOCTYPE html>
<html lang="es">
<head>
  <meta charset="UTF-8" />
  <title>CanchaControl · Inicio</title>
  <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700;800&display=swap" rel="stylesheet">
  <style>
    * { margin: 0; padding: 0; box-sizing: border-box; font-family: 'Inter', sans-serif; }
    body { background: #F8FAFC; color: #0F172A; }
    header {
      background: #FFFFFF; border-bottom: 1px solid #E2E8F0;
      padding: 16px 48px; display: flex; justify-content: space-between; align-items: center;
    }
    .logo { font-size: 1.3rem; font-weight: 800; color: #0F172A; text-decoration: none; display: flex; align-items: center; gap: 10px; }
    .logo-badge { background: #2563EB; color: #FFF; padding: 6px 9px; border-radius: 8px; font-size: 0.9rem; }
    nav { display: flex; align-items: center; gap: 28px; }
    nav a { text-decoration: none; color: #334155; font-weight: 500; font-size: 0.92rem; }
    .btn { padding: 10px 20px; border-radius: 8px; font-weight: 600; text-decoration: none; font-size: 0.9rem; }
    .btn-primary { background: #2563EB; color: #FFFFFF !important; }
    .btn-primary:hover { background: #1D4ED8; }
    .hero {
      max-width: 1140px; margin: 48px auto; padding: 0 24px;
      display: grid; grid-template-columns: 1.15fr 0.85fr; gap: 40px; align-items: center;
    }
    .dark-card {
      background: #0D172A; color: #FFFFFF; border-radius: 20px; padding: 44px;
    }
    .dark-card h1 { font-size: 2.35rem; line-height: 1.15; margin-bottom: 14px; }
    .dark-card p { color: #94A3B8; font-size: 0.98rem; line-height: 1.5; margin-bottom: 28px; }
    .court-box {
      border: 1px solid #1E293B; background: #111E36; border-radius: 14px;
      padding: 26px; text-align: center; margin-bottom: 28px;
    }
    .steps { display: flex; justify-content: space-between; font-size: 0.82rem; color: #CBD5E1; margin-bottom: 24px; }
    .steps span strong { color: #60A5FA; }
    .join-card {
      background: #FFFFFF; border: 1px solid #E2E8F0; border-radius: 20px;
      padding: 40px; box-shadow: 0 10px 25px rgba(15,23,42,0.05);
    }
    .join-card h2 { font-size: 1.6rem; margin-bottom: 20px; }
    .join-card ul { list-style: none; margin-bottom: 28px; }
    .join-card li { padding: 10px 0; font-weight: 600; font-size: 1rem; color: #1E293B; }
    .join-card .full-btn { display: block; text-align: center; width: 100%; padding: 14px; }
    .login-hint { text-align: center; margin-top: 16px; font-size: 0.88rem; color: #64748B; }
    .login-hint a { color: #2563EB; font-weight: 600; text-decoration: none; }
  </style>
</head>
<body>
  <header>
    <a href="index.jsp" class="logo"><span class="logo-badge">CC</span> CanchaControl</a>
    <nav>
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
        <li>✓ Historial de Pagos y Reservas</li>
        <li>✓ Alquiler de Equipo</li>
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