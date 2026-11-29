<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<c:set var="pageTitle" value="Accueil"/>
<%@ include file="/WEB-INF/views/layout/header.jsp" %>

<section class="hero">
    <div class="hero-main">
        <div class="hero-copy">
            <span class="eyebrow">AUTOLOC · COLLECTION PRESTIGE</span>
            <h1>L’élégance de la route, en toute simplicité.</h1>
            <p>Découvrez une sélection de véhicules premium pour vos déplacements au Maroc.</p>
            <a class="hero-link" href="${base}/catalogue">Explorer la collection <span aria-hidden="true">↗</span></a>
        </div>
        <div class="hero-visual" role="img" aria-label="Berline premium de la collection AutoLoc">
            <span></span><div class="hero-visual-label"><strong>Votre prochain départ</strong><small>Une expérience de location soignée</small></div>
        </div>
    </div>
    <form class="hero-search" action="${base}/catalogue" method="get"><div class="fields">
        <label>Date de départ<input type="date" name="start"></label><label>Date de retour<input type="date" name="end"></label>
        <label>Catégorie<select name="category"><option value="">Toutes les catégories</option><c:forEach items="${categories}" var="categoryOption"><option value="${categoryOption.id}" <c:if test="${0 == categoryOption.id}">selected</c:if>><c:out value="${categoryOption.name}"/></option></c:forEach></select></label>
        <button class="primary" type="submit"><span aria-hidden="true">⌕</span> Rechercher</button>
    </div></form>
</section>
<div class="section-intro section-heading"><div><span class="eyebrow"><c:choose><c:when test="${personalizedRecommendations}">SÉLECTION PERSONNALISÉE</c:when><c:when test="${popularRecommendations}">LES PLUS LOUÉS</c:when><c:otherwise>SÉLECTION AUTOLOC</c:otherwise></c:choose></span><h2><c:choose><c:when test="${personalizedRecommendations}">Recommandé pour vous</c:when><c:when test="${popularRecommendations}">Les modèles préférés des clients</c:when><c:otherwise>Découvrez les véhicules disponibles</c:otherwise></c:choose></h2><c:if test="${personalizedRecommendations}"><p class="recommendation-note">Selon vos locations passées et votre budget.</p></c:if></div><a href="${base}/catalogue" class="text-link">Voir toute la collection <span aria-hidden="true">→</span></a></div>
<section class="vehicle-grid featured">
    <c:forEach items="${vehicles}" var="vehicle"><%@ include file="/WEB-INF/views/vehicles/vehicle-card.jspf" %></c:forEach>
    <c:if test="${empty vehicles}"><p class="muted">Aucun véhicule au catalogue.</p></c:if>
</section>
<%@ include file="/WEB-INF/views/layout/footer.jsp" %>
