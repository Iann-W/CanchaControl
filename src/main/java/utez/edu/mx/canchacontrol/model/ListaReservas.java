package utez.edu.mx.canchacontrol.model;

import java.util.ArrayList;
import java.util.List;

public class ListaReservas {
    private NodoReserva cabeza;
    private int contador = 100;

    public ListaReservas() {
        this.cabeza = null;
    }

    public boolean estaVacia() {
        return cabeza == null;
    }

    public boolean verificarDisponibilidad(String idCancha, String fecha, String horaInicio, String horaFin) {
        NodoReserva actual = cabeza;
        while (actual != null) {
            if (actual.getIdCancha().equals(idCancha)
                    && actual.getFecha().equals(fecha)
                    && "Confirmada".equalsIgnoreCase(actual.getEstado())) {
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
}