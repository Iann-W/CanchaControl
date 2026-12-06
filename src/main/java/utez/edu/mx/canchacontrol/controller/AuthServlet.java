package utez.edu.mx.canchacontrol.controller;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import utez.edu.mx.canchacontrol.model.NodoUsuario;
import utez.edu.mx.canchacontrol.service.CanchaService;

import java.io.IOException;
import java.util.regex.Pattern;

@WebServlet(name = "AuthServlet", urlPatterns = {"/AuthServlet"})
public class AuthServlet extends HttpServlet {

    private static final Pattern EMAIL_PATTERN = Pattern.compile("^[A-Za-z0-9+_.-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,}$");

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        String accion = request.getParameter("accion");

        // 1. REGISTRO DE NUEVO USUARIO (SIEMPRE NACE COMO CLIENTE)
        if ("registro".equals(accion)) {
            String nombre = request.getParameter("nombreCompleto");
            String telefono = request.getParameter("telefono");
            String correo = request.getParameter("correo");
            String password = request.getParameter("password");

            if (correo == null || !EMAIL_PATTERN.matcher(correo.trim()).matches()) {
                request.setAttribute("error", "Ingresa un correo electrónico válido (ej. usuario@dominio.com).");
                request.getRequestDispatcher("registro.jsp").forward(request, response);
                return;
            }

            if (password == null || password.length() < 4) {
                request.setAttribute("error", "La contraseña debe tener al menos 4 caracteres.");
                request.getRequestDispatcher("registro.jsp").forward(request, response);
                return;
            }

            boolean registrado = CanchaService.getListaUsuarios().registrarUsuario(nombre, telefono, correo, password);
            if (!registrado) {
                request.setAttribute("error", "Ese correo ya está registrado. Inicia sesión o usa otro correo.");
                request.getRequestDispatcher("registro.jsp").forward(request, response);
                return;
            }

            NodoUsuario usuario = CanchaService.getListaUsuarios().autenticar(correo, password);
            HttpSession session = request.getSession();
            session.setAttribute("usuarioActivo", usuario);
            response.sendRedirect("dashboardCliente.jsp");
            return;
        }

        // 2. INICIO DE SESIÓN (VALIDACIÓN DE CREDENCIALES Y REDIRECCIÓN POR ROL)
        if ("login".equals(accion)) {
            String correo = request.getParameter("correo");
            String password = request.getParameter("password");

            if (correo == null || !EMAIL_PATTERN.matcher(correo.trim()).matches()) {
                request.setAttribute("error", "Formato de correo electrónico inválido.");
                request.getRequestDispatcher("login.jsp").forward(request, response);
                return;
            }

            if (password == null || password.length() < 4) {
                request.setAttribute("error", "La contraseña debe contener mínimo 4 caracteres.");
                request.getRequestDispatcher("login.jsp").forward(request, response);
                return;
            }

            NodoUsuario usuario = CanchaService.getListaUsuarios().autenticar(correo, password);
            if (usuario == null) {
                request.setAttribute("error", "Credenciales incorrectas o cuenta no registrada.");
                request.getRequestDispatcher("login.jsp").forward(request, response);
                return;
            }

            HttpSession session = request.getSession();
            session.setAttribute("usuarioActivo", usuario);

            if ("ADMIN".equalsIgnoreCase(usuario.getRol())) {
                response.sendRedirect("dashboardAdmin.jsp");
            } else if ("RECEPCION".equalsIgnoreCase(usuario.getRol())) {
                response.sendRedirect("dashboardRecepcion.jsp");
            } else {
                response.sendRedirect("dashboardCliente.jsp");
            }
            return;
        }

        // 3. CAMBIAR ROL DE USUARIO (EXCLUSIVO ADMINISTRADOR)
        if ("cambiarRol".equals(accion)) {
            HttpSession session = request.getSession(false);
            NodoUsuario activo = (session != null) ? (NodoUsuario) session.getAttribute("usuarioActivo") : null;

            if (activo != null && "ADMIN".equalsIgnoreCase(activo.getRol())) {
                String idUsuario = request.getParameter("idUsuario");
                String nuevoRol = request.getParameter("nuevoRol");

                boolean actualizado = CanchaService.getListaUsuarios().cambiarRol(idUsuario, nuevoRol);
                if (actualizado) {
                    request.setAttribute("mensaje", "Rol del usuario " + idUsuario + " actualizado a " + nuevoRol + ".");
                }
            }
            request.getRequestDispatcher("dashboardAdmin.jsp").forward(request, response);
        }
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        if ("logout".equals(request.getParameter("accion"))) {
            HttpSession session = request.getSession(false);
            if (session != null) session.invalidate();
            response.sendRedirect("index.jsp");
        }
    }
}