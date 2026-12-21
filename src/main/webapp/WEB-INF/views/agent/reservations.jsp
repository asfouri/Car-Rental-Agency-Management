<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<c:set var="pageTitle" value="Réservations et locations"/>
<%@ include file="/WEB-INF/views/layout/header.jsp" %>

<h1>${route == 'agent-rentals' ? 'Locations' : 'Réservations'}</h1>
<nav class="tabs" aria-label="Locations et réservations">
<a href="${base}/agent-reservations" class="${route == 'agent-reservations' ? 'primary' : 'secondary'}">À remettre</a>
<a href="${base}/agent-rentals" class="${route == 'agent-rentals' ? 'primary' : 'secondary'}">En cours</a>
<a href="${base}/agent-history" class="${route == 'agent-history' ? 'primary' : 'secondary'}">${account.admin ? 'Historique' : 'Mon historique'}</a>
</nav>
<c:choose>
<c:when test="${route == 'agent-reservations'}">
<section class="card"><div class="table-wrap"><table><thead><tr><th scope="col">Réf.</th><th scope="col">Client</th><th scope="col">Véhicule</th><th scope="col">Départ</th><th scope="col">Retour prévu</th><th scope="col"></th></tr></thead><tbody><c:forEach items="${reservations}" var="r"><tr><td>R-<c:out value="${r.id}"/></td><td><c:out value="${r.customer.fullName}"/></td><td><c:out value="${r.vehicle.name}"/></td><td><c:out value="${r.pickupDate}"/></td><td><c:out value="${r.plannedReturnDate}"/><c:if test="${today.isAfter(r.pickupDate)}"> <span class="badge late">${today.isBefore(r.plannedReturnDate) ? 'Départ en retard' : 'Non présenté'}</span></c:if></td><td><div class="actions"><c:if test="${today.isBefore(r.plannedReturnDate)}"><a href="${base}/agent-pickup?id=${r.id}" class="primary">Pick-up</a></c:if><form method="post" class="inline" action="${base}/agent-reservation-cancel" data-confirm="Annuler la réservation R-${r.id} ?"><input type="hidden" name="_csrf" value="${csrf}"><input type="hidden" name="id" value="<c:out value="${r.id}"/>"><button type="submit" class="danger">Annuler</button></form></div></td></tr></c:forEach></tbody></table></div><c:if test="${empty reservations}"><p class="empty">Aucune réservation à remettre.</p></c:if></section>
</c:when>
<c:when test="${route == 'agent-rentals'}">
<section class="card"><div class="table-wrap"><table><thead><tr><th scope="col">Réf.</th><th scope="col">Client</th><th scope="col">Véhicule</th><th scope="col">Départ</th><th scope="col">Retour prévu</th><th scope="col">Statut</th><th scope="col"></th></tr></thead><tbody><c:forEach items="${rentals}" var="r"><tr><td>L-<c:out value="${r.id}"/></td><td><c:out value="${r.reservation.customer.fullName}"/></td><td><c:out value="${r.reservation.vehicle.name}"/></td><td><c:out value="${r.pickupAt.toLocalDate()}"/></td><td><c:out value="${r.reservation.plannedReturnDate}"/></td><td><c:choose><c:when test="${today.isAfter(r.reservation.plannedReturnDate) and r.status == 'ACTIVE'}"><span class="badge late">En retard</span></c:when><c:otherwise><span class="badge ${r.status}"><c:out value="${labels[r.status]}"/></span></c:otherwise></c:choose></td><td><a href="${base}/agent-return?id=${r.id}" class="primary">Enregistrer le retour</a></td></tr></c:forEach></tbody></table></div><c:if test="${empty rentals}"><p class="empty">Aucune location en cours.</p></c:if></section>
</c:when>
<c:otherwise>
<section class="card"><div class="table-wrap"><table><thead><tr><th scope="col">Réf.</th><th scope="col">Client</th><th scope="col">Véhicule</th><th scope="col">Départ</th><th scope="col">Retour réel</th><th scope="col">Statut</th></tr></thead><tbody><c:forEach items="${history}" var="r"><tr><td>L-<c:out value="${r.id}"/></td><td><c:out value="${r.reservation.customer.fullName}"/></td><td><c:out value="${r.reservation.vehicle.name}"/></td><td><c:out value="${r.pickupAt.toLocalDate()}"/></td><td><c:choose><c:when test="${empty r.returnedAt}">—</c:when><c:otherwise><c:out value="${r.returnedAt.toLocalDate()}"/></c:otherwise></c:choose></td><td><c:choose><c:when test="${today.isAfter(r.reservation.plannedReturnDate) and r.status == 'ACTIVE'}"><span class="badge late">En retard</span></c:when><c:otherwise><span class="badge ${r.status}"><c:out value="${labels[r.status]}"/></span></c:otherwise></c:choose></td></tr></c:forEach></tbody></table></div><c:if test="${empty history}"><p class="empty">L’historique est vide.</p></c:if></section>
</c:otherwise>
</c:choose>
<%@ include file="/WEB-INF/views/layout/footer.jsp" %>
