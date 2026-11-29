<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<c:set var="pageTitle" value="Catalogue"/>
<%@ include file="/WEB-INF/views/layout/header.jsp" %>

<div class="catalog-layout">
    <aside class="card"><h2>Filtres</h2>
        <form class="form-grid" action="${base}/catalogue" method="get"><label>Catégorie<select name="category" ><option value="">Toutes</option><c:forEach items="${categories}" var="categoryOption"><option value="${categoryOption.id}" <c:if test="${param.category == categoryOption.id}">selected</c:if>><c:out value="${categoryOption.name}"/></option></c:forEach></select></label>
        <label>Carburant<select name="fuel" ><option value="">Tous</option><option value="PETROL" <c:if test="${param.fuel == 'PETROL'}">selected</c:if>>Essence</option>
<option value="DIESEL" <c:if test="${param.fuel == 'DIESEL'}">selected</c:if>>Diesel</option>
<option value="HYBRID" <c:if test="${param.fuel == 'HYBRID'}">selected</c:if>>Hybride</option>
<option value="ELECTRIC" <c:if test="${param.fuel == 'ELECTRIC'}">selected</c:if>>Électrique</option>
<option value="OTHER" <c:if test="${param.fuel == 'OTHER'}">selected</c:if>>Autre</option></select></label>
        <label>Boîte de vitesses<select name="gearbox" ><option value="">Toutes</option><option value="MANUAL" <c:if test="${param.gearbox == 'MANUAL'}">selected</c:if>>Manuelle</option>
<option value="AUTOMATIC" <c:if test="${param.gearbox == 'AUTOMATIC'}">selected</c:if>>Automatique</option></select></label>
        <div class="fields two"><label>Prix min<input type="number" name="min" value="<c:out value="${param.min}"/>" min="0" step="0.01"></label><label>Prix max<input type="number" name="max" value="<c:out value="${param.max}"/>" min="0" step="0.01"></label></div>
        <label>Disponible du<input type="date" name="start" value="<c:out value="${param.start}"/>"></label><label>Jusqu’au<input type="date" name="end" value="<c:out value="${param.end}"/>"></label>
        <button class="primary" type="submit">Rechercher</button><a href="${base}/catalogue" class="secondary">Réinitialiser</a></form>
    </aside>
    <section>
        <div class="title-row"><h1>Catalogue</h1></div>
        <c:if test="${not empty recommendedVehicles}">
            <section class="recommendation-section" aria-labelledby="recommendations-title">
                <div class="recommendation-heading"><div><span class="eyebrow"><c:choose><c:when test="${personalizedRecommendations}">SÉLECTION PERSONNALISÉE</c:when><c:when test="${popularRecommendations}">LES PLUS LOUÉS</c:when><c:otherwise>SÉLECTION DISPONIBLE</c:otherwise></c:choose></span><h2 id="recommendations-title"><c:choose><c:when test="${personalizedRecommendations}">Recommandé pour vous</c:when><c:when test="${popularRecommendations}">Les modèles préférés des clients</c:when><c:otherwise>À découvrir</c:otherwise></c:choose></h2></div><span class="recommendation-note"><c:choose><c:when test="${personalizedRecommendations}">Selon vos locations et votre budget</c:when><c:when test="${popularRecommendations}">Classés selon les locations passées</c:when><c:otherwise>Véhicules disponibles en premier</c:otherwise></c:choose></span></div>
                <div class="vehicle-grid recommendations-grid"><c:forEach items="${recommendedVehicles}" var="vehicle"><%@ include file="/WEB-INF/views/vehicles/vehicle-card.jspf" %></c:forEach></div>
            </section>
        </c:if>
        <c:if test="${not empty otherVehicles}"><div class="catalog-results-heading"><h2>Tous les véhicules</h2><span><c:out value="${otherVehicleCount}"/> autres modèles</span></div><div class="vehicle-grid"><c:forEach items="${otherVehicles}" var="vehicle"><%@ include file="/WEB-INF/views/vehicles/vehicle-card.jspf" %></c:forEach></div></c:if>
        <c:if test="${empty vehicles and empty error}"><p class="card">Aucun véhicule ne correspond à ces filtres.</p></c:if>
    </section>
</div>
<%@ include file="/WEB-INF/views/layout/footer.jsp" %>
