<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<c:set var="pageTitle" value="Espace agent"/>
<%@ include file="/WEB-INF/views/layout/header.jsp" %>

<section class="dashboard-heading">
    <div class="dashboard-title"><span class="eyebrow">ESPACE AGENT</span><h1>Bonjour, <c:out value="${account.fullName}"/></h1><p>Voici les opérations à suivre aujourd’hui.</p></div>
    <div class="actions agent-shortcuts"><a class="secondary" href="${base}/agent-fleet">Gérer la flotte</a><a class="primary" href="${base}/agent-reservations">Préparer un départ</a></div>
</section>

<section class="metrics dashboard-metrics" aria-label="Indicateurs d’activité">
    <article class="card metric-card metric-active"><div class="metric-top"><span class="metric-label">Départs à préparer</span><span class="metric-icon" aria-hidden="true">↗</span></div><strong class="metric-value"><c:out value="${upcomingPickups}"/></strong><span class="metric-note">Aujourd’hui et jours à venir</span></article>
    <article class="card metric-card metric-occupancy"><div class="metric-top"><span class="metric-label">Locations en cours</span><span class="metric-icon" aria-hidden="true">▣</span></div><strong class="metric-value"><c:out value="${activeRentalCount}"/></strong><span class="metric-note">À suivre jusqu’au retour</span></article>
    <article class="card metric-card metric-late"><div class="metric-top"><span class="metric-label">Retours en retard</span><span class="metric-icon" aria-hidden="true">!</span></div><strong class="metric-value alert-number"><c:out value="${lateRentals}"/></strong><span class="metric-note">Vérifiez les retours attendus</span></article>
    <article class="card metric-card metric-revenue"><div class="metric-top"><span class="metric-label">Véhicules disponibles</span><span class="metric-icon" aria-hidden="true">✓</span></div><strong class="metric-value"><c:out value="${availableVehicles}"/></strong><span class="metric-note">Dans la flotte active</span></article>
</section>

<section class="agent-queues">
    <article class="card queue-card">
        <header class="analytics-header"><div><span class="eyebrow">PROCHAINES OPÉRATIONS</span><h2>Départs à préparer</h2></div><a class="text-link" href="${base}/agent-reservations">Tout voir →</a></header>
        <c:choose><c:when test="${empty pickups}"><p class="empty">Aucun départ confirmé à venir.</p></c:when><c:otherwise><div class="queue-list"><c:forEach items="${pickups}" var="booking"><div class="queue-row"><div><strong><c:out value="${booking.vehicle.name}"/></strong><span>R-<c:out value="${booking.id}"/> · <c:out value="${booking.customer.fullName}"/></span></div><div class="queue-action"><time datetime="<c:out value="${booking.pickupDate}"/>"><c:out value="${booking.pickupDate}"/></time><a class="secondary" href="${base}/agent-pickup?id=${booking.id}">Préparer</a></div></div></c:forEach></div></c:otherwise></c:choose>
    </article>
    <article class="card queue-card">
        <header class="analytics-header"><div><span class="eyebrow">RETOURS</span><h2>Locations en cours</h2></div><a class="text-link" href="${base}/agent-rentals">Tout voir →</a></header>
        <c:choose><c:when test="${empty rentals}"><p class="empty">Aucune location en cours.</p></c:when><c:otherwise><div class="queue-list"><c:forEach items="${rentals}" var="rental"><div class="queue-row"><div><strong><c:out value="${rental.reservation.vehicle.name}"/></strong><span>L-<c:out value="${rental.id}"/> · <c:out value="${rental.reservation.customer.fullName}"/></span></div><div class="queue-action"><c:choose><c:when test="${today.isAfter(rental.reservation.plannedReturnDate)}"><span class="badge late">En retard</span></c:when><c:otherwise><time datetime="<c:out value="${rental.reservation.plannedReturnDate}"/>">Retour <c:out value="${rental.reservation.plannedReturnDate}"/></time></c:otherwise></c:choose><a class="secondary" href="${base}/agent-return?id=${rental.id}">Enregistrer le retour</a></div></div></c:forEach></div></c:otherwise></c:choose>
    </article>
</section>

<%@ include file="/WEB-INF/views/layout/footer.jsp" %>
