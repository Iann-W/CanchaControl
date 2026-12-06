package utez.edu.mx.canchacontrol.model;

import java.time.LocalDate;
import java.util.ArrayList;
import java.util.List;

public class ListaReservas {
    private NodoReserva cabeza;
    private int contador = 100;

    public ListaReservas() {
        this.cabeza = null;
        precargarReservasPrueba();
    }

    private void precargarReservasPrueba() {
        String manana = LocalDate.now().plusDays(1).toString();
        String pasadoManana = LocalDate.now().plusDays(2).toString();

        agregarReserva(new NodoReserva(
                generarSiguienteId(), "CLI-DEMO-01", "Carlos Mendoza", "777 123 4567",
                "Fútbol", "CAN-FUT-01", "Cancha Plaza Cuernavaca (Fútbol 7)",
                manana, "18:00", "20:00", 14, 900.00, "Confirmada"
        ));

        agregarReserva(new NodoReserva(
                generarSiguienteId(), "CLI-DEMO-01", "Carlos Mendoza", "777 123 4567",
                "Tenis", "CAN-TEN-01", "Cancha Plaza Cuernavaca (Pista 1)",
                manana, "09:00", "11:00", 2, 600.00, "Confirmada"
        ));

        agregarReserva(new NodoReserva(
                generarSiguienteId(), "CLI-DEMO-02", "Fernanda Ríos", "777 987 6543",
                "Básquetbol", "CAN-BAS-01", "Cancha Plaza Cuernavaca",
                manana, "16:00", "18:00", 10, 700.00, "Confirmada"
        ));

        agregarReserva(new NodoReserva(
                generarSiguienteId(), "CLI-DEMO-03", "Diego Herrera", "777 555 8899",
                "Fútbol", "CAN-FUT-03", "Cancha Complejo Norte (Fútbol 7)",
                pasadoManana, "19:00", "21:00", 16, 1000.00, "Confirmada"
        ));
    }

    public boolean estaVacia() {
        return cabeza == null;
    }

    public boolean verificarDisponibilidad(String idCancha, String fecha, String horaInicio, String horaFin) {
        return verificarDisponibilidadExcluyendo(idCancha, fecha, horaInicio, horaFin, null);
    }

    public boolean verificarDisponibilidadExcluyendo(String idCancha, String fecha, String horaInicio, String horaFin, String idReservaExcluir) {
        NodoReserva actual = cabeza;
        while (actual != null) {
            boolean esMismoNodo = (idReservaExcluir != null && actual.getIdReserva().equalsIgnoreCase(idReservaExcluir));
            if (!esMismoNodo
                    && actual.getIdCancha().equals(idCancha)
                    && actual.getFecha().equals(fecha)
                    && ("Confirmada".equalsIgnoreCase(actual.getEstado()) || "En curso (Check-In)".equalsIgnoreCase(actual.getEstado()))) {
                if (horaInicio.compareTo(actual.getHoraFin()) < 0 && horaFin.compareTo(actual.getHoraInicio()) > 0) {
                    return false;
                }
            }
            actual = actual.getSiguiente();
        }
        return true;
    }

    public boolean agregarReserva(NodoReserva nueva) {
        if (!verificarDisponibilidad(nueva.getIdCancha(), nueva.getFecha(), nueva.getHoraInicio(), nueva.getHoraFin())) {
            return false;
        }
        if (estaVacia()) {
            cabeza = nueva;
        } else {
            NodoReserva actual = cabeza;
            while (actual.getSiguiente() != null) {
                actual = actual.getSiguiente();
            }
            actual.setSiguiente(nueva);
        }
        return true;
    }

    public boolean actualizarReserva(String idReserva, String nombreCliente, String telefono,
                                     String deporte, String idCancha, String nombreCancha,
                                     String fecha, String horaInicio, String horaFin,
                                     int personas, double precioTotal) {
        NodoReserva objetivo = buscarReserva(idReserva);
        if (objetivo == null || !"Confirmada".equalsIgnoreCase(objetivo.getEstado())) {
            return false;
        }
        if (!verificarDisponibilidadExcluyendo(idCancha, fecha, horaInicio, horaFin, idReserva)) {
            return false;
        }
        objetivo.setNombreCliente(nombreCliente);
        objetivo.setTelefono(telefono);
        objetivo.setDeporte(deporte);
        objetivo.setIdCancha(idCancha);
        objetivo.setNombreCancha(nombreCancha);
        objetivo.setFecha(fecha);
        objetivo.setHoraInicio(horaInicio);
        objetivo.setHoraFin(horaFin);
        objetivo.setPersonas(personas);
        objetivo.setPrecioTotal(precioTotal);
        return true;
    }

    public NodoReserva buscarReserva(String idReserva) {
        NodoReserva actual = cabeza;
        while (actual != null) {
            if (actual.getIdReserva().equalsIgnoreCase(idReserva)) {
                return actual;
            }
            actual = actual.getSiguiente();
        }
        return null;
    }

    public boolean cancelarReserva(String idReserva) {
        NodoReserva encontrada = buscarReserva(idReserva);
        if (encontrada != null) {
            encontrada.setEstado("Cancelada");
            return true;
        }
        return false;
    }

    public List<NodoReserva> mostrarReservas() {
        List<NodoReserva> resultado = new ArrayList<>();
        NodoReserva actual = cabeza;
        while (actual != null) {
            resultado.add(actual);
            actual = actual.getSiguiente();
        }
        return resultado;
    }

    public String generarSiguienteId() {
        contador++;
        return "RES-" + contador;
    }
}.