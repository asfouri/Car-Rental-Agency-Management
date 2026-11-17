<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<c:set var="pageTitle" value="Inscription"/>
<%@ include file="/WEB-INF/views/layout/header.jsp" %>

<section class="card auth-card wide">
    <h1>Créer un compte client</h1><p class="muted">Réservez en ligne et suivez vos factures.</p>
    <form class="form-grid" action="${base}/register-submit" method="post"><input type="hidden" name="_csrf" value="${csrf}"><div class="fields two"><label>Nom<input type="text" name="lastName" value="<c:out value="${param.lastName}"/>" required maxlength="80" autocomplete="family-name"></label>
    <label>Prénom<input type="text" name="firstName" value="<c:out value="${param.firstName}"/>" required maxlength="80" autocomplete="given-name"></label></div>
    <label>Email<input type="email" name="email" value="<c:out value="${param.email}"/>" required maxlength="254" autocomplete="email"></label>
    <div class="fields two"><label>Téléphone<input type="tel" name="phone" value="<c:out value="${param.phone}"/>" maxlength="30" autocomplete="tel"></label>
    <label>N° de permis<input type="text" name="licence" value="<c:out value="${param.licence}"/>" maxlength="80"></label></div>
    <div class="fields two"><label>Mot de passe<input type="password" name="password" required minlength="8" autocomplete="new-password"></label>
    <label>Confirmation<input type="password" name="confirmation" required minlength="8" autocomplete="new-password"></label></div>
    <button class="primary" type="submit">Créer mon compte</button></form>
    <p>Déjà inscrit ? <a href="${base}/login">Se connecter</a></p>
</section>
<%@ include file="/WEB-INF/views/layout/footer.jsp" %>
