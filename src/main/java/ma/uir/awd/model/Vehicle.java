package ma.uir.awd.model;
public class Vehicle {
    private Long id; private String marque, modele, carburant, boite, statut, photo; private int places; private double tarifJour;
    public Long getId() { return id; } public void setId(Long id) { this.id = id; }
    public String getMarque() { return marque; } public void setMarque(String marque) { this.marque = marque; }
    public String getModele() { return modele; } public void setModele(String modele) { this.modele = modele; }
    public String getCarburant() { return carburant; } public void setCarburant(String carburant) { this.carburant = carburant; }
    public String getBoite() { return boite; } public void setBoite(String boite) { this.boite = boite; }
    public String getStatut() { return statut; } public void setStatut(String statut) { this.statut = statut; }
    public String getPhoto() { return photo; } public void setPhoto(String photo) { this.photo = photo; }
    public int getPlaces() { return places; } public void setPlaces(int places) { this.places = places; }
    public double getTarifJour() { return tarifJour; } public void setTarifJour(double tarifJour) { this.tarifJour = tarifJour; }
}