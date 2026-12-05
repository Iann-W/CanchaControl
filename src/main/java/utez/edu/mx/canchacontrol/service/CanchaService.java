package utez.edu.mx.canchacontrol.service;

import utez.edu.mx.canchacontrol.model.ColaEspera;
import utez.edu.mx.canchacontrol.model.ListaReservas;
import utez.edu.mx.canchacontrol.model.ListaUsuarios;
import utez.edu.mx.canchacontrol.model.NodoReserva;

import java.util.ArrayList;
import java.util.List;

public class CanchaService {
    private static final String[] DEPORTES = {"Fútbol", "Básquetbol", "Tenis"};
    private static final ListaReservas listaReservas = new ListaReservas();
    private static final ColaEspera colaEspera = new ColaEspera();
    private static final ListaUsuarios listaUsuarios = new ListaUsuarios();

    public static String[] getDeportes() { return DEPORTES; }
    public static ListaReservas getListaReservas() { return listaReservas; }
    public static ColaEspera getColaEspera() { return colaEspera; }
    public static ListaUsuarios getListaUsuarios() { return listaUsuarios; }

    public static List<NodoReserva> obtenerReservasDeUsuario(String idCliente, String criterioOrden) {
        List<NodoReserva> todas = listaReservas.mostrarReservas();
        List<NodoReserva> delUsuario = new ArrayList<>();
        for (NodoReserva r : todas) {
            if (r.getIdCliente().equals(idCliente)) {
                delUsuario.add(r);
            }
        }
        if (criterioOrden != null && !criterioOrden.isEmpty() && delUsuario.size() > 1) {
            quickSort(delUsuario, 0, delUsuario.size() - 1, criterioOrden);
        }
        return delUsuario;
    }

    public static List<NodoReserva> obtenerColaDeUsuario(String idCliente) {
        List<NodoReserva> todaLaCola = colaEspera.mostrarCola();
        List<NodoReserva> delUsuario = new ArrayList<>();
        for (NodoReserva r : todaLaCola) {
            if (r.getIdCliente().equals(idCliente)) {
                delUsuario.add(r);
            }
        }
        return delUsuario;
    }

    private static void quickSort(List<NodoReserva> lista, int bajo, int alto, String criterio) {
        if (bajo < alto) {
            int pi = particion(lista, bajo, alto, criterio);
            quickSort(lista, bajo, pi - 1, criterio);
            quickSort(lista, pi + 1, alto, criterio);
        }
    }

    private static int particion(List<NodoReserva> lista, int bajo, int alto, String criterio) {
        NodoReserva pivote = lista.get(alto);
        int i = (bajo - 1);
        for (int j = bajo; j < alto; j++) {
            boolean condicion = "precio".equals(criterio)
                    ? lista.get(j).getPrecioTotal() <= pivote.getPrecioTotal()
                    : lista.get(j).getHoraInicio().compareTo(pivote.getHoraInicio()) <= 0;
            if (condicion) {
                i++;
                NodoReserva temp = lista.get(i);
                lista.set(i, lista.get(j));
                lista.set(j, temp);
            }
        }
        NodoReserva temp = lista.get(i + 1);
        lista.set(i + 1, lista.get(alto));
        lista.set(alto, temp);
        return i + 1;
    }
}