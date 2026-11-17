<%@ include file="../layout/header.jsp" %>
<h1>Tableau de bord</h1>
<div style="display: grid; grid-template-columns: repeat(4, 1fr); gap: 20px; margin-top: 20px;">
    <div class="card"><p style="color: #666; margin:0;">Revenu du mois</p><h2 style="margin: 10px 0 0 0;">86 400 MAD</h2></div>
    <div class="card"><p style="color: #666; margin:0;">Locations en cours</p><h2 style="margin: 10px 0 0 0;">14</h2></div>
    <div class="card"><p style="color: #666; margin:0;">Taux d'occupation</p><h2 style="margin: 10px 0 0 0;">72 %</h2></div>
    <div class="card" style="border: 1px solid #d9534f;"><p style="color: #d9534f; margin:0;">Locations en retard</p><h2 style="margin: 10px 0 0 0; color: #d9534f;">3</h2></div>
</div>
<%@ include file="../layout/footer.jsp" %>