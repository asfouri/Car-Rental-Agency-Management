<%@ include file="../layout/header.jsp" %>
<div class="card">
    <div style="display: flex; justify-content: space-between; align-items: center;">
        <h2 style="margin: 0;">Catégories de véhicules</h2>
        <button class="btn">+ Nouvelle catégorie</button>
    </div>
    <c:if test="${not empty errorMessage}">
        <div style="color: red; background: #ffebee; padding: 10px; border-radius: 4px; margin-top: 15px;">${errorMessage}</div>
    </c:if>
    <table>
        <thead><tr><th>Nom</th><th>Description</th><th>Actions</th></tr></thead>
        <tbody>
            <c:forEach items="${categories}" var="c">
                <tr>
                    <td><strong>${c.nom}</strong></td>
                    <td>${c.description}</td>
                    <td><button style="color:blue; background:none; border:none; cursor:pointer;">Modifier</button> <button style="color:red; background:none; border:none; cursor:pointer;">Supprimer</button></td>
                </tr>
            </c:forEach>
        </tbody>
    </table>
</div>
<%@ include file="../layout/footer.jsp" %>