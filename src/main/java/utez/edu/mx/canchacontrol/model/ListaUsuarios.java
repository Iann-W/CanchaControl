package utez.edu.mx.canchacontrol.model;

import java.util.ArrayList;
import java.util.List;

public class ListaUsuarios {
    private NodoUsuario cabeza;
    private int contador = 0;

    public ListaUsuarios() {
        this.cabeza = null;
        // Solo el Administrador viene precargado; todos los registros nuevos nacen como CLIENTE
        this.cabeza = new NodoUsuario(
                "ADM-001",
                "Administrador General",
                "777 000 0000",
                "admin@canchacontrol.com",
                "admin123",
                "ADMIN"
        );
    }

    public boolean estaVacia() {
        return cabeza == null;
    }

    public NodoUsuario buscarPorCorreo(String correo) {
        NodoUsuario actual = cabeza;
        while (actual != null) {
            if (actual.getCorreo().equalsIgnoreCase(correo.trim())) {
                return actual;
            }
            actual = actual.getSiguiente();
        }
        return null;
    }

    public boolean registrarUsuario(String nombre, String telefono, String correo, String password) {
        if (buscarPorCorreo(correo) != null) {
            return false; // El correo ya existe
        }
        contador++;
        String id = "CLI-" + String.format("%03d", contador);
        NodoUsuario nuevo = new NodoUsuario(id, nombre.trim(), telefono.trim(), correo.trim(), password, "CLIENTE");

        if (estaVacia()) {
            cabeza = nuevo;
        } else {
            NodoUsuario actual = cabeza;
            while (actual.getSiguiente() != null) {
                actual = actual.getSiguiente();
            }
            actual.setSiguiente(nuevo);
        }
        return true;
    }

    public NodoUsuario autenticar(String correo, String password) {
        NodoUsuario usuario = buscarPorCorreo(correo);
        if (usuario != null && usuario.getPassword().equals(password)) {
            return usuario;
        }
        return null;
    }

    public List<NodoUsuario> mostrarUsuarios() {
        List<NodoUsuario> lista = new ArrayList<>();
        NodoUsuario actual = cabeza;
        while (actual != null) {
            lista.add(actual);
            actual = actual.getSiguiente();
        }
        return lista;
    }

    public boolean cambiarRol(String idUsuario, String nuevoRol) {
        if (idUsuario == null || nuevoRol == null) return false;
        NodoUsuario actual = cabeza;
        while (actual != null) {
            if (actual.getIdUsuario().equalsIgnoreCase(idUsuario.trim())) {
                if ("ADM-001".equalsIgnoreCase(actual.getIdUsuario())) {
                    return false; // Protege la cuenta principal de Administrador
                }
                actual.setRol(nuevoRol.toUpperCase());
                return true;
            }
            actual = actual.getSiguiente();
        }
        return false;
    }
}