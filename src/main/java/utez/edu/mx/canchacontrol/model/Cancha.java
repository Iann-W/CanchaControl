package utez.edu.mx.canchacontrol.model;

public class Cancha {
    private String idCancha;
    private String deporte;
    private String nombre;
    private String sede;
    private double precioHora;

    public Cancha(String idCancha, String deporte, String nombre, String sede, double precioHora) {
        this.idCancha = idCancha;
        this.deporte = deporte;
        this.nombre = nombre;
        this.sede = sede;
        this.precioHora = precioHora;
    }

    public String getIdCancha() { return idCancha; }
    public String getDeporte() { return deporte; }
    public void setDeporte(String deporte) { this.deporte = deporte; }
    public String getNombre() { return nombre; }
    public void setNombre(String nombre) { this.nombre = nombre; }
    public String getSede() { return sede; }
    public void setSede(String sede) { this.sede = sede; }
    public double getPrecioHora() { return precioHora; }
    public void setPrecioHora(double precioHora) { this.precioHora = precioHora; }
}