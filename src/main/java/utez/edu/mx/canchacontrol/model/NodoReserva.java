package utez.edu.mx.canchacontrol.model;

public class NodoReserva {
    private String idReserva;
    private String idCliente;
    private String nombreCliente;
    private String telefono;
    private String deporte;
    private String idCancha;
    private String nombreCancha;
    private String fecha;
    private String horaInicio;
    private String horaFin;
    private int personas;
    private double precioTotal;
    private String estado;
    private NodoReserva siguiente;

    public NodoReserva(String idReserva, String idCliente, String nombreCliente, String telefono,
                       String deporte, String idCancha, String nombreCancha, String fecha,
                       String horaInicio, String horaFin, int personas, double precioTotal, String estado) {
        this.idReserva = idReserva;
        this.idCliente = idCliente;
        this.nombreCliente = nombreCliente;
        this.telefono = telefono;
        this.deporte = deporte;
        this.idCancha = idCancha;
        this.nombreCancha = nombreCancha;
        this.fecha = fecha;
        this.horaInicio = horaInicio;
        this.horaFin = horaFin;
        this.personas = personas;
        this.precioTotal = precioTotal;
        this.estado = estado;
        this.siguiente = null;
    }

    public String getIdReserva() { return idReserva; }
    public String getIdCliente() { return idCliente; }
    public String getNombreCliente() { return nombreCliente; }
    public void setNombreCliente(String nombreCliente) { this.nombreCliente = nombreCliente; }
    public String getTelefono() { return telefono; }
    public void setTelefono(String telefono) { this.telefono = telefono; }
    public String getDeporte() { return deporte; }
    public void setDeporte(String deporte) { this.deporte = deporte; }
    public String getIdCancha() { return idCancha; }
    public void setIdCancha(String idCancha) { this.idCancha = idCancha; }
    public String getNombreCancha() { return nombreCancha; }
    public void setNombreCancha(String nombreCancha) { this.nombreCancha = nombreCancha; }
    public String getFecha() { return fecha; }
    public void setFecha(String fecha) { this.fecha = fecha; }
    public String getHoraInicio() { return horaInicio; }
    public void setHoraInicio(String horaInicio) { this.horaInicio = horaInicio; }
    public String getHoraFin() { return horaFin; }
    public void setHoraFin(String horaFin) { this.horaFin = horaFin; }
    public int getPersonas() { return personas; }
    public void setPersonas(int personas) { this.personas = personas; }
    public double getPrecioTotal() { return precioTotal; }
    public void setPrecioTotal(double precioTotal) { this.precioTotal = precioTotal; }
    public String getEstado() { return estado; }
    public void setEstado(String estado) { this.estado = estado; }
    public NodoReserva getSiguiente() { return siguiente; }
    public void setSiguiente(NodoReserva siguiente) { this.siguiente = siguiente; }
}