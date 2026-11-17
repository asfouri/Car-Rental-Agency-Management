<%@ include file="../layout/header.jsp" %>
<div style="display: flex; gap: 20px;">
    <div style="width: 250px;">
        <div class="card">
            <h3 style="margin-top:0;">Filtres</h3>
            <form action="catalogue.action" method="get">
                <div style="margin-bottom: 15px;">
                    <label style="font-size: 14px; font-weight: bold;">Catégorie</label>
                    <select name="categorie" style="width: 100%; padding: 8px; margin-top: 5px; border: 1px solid #ccc; border-radius: 4px;">
                        <option value="">Toutes</option>
                        <option value="SUV">SUV</option>
                        <option value="Citadine">Citadine</option>
                        <option value="Économique">Économique</option>
                    </select>
                </div>
                <button type="submit" class="btn" style="width: 100%;">Rechercher</button>
            </form>
        </div>
    </div>
    <div style="flex: 1;">
        <h2 style="margin-top:0;">Catalogue</h2>
        <p style="color: #666;">${vehicules.size()} véhicules trouvés.</p>
        <div style="display: grid; grid-template-columns: repeat(auto-fill, minmax(280px, 1fr)); gap: 20px;">
            <c:forEach items="${vehicules}" var="v">
                <div class="card" style="padding: 15px;">
                    <div style="height: 150px; background: #eee; border-radius: 4px; display: flex; align-items: center; justify-content: center; color: #aaa; margin-bottom: 15px;">[Photo]</div>
                    <div style="display: flex; justify-content: space-between;">
                        <h3 style="margin: 0 0 10px 0;">${v.marque} ${v.modele}</h3>
                        <span class="status-${v.statut == 'Disponible' ? 'available' : 'rented'}">${v.statut}</span>
                    </div>
                    <p style="margin: 0 0 10px 0; font-size: 14px; color: #555;">${v.carburant} • ${v.boite} • ${v.places} places</p>
                    <p style="font-weight: bold; font-size: 18px; margin: 0 0 15px 0;">${v.tarifJour} MAD / jour</p>
                    <a href="vehicle-detail.action?id=${v.id}" class="btn" style="display: block; text-align: center;">Voir et réserver</a>
                </div>
            </c:forEach>
        </div>
    </div>
</div>
<%@ include file="../layout/footer.jsp" %>