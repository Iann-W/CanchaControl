package utez.edu.mx.canchacontrol.model;

import java.util.ArrayList;
import java.util.List;

public class ColaEspera {
    private NodoReserva frente;
    private NodoReserva fin;

    public ColaEspera() {
        this.frente = null;
        this.fin = null;
    }

    public boolean estaVacia() {
        return frente == null;
    }

    // Operación Encolar (inserta al final - FIFO)
    public void encolar(NodoReserva nueva) {
        nueva.setEstado("En espera");
        nueva.setSiguiente(null);
        if (estaVacia()) {
            frente = nueva;
            fin = nueva;
        } else {
            fin.setSiguiente(nueva);
            fin = nueva;
        }
    }

    // Operación Desencolar (atiende al primero de la cola - FIFO)
    public NodoReserva desencolar() {
        if (estaVacia()) {
            return null;
        }
        NodoReserva atendido = frente;
        frente = frente.getSiguiente();
        if (frente == null) {
            fin = null;
        }
        atendido.setSiguiente(null);
        return atendido;
    }

    // Busca y desencola el primer turno compatible con la cancha y fecha liberadas
    public NodoReserva desencolarCompatible(String idCancha, String fecha, String horaInicio, String horaFin) {
        NodoReserva actual = frente;
        NodoReserva anterior = null;

        while (actual != null) {
            boolean mismaCanchaYFecha = actual.getIdCancha().equals(idCancha) && actual.getFecha().equals(fecha);
            boolean seTraslapa = horaInicio.compareTo(actual.getHoraFin()) < 0 && horaFin.compareTo(actual.getHoraInicio()) > 0;

            if (mismaCanchaYFecha && seTraslapa) {
                if (anterior == null) {
                    frente = actual.getSiguiente();
                    if (frente == null) fin = null;
                } else {
                    anterior.setSiguiente(actual.getSiguiente());
                    if (actual == fin) fin = anterior;
                }
                actual.setSiguiente(null);
                return actual;
            }
            anterior = actual;
            actual = actual.getSiguiente();
        }
        return null;
    }

    public List<NodoReserva> mostrarCola() {
        List<NodoReserva> resultado = new ArrayList<>();
        NodoReserva actual = frente;
        while (actual != null) {
            resultado.add(actual);
            actual = actual.getSiguiente();
        }
        return resultado;
    }
}