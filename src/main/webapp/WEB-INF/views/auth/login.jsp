<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<c:set var="pageTitle" value="Connexion"/>
<%@ include file="/WEB-INF/views/layout/header.jsp" %>

<section class="card auth-card">
    <h1>Connexion</h1><p class="muted">Accédez à votre espace AutoLoc.</p>
    <form class="form-grid" action="${base}/login-submit" method="post"><input type="hidden" name="_csrf" value="${csrf}"><label>Email<input type="email" name="email" value="<c:out value="${param.email}"/>" required maxlength="254" autocomplete="username"></label>
    <label>Mot de passe<input type="password" name="password" required autocomplete="current-password"></label>
    <button class="primary" type="submit">Se connecter</button></form>
    <p>Pas encore de compte ? <a href="${base}/register">Créer un compte client</a></p>
</section>
<%@ include file="/WEB-INF/views/layout/footer.jsp" %>
