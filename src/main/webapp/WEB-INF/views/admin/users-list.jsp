<%@ include file="../layout/header.jsp" %>
<div class="card">
    <div style="display: flex; justify-content: space-between; align-items: center;">
        <h2 style="margin: 0;">Gestion des Utilisateurs</h2>
        <button class="btn">+ Nouvel utilisateur</button>
    </div>
    <table>
        <thead><tr><th>Nom complet</th><th>Email</th><th>Rôle</th><th>Actions</th></tr></thead>
        <tbody>
            <c:forEach items="${utilisateurs}" var="u">
                <tr>
                    <td><strong>${u.prenom} ${u.nom}</strong></td>
                    <td>${u.email}</td>
                    <td><span style="background: #e2e3e5; padding: 3px 8px; border-radius: 12px; font-size: 12px;">${u.role}</span></td>
                    <td><button style="color:blue; background:none; border:none; cursor:pointer;">Modifier</button> <button style="color:red; background:none; border:none; cursor:pointer;">Supprimer</button></td>
                </tr>
            </c:forEach>
        </tbody>
    </table>
</div>
<%@ include file="../layout/footer.jsp" %>