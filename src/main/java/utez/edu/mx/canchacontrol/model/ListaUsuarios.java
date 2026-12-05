package utez.edu.mx.canchacontrol.model;

public class ListaUsuarios {
    private NodoUsuario cabeza;
    private int contador = 0;

    public ListaUsuarios() {
        this.cabeza = null;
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
        NodoUsuario nuevo = new NodoUsuario(id, nombre.trim(), telefono.trim(), correo.trim(), password);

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
}