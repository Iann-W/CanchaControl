<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<!DOCTYPE html>
<html lang="es">
<head>
  <meta charset="UTF-8" />
  <title>CanchaControl · Registro</title>
  <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700;800&display=swap" rel="stylesheet">
  <style>
    * { margin: 0; padding: 0; box-sizing: border-box; font-family: 'Inter', sans-serif; }
    body { background: #F8FAFC; color: #0F172A; min-height: 100vh; display: flex; flex-direction: column; }
    header { background: #FFF; border-bottom: 1px solid #E2E8F0; padding: 14px 48px; display: flex; justify-content: space-between; align-items: center; }
    .logo { font-weight: 800; font-size: 1.15rem; text-decoration: none; color: #0F172A; display: flex; align-items: center; gap: 10px; }
    .logo-badge { background: #2563EB; color: #FFF; padding: 5px 8px; border-radius: 8px; font-size: 0.85rem; }
    .container { max-width: 1100px; margin: 30px auto; padding: 0 24px; display: grid; grid-template-columns: 1.1fr 0.9fr; gap: 36px; align-items: center; flex: 1; }
    .left-panel { background: #0D172A; color: #FFF; border-radius: 20px; padding: 44px; }
    .tag { color: #60A5FA; font-size: 0.72rem; font-weight: 700; letter-spacing: 0.08em; margin-bottom: 14px; display: block; }
    .left-panel h1 { font-size: 2.5rem; line-height: 1.12; margin-bottom: 14px; }
    .left-panel p { color: #94A3B8; font-size: 0.95rem; margin-bottom: 28px; }
    .form-card { background: #FFF; border: 1px solid #E2E8F0; border-radius: 18px; padding: 34px; }
    .form-card h2 { font-size: 1.55rem; margin-bottom: 6px; }
    .form-card .sub { color: #64748B; font-size: 0.86rem; margin-bottom: 20px; }
    .field { margin-bottom: 14px; }
    label { display: block; font-size: 0.82rem; font-weight: 600; margin-bottom: 5px; }
    input { width: 100%; padding: 10px 13px; border: 1px solid #CBD5E1; border-radius: 10px; font-size: 0.9rem; }
    .btn-submit { width: 100%; background: #2563EB; color: #FFF; border: none; padding: 13px; border-radius: 10px; font-weight: 600; font-size: 0.95rem; cursor: pointer; margin-top: 8px; }
    .bottom-link { text-align: center; margin-top: 14px; font-size: 0.84rem; color: #64748B; }
    .bottom-link a { color: #2563EB; font-weight: 600; text-decoration: none; }
    .error-box { background: #FEE2E2; color: #B91C1C; border: 1px solid #FECACA; padding: 10px 14px; border-radius: 10px; font-size: 0.84rem; margin-bottom: 14px; }
  </style>
</head>
<body>
  <header>
    <a href="index.jsp" class="logo"><span class="logo-badge">CC</span> CanchaControl</a>
    <div style="font-size:0.86rem; color:#64748B;">¿Ya tienes cuenta? <a href="login.jsp" style="color:#2563EB; font-weight:600; text-decoration:none;">Iniciar sesión &rarr;</a></div>
  </header>

  <main class="container">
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