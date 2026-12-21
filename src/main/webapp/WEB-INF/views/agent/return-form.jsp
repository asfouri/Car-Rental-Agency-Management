<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<c:set var="pageTitle" value="Retour"/>
<%@ include file="/WEB-INF/views/layout/header.jsp" %>
<a href="${base}/agent-rentals" class="back">← Locations</a><section class="card">
<h1>Retour · L-<c:out value="${rental.id}"/></h1>
<p class="muted"><c:out value="${rental.reservation.vehicle.name}"/> · <c:out value="${rental.reservation.customer.fullName}"/> · Retour prévu le <c:out value="${rental.reservation.plannedReturnDate}"/></p>
<form method="post" class="form-grid" action="${base}/agent-return-save" ><input type="hidden" name="_csrf" value="${csrf}"><input type="hidden" name="id" value="<c:out value="${rental.id}"/>"><div class="fields three"><label>Date et heure du retour<input name="returnedAt" type="datetime-local" value="<c:out value="${(pageContext.request.method == 'POST' ? param.returnedAt : (now))}"/>" required step="1"></label><label>Kilométrage au retour<input name="mileage" type="number" value="<c:out value="${(pageContext.request.method == 'POST' ? param.mileage : (rental.pickupMileage))}"/>" required min="${rental.pickupMileage}"><small class="muted">Minimum : ${rental.pickupMileage} km (relevé au départ)</small></label><label>Carburant au retour (%)<input name="fuel" type="number" value="<c:out value="${param.fuel}"/>" required min="0" max="100" step="0.01"></label></div><div class="actions"><button type="submit" class="primary">Enregistrer le retour et générer la facture</button><a href="${base}/agent-rentals" class="secondary">Annuler</a></div></form></section>
<%@ include file="/WEB-INF/views/layout/footer.jsp" %>
