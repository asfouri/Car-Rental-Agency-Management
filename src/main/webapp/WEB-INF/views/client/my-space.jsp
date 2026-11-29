<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<c:set var="pageTitle" value="Mon espace"/>
<%@ include file="/WEB-INF/views/layout/header.jsp" %>
<h1>Mon espace</h1>
<nav class="tabs" aria-label="Mon espace">
    <a href="${base}/client-reservations" class="${invoiceTab ? 'secondary' : 'primary'}">Réservations</a>
    <a href="${base}/client-invoices" class="${invoiceTab ? 'primary' : 'secondary'}">Factures</a>
</nav>
<section class="metrics dashboard-metrics customer-metrics" aria-label="Résumé de mon compte">
    <article class="card metric-card metric-active"><div class="metric-top"><span class="metric-label">Réservations à venir</span><span class="metric-icon" aria-hidden="true">↗</span></div><strong class="metric-value"><c:out value="${upcomingReservations}"/></strong><span class="metric-note">Confirmées, à partir d’aujourd’hui</span></article>
    <article class="card metric-card metric-occupancy"><div class="metric-top"><span class="metric-label">Locations en cours</span><span class="metric-icon" aria-hidden="true">▣</span></div><strong class="metric-value"><c:out value="${activeReservations}"/></strong><span class="metric-note">Véhicules actuellement loués</span></article>
    <article class="card metric-card metric-revenue"><div class="metric-top"><span class="metric-label">Factures disponibles</span><span class="metric-icon" aria-hidden="true">▤</span></div><strong class="metric-value"><c:out value="${invoiceCount}"/></strong><span class="metric-note">Documents de location</span></article>
</section>
<c:if test="${not invoiceTab and not empty nextReservation}">
    <section class="card next-booking" aria-labelledby="next-booking-title">
        <div><span class="eyebrow">PROCHAIN DÉPART</span><h2 id="next-booking-title"><c:out value="${nextReservation.vehicle.name}"/></h2><p>Réservation R-<c:out value="${nextReservation.id}"/> · départ le <strong><c:out value="${nextReservation.pickupDate}"/></strong></p></div>
        <a class="secondary" href="${base}/vehicle-detail?id=${nextReservation.vehicle.id}">Voir le véhicule</a>
    </section>
</c:if>
<c:choose><c:when test="${invoiceTab}"><section class="card"><h2>Mes factures</h2>
<div class="table-wrap"><table><thead><tr><th scope="col">N° facture</th><th scope="col">Réf. location</th><th scope="col">Date</th><th scope="col">Hors TVA</th><th scope="col">Pénalités</th><th scope="col">TVA</th><th scope="col">Total TTC</th><th scope="col"></th></tr></thead><tbody><c:forEach items="${invoices}" var="invoice"><tr><td><c:out value="${invoice.invoiceNumber}"/></td><td>L-<c:out value="${invoice.rental.id}"/></td><td><c:out value="${invoice.issuedAt.toLocalDate()}"/></td><td><fmt:formatNumber value="${invoice.subtotal}" minFractionDigits="2" maxFractionDigits="2"/></td><td><fmt:formatNumber value="${invoice.lateFeeAmount}" minFractionDigits="2" maxFractionDigits="2"/></td><td><fmt:formatNumber value="${invoice.vatAmount}" minFractionDigits="2" maxFractionDigits="2"/></td><td><fmt:formatNumber value="${invoice.totalAmount}" minFractionDigits="2" maxFractionDigits="2"/> <c:out value="${invoice.currencyCode}"/></td><td><a href="${base}/invoice?id=${invoice.id}" class="secondary">Voir le détail</a></td></tr></c:forEach></tbody></table></div>
<c:if test="${empty invoices}"><p class="empty">Aucune facture pour le moment.</p></c:if></section></c:when><c:otherwise><section class="card"><h2>Mes réservations</h2>
<div class="table-wrap"><table><thead><tr><th scope="col">Réf.</th><th scope="col">Véhicule</th><th scope="col">Départ</th><th scope="col">Retour prévu</th><th scope="col">Équipements</th><th scope="col">Statut</th><th scope="col"></th></tr></thead><tbody><c:forEach items="${reservations}" var="booking"><tr><td>R-<c:out value="${booking.id}"/></td><td><c:out value="${booking.vehicle.name}"/></td><td><c:out value="${booking.pickupDate}"/></td><td><c:out value="${booking.plannedReturnDate}"/></td><td><c:choose><c:when test="${empty booking.equipmentLines}">Aucun</c:when><c:otherwise><c:forEach items="${booking.equipmentLines}" var="line"><div><c:out value="${line.equipment.name}"/></div></c:forEach></c:otherwise></c:choose></td><td><c:choose><c:when test="${booking.status == 'PICKED_UP' and today.isAfter(booking.plannedReturnDate)}"><span class="badge late">En retard</span></c:when><c:otherwise><span class="badge ${booking.status}"><c:out value="${labels[booking.status]}"/></span></c:otherwise></c:choose></td><td><c:if test="${booking.status == 'CONFIRMED'}"><form class="" action="${base}/client-cancel" method="post" data-confirm="Annuler cette réservation ?"><input type="hidden" name="_csrf" value="${csrf}"><input type="hidden" name="id" value="<c:out value="${booking.id}"/>"><button class="secondary" type="submit">Annuler</button></form></c:if></td></tr></c:forEach></tbody></table></div>
<c:if test="${empty reservations}"><p class="empty">Aucune réservation pour le moment.</p></c:if></section></c:otherwise></c:choose>
<%@ include file="/WEB-INF/views/layout/footer.jsp" %>
