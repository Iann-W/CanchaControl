package utez.edu.mx.canchacontrol.model;

public class NodoUsuario {
    private String idUsuario;
    private String nombreCompleto;
    private String telefono;
    private String correo;
    private String password;
    private NodoUsuario siguiente;

    public NodoUsuario(String idUsuario, String nombreCompleto, String telefono, String correo, String password) {
        this.idUsuario = idUsuario;
        this.nombreCompleto = nombreCompleto;
        this.telefono = telefono;
        this.correo = correo;
        this.password = password;
        this.siguiente = null;
    }

    public String getIdUsuario() { return idUsuario; }
    public String getNombreCompleto() { return nombreCompleto; }
    public String getTelefono() { return telefono; }
    public String getCorreo() { return correo; }
    public String getPassword() { return password; }
    public NodoUsuario getSiguiente() { return siguiente; }
    public void setSiguiente(NodoUsuario siguiente) { this.siguiente = siguiente; }
}