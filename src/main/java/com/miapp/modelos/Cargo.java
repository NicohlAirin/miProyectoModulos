package com.miapp.modelos;

public class Cargo {
    private int idCargo;
    private String nombreCargo;

    public Cargo(int idCargo, String nombreCargo) {
        this.idCargo = idCargo;
        this.nombreCargo = nombreCargo;
    }

    public int getIdCargo() { return idCargo; }
    public String getNombreCargo() { return nombreCargo; }
}
