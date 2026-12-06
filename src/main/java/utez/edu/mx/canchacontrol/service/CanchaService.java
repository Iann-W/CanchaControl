package utez.edu.mx.canchacontrol.service;

import utez.edu.mx.canchacontrol.model.Cancha;
import utez.edu.mx.canchacontrol.model.ColaEspera;
import utez.edu.mx.canchacontrol.model.ListaReservas;
import utez.edu.mx.canchacontrol.model.ListaUsuarios;
import utez.edu.mx.canchacontrol.model.NodoReserva;
import utez.edu.mx.canchacontrol.model.NodoUsuario;

import java.util.ArrayList;
import java.util.Iterator;
import java.util.List;

public class CanchaService {
    private static final String[] DEPORTES = {"Fútbol", "Básquetbol", "Tenis"};
    private static final ListaReservas listaReservas = new ListaReservas();
    private static final ColaEspera colaEspera = new ColaEspera();
    private static final ListaUsuarios listaUsuarios = new ListaUsuarios();
    private static final List<Cancha> catalogoCanchas = new ArrayList<>();
    private static int contadorCanchas = 8;

    static {
        catalogoCanchas.add(new Cancha("CAN-FUT-01", "Fútbol", "Cancha Plaza Cuernavaca (Fútbol 7)", "Plaza Cuernavaca · Pasto Sintético", 450));
        catalogoCanchas.add(new Cancha("CAN-FUT-02", "Fútbol", "Cancha Av. Domingo Diez (Fútbol 5)", "Av. Domingo Diez · Iluminación LED", 400));
        catalogoCanchas.add(new Cancha("CAN-FUT-03", "Fútbol", "Cancha Complejo Norte (Fútbol 7)", "Zona Norte · Estacionamiento incluido", 500));

        catalogoCanchas.add(new Cancha("CAN-BAS-01", "Básquetbol", "Cancha Plaza Cuernavaca", "Plaza Cuernavaca · Duela Techada", 350));
        catalogoCanchas.add(new Cancha("CAN-BAS-02", "Básquetbol", "Cancha Av. Domingo Diez", "Av. Domingo Diez · Tablero Profesional", 320));
        catalogoCanchas.add(new Cancha("CAN-BAS-03", "Básquetbol", "Cancha Vista Hermosa", "Col. Vista Hermosa · Semi-techada", 300));

        catalogoCanchas.add(new Cancha("CAN-TEN-01", "Tenis", "Cancha Plaza Cuernavaca (Pista 1)", "Plaza Cuernavaca · Superficie Rápida", 300));
        catalogoCanchas.add(new Cancha("CAN-TEN-02", "Tenis", "Cancha Av. Domingo Diez (Pista Central)", "Av. Domingo Diez · Nocturna", 340));
    }

    public static String[] getDeportes() { return DEPORTES; }
    public static ListaReservas getListaReservas() { return listaReservas; }
    public static ColaEspera getColaEspera() { return colaEspera; }
    public static ListaUsuarios getListaUsuarios() { return listaUsuarios; }
    public static List<Cancha> getCatalogoCanchas() { return catalogoCanchas; }

    public static Cancha registrarNuevaCancha(String deporte, String nombre, String sede, double precioHora) {
        contadorCanchas++;
        String prefijo = "FUT";
        if ("Básquetbol".equalsIgnoreCase(deporte)) prefijo = "BAS";
        else if ("Tenis".equalsIgnoreCase(deporte)) prefijo = "TEN";

        String id = "CAN-" + prefijo + "-" + String.format("%02d", contadorCanchas);
        Cancha nueva = new Cancha(id, deporte.trim(), nombre.trim(), sede.trim(), precioHora);
        catalogoCanchas.add(nueva);
        return nueva;
    }

    public static boolean editarCancha(String idCancha, String deporte, String nombre, String sede, double precioHora) {
        for (Cancha c : catalogoCanchas) {
            if (c.getIdCancha().equalsIgnoreCase(idCancha)) {
                c.setDeporte(deporte.trim());
                c.setNombre(nombre.trim());
                c.setSede(sede.trim());
                c.setPrecioHora(precioHora);
                return true;
            }
        }
        return false;
    }

    public static boolean eliminarCancha(String idCancha) {
        Iterator<Cancha> it = catalogoCanchas.iterator();
        while (it.hasNext()) {
            Cancha c = it.next();
            if (c.getIdCancha().equalsIgnoreCase(idCancha)) {
                it.remove();
                return true;
            }
        }
        return false;
    }

    public static NodoUsuario sincronizarUsuario(NodoUsuario sesionUsuario) {
        if (sesionUsuario == null) return null;
        NodoUsuario actualizado = listaUsuarios.buscarPorCorreo(sesionUsuario.getCorreo());
        return (actualizado != null) ? actualizado : sesionUsuario;
    }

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

    public static NodoReserva busquedaBinariaPorId(String idCliente, String idBuscado) {
        if (idBuscado == null || idBuscado.trim().isEmpty()) {
            return null;
        }
        List<NodoReserva> ordenada = obtenerReservasDeUsuario(idCliente, "id");
        if (ordenada.isEmpty()) {
            return null;
        }

        int inicio = 0;
        int fin = ordenada.size() - 1;
        String objetivo = idBuscado.trim().toUpperCase();

        while (inicio <= fin) {
            int medio = inicio + (fin - inicio) / 2;
            NodoReserva actual = ordenada.get(medio);
            int comparacion = actual.getIdReserva().compareToIgnoreCase(objetivo);

            if (comparacion == 0) {
                return actual;
            } else if (comparacion < 0) {
                inicio = medio + 1;
            } else {
                fin = medio - 1;
            }
        }
        return null;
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
            boolean condicion;
            if ("precio".equals(criterio)) {
                condicion = lista.get(j).getPrecioTotal() <= pivote.getPrecioTotal();
            } else if ("id".equals(criterio)) {
                condicion = lista.get(j).getIdReserva().compareToIgnoreCase(pivote.getIdReserva()) <= 0;
            } else {
                condicion = lista.get(j).getHoraInicio().compareTo(pivote.getHoraInicio()) <= 0;
            }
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

    // --- MÉTODOS GLOBALES PARA EL ROL ADMINISTRADOR ---

    public static List<NodoReserva> obtenerTodasLasReservas(String criterioOrden) {
        List<NodoReserva> todas = listaReservas.mostrarReservas();
        if (criterioOrden != null && !criterioOrden.isEmpty() && todas.size() > 1) {
            quickSort(todas, 0, todas.size() - 1, criterioOrden);
        }
        return todas;
    }

    public static List<NodoReserva> obtenerTodaLaCola() {
        return colaEspera.mostrarCola();
    }

    public static NodoReserva busquedaBinariaGlobalPorId(String idBuscado) {
        if (idBuscado == null || idBuscado.trim().isEmpty()) {
            return null;
        }
        List<NodoReserva> ordenada = obtenerTodasLasReservas("id");
        if (ordenada.isEmpty()) {
            return null;
        }

        int inicio = 0;
        int fin = ordenada.size() - 1;
        String objetivo = idBuscado.trim().toUpperCase();

        while (inicio <= fin) {
            int medio = inicio + (fin - inicio) / 2;
            NodoReserva actual = ordenada.get(medio);
            int comparacion = actual.getIdReserva().compareToIgnoreCase(objetivo);

            if (comparacion == 0) {
                return actual;
            } else if (comparacion < 0) {
                inicio = medio + 1;
            } else {
                fin = medio - 1;
            }
        }
        return null;
    }
}