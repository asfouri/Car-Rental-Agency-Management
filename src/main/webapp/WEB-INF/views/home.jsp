<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<c:set var="pageTitle" value="Accueil"/>
<%@ include file="/WEB-INF/views/layout/header.jsp" %>

<section class="card hero">
    <h1>Louez la voiture qui vous convient</h1>
    <p class="muted">Réservez en ligne, récupérez au comptoir, payez à la restitution.</p>
    <form class="" action="${base}/catalogue" method="get"><div class="fields"><label>Date de départ<input type="date" name="start"></label><label>Date de retour<input type="date" name="end"></label>
    <label>Catégorie<select name="category" ><option value="">Toutes les catégories</option><c:forEach items="${categories}" var="categoryOption"><option value="${categoryOption.id}" <c:if test="${0 == categoryOption.id}">selected</c:if>><c:out value="${categoryOption.name}"/></option></c:forEach></select></label><button class="primary" type="submit">Rechercher</button></div></form>
</section>
<div class="title-row section-heading"><h2>Véhicules à la une</h2><a href="${base}/catalogue">Voir tout le catalogue</a></div>
<section class="vehicle-grid featured">
    <c:forEach items="${vehicles}" var="vehicle"><%@ include file="/WEB-INF/views/vehicles/vehicle-card.jspf" %></c:forEach>
    <c:if test="${empty vehicles}"><p class="muted">Aucun véhicule au catalogue.</p></c:if>
</section>
<%@ include file="/WEB-INF/views/layout/footer.jsp" %>
