<%@ include file="../layout/header.jsp" %>
<a href="catalogue.action" style="color: #666; text-decoration: none;">&larr; Retour au catalogue</a>
<div style="display: flex; gap: 30px; margin-top: 20px;">
    <div style="flex: 1;">
        <div style="height: 400px; background: #ddd; border-radius: 8px; display: flex; align-items: center; justify-content: center; color: #777;">Photo du véhicule</div>
    </div>
    <div style="flex: 1;">
        <h1 style="margin-top: 0;">${vehicule.marque} ${vehicule.modele}</h1>
        <span class="status-available" style="font-size: 14px;">${vehicule.statut}</span>
        <ul style="list-style: none; padding: 0; margin: 20px 0; line-height: 2;">
            <li><strong>Catégorie :</strong> SUV</li>
            <li><strong>Places :</strong> ${vehicule.places}</li>
            <li><strong>Carburant :</strong> ${vehicule.carburant}</li>
            <li><strong>Boîte :</strong> ${vehicule.boite}</li>
        </ul>
        <h2 style="color: #1a1a1a;">${vehicule.tarifJour} MAD <span style="font-size: 14px; color: #666; font-weight: normal;">/ jour</span></h2>
        <div class="card" style="margin-top: 20px;">
            <h3>Réserver ce véhicule</h3>
            <form action="#" method="post">
                <div style="display: flex; gap: 10px; margin-bottom: 15px;">
                    <div style="flex: 1;"><label>Date de départ</label><input type="date" style="width: 100%; padding: 8px;"></div>
                    <div style="flex: 1;"><label>Date de retour</label><input type="date" style="width: 100%; padding: 8px;"></div>
                </div>
                <button type="button" class="btn" style="width: 100%;">Confirmer la réservation</button>
            </form>
        </div>
    </div>
</div>
<%@ include file="../layout/footer.jsp" %>