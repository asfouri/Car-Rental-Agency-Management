<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="auto" tagdir="/WEB-INF/tags" %>
<c:set var="pageTitle" value="Réserver"/>
<%@ include file="/WEB-INF/views/layout/header.jsp" %>

<a href="${base}/catalogue" class="back">← Retour au catalogue</a>
<div class="split">
    <section class="card">
        <auto:vehiclePhoto vehicle="${vehicle}"/>
        <div class="title-row section-heading"><h1><c:out value="${vehicle.name}"/></h1><span class="badge ${vehicle.status}"><c:out value="${labels[vehicle.status]}"/></span></div>
        <dl class="details">
            <div><dt>Catégorie</dt><dd><c:out value="${vehicle.category.name}"/></dd></div>
            <div><dt>Carburant</dt><dd><c:out value="${labels[vehicle.fuelType]}"/></dd></div>
            <div><dt>Boîte</dt><dd><c:out value="${labels[vehicle.gearbox]}"/></dd></div>
            <div><dt>Places</dt><dd><c:out value="${vehicle.seats}"/></dd></div>
            <div><dt>Kilométrage</dt><dd><c:out value="${vehicle.currentMileage}"/> km</dd></div>
            <div><dt>Tarif</dt><dd><fmt:formatNumber value="${vehicle.dailyRate}" minFractionDigits="2" maxFractionDigits="2"/> MAD / jour</dd></div>
        </dl>
    </section>
    <section class="card"><h2>Réserver ce véhicule</h2>
        <c:choose>
            <c:when test="${vehicle.status == 'MAINTENANCE'}"><p class="message error">Ce véhicule est en maintenance.</p>
                <c:if test="${not empty alternative}">
                    <c:url var="alternativeUrl" value="/vehicle-detail"><c:param name="id" value="${alternative.id}"/><c:param name="start" value="${param.start}"/><c:param name="end" value="${param.end}"/></c:url>
                    <p class="message success" role="status">Un exemplaire identique est disponible :
                        <a href="<c:out value="${alternativeUrl}"/>"><c:out value="${alternative.name}"/> · <fmt:formatNumber value="${alternative.dailyRate}" minFractionDigits="2" maxFractionDigits="2"/> MAD / jour</a></p>
                </c:if></c:when>
            <c:when test="${empty account}"><p>Connectez-vous à votre compte client pour réserver.</p><a href="${base}/login" class="primary">Se connecter</a></c:when>
            <c:when test="${account.customer}">
                <c:if test="${not empty alternative}">
                    <c:url var="alternativeUrl" value="/vehicle-detail"><c:param name="id" value="${alternative.id}"/><c:param name="start" value="${param.start}"/><c:param name="end" value="${param.end}"/></c:url>
                    <p class="message success" role="status">Un exemplaire identique est libre sur ces dates :
                        <a href="<c:out value="${alternativeUrl}"/>"><c:out value="${alternative.name}"/> · <fmt:formatNumber value="${alternative.dailyRate}" minFractionDigits="2" maxFractionDigits="2"/> MAD / jour</a></p>
                </c:if>
                <form class="form-grid" action="${base}/client-book" method="post" data-rate="${vehicle.dailyRate}"><input type="hidden" name="_csrf" value="${csrf}"><input type="hidden" name="id" value="<c:out value="${vehicle.id}"/>">
                <div class="fields two"><label>Date de départ<input type="date" name="start" value="<c:out value="${param.start}"/>" required></label><label>Date de retour<input type="date" name="end" value="<c:out value="${param.end}"/>" required></label></div>
                <p class="muted">Location de 30 jours maximum, réservable jusqu’à un an à l’avance.</p>
                <fieldset><legend>Équipements optionnels</legend>
                <c:forEach items="${availableEquipment}" var="item"><label class="check choice"><input type="checkbox" name="equipment" value="${item.id}" data-price="${item.dailyPrice}">
                    <span><c:out value="${item.name}"/></span><strong><fmt:formatNumber value="${item.dailyPrice}" minFractionDigits="2" maxFractionDigits="2"/> MAD / j</strong></label></c:forEach>
                <c:if test="${empty availableEquipment}"><p class="muted">Aucun équipement proposé actuellement.</p></c:if>
                </fieldset>
                <output class="estimate" data-estimate hidden></output>
                <button class="primary" type="submit">Confirmer la réservation</button></form>
            </c:when>
            <c:otherwise><p class="muted">La réservation en ligne est réservée aux comptes clients.</p></c:otherwise>
        </c:choose>
    </section>
</div>
<%@ include file="/WEB-INF/views/layout/footer.jsp" %>
