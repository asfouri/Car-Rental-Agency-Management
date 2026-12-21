<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<c:set var="pageTitle" value="Pick-up"/>
<%@ include file="/WEB-INF/views/layout/header.jsp" %>
<a href="${base}/agent-reservations" class="back">← Réservations</a><section class="card">
<h1>Pick-up · R-<c:out value="${reservation.id}"/></h1>
<p class="muted"><c:out value="${reservation.vehicle.name}"/> · <c:out value="${reservation.customer.fullName}"/> · <c:out value="${reservation.pickupDate}"/> au <c:out value="${reservation.plannedReturnDate}"/></p>
<form method="post" class="form-grid" action="${base}/agent-pickup-save" ><input type="hidden" name="_csrf" value="${csrf}"><input type="hidden" name="id" value="<c:out value="${reservation.id}"/>"><div class="fields two"><label>Kilométrage au départ<input name="mileage" type="number" value="<c:out value="${(pageContext.request.method == 'POST' ? param.mileage : (reservation.vehicle.currentMileage))}"/>" required min="${reservation.vehicle.currentMileage}"><small class="muted">Minimum : ${reservation.vehicle.currentMileage} km (compteur actuel)</small></label><label>Carburant au départ (%)<input name="fuel" type="number" value="<c:out value="${(pageContext.request.method == 'POST' ? param.fuel : (100))}"/>" required min="0" max="100" step="0.01"></label></div><label>Remarques sur le véhicule<textarea name="notes" maxlength="4000"><c:out value="${param.notes}"/></textarea></label><div class="actions"><button type="submit" class="primary">Créer le contrat de location</button></div></form></section>
<%@ include file="/WEB-INF/views/layout/footer.jsp" %>
