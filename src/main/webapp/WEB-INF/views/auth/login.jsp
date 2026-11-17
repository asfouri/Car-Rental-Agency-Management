<%@ include file="../layout/header.jsp" %>
<div class="card" style="max-width: 400px; margin: 50px auto;">
    <h2>Connexion</h2>
    <c:if test="${not empty errorMessage}"><div style="color:red; margin-bottom:10px;">${errorMessage}</div></c:if>
    <form action="login.action" method="post">
        <div style="margin-bottom: 15px;">
            <label>Email</label>
            <input type="email" name="email" required style="width: 100%; padding: 10px; margin-top: 5px; border: 1px solid #ccc; border-radius: 4px;">
        </div>
        <div style="margin-bottom: 20px;">
            <label>Mot de passe</label>
            <input type="password" name="password" required style="width: 100%; padding: 10px; margin-top: 5px; border: 1px solid #ccc; border-radius: 4px;">
        </div>
        <button type="submit" class="btn" style="width: 100%;">Se connecter</button>
    </form>
</div>
<%@ include file="../layout/footer.jsp" %>