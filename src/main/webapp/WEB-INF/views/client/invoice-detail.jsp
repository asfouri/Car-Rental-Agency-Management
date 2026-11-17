<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<c:set var="pageTitle" value="Facture"/>
<%@ include file="/WEB-INF/views/layout/header.jsp" %>

<article class="card invoice">
    <div class="title-row"><h1>Facture <c:out value="${invoice.invoiceNumber}"/></h1>
        <c:if test="${invoice.lateDays > 0}"><span class="badge late">En retard : <c:out value="${invoice.lateDays}"/> j</span></c:if>
    </div>
    <p class="muted"><c:out value="${invoice.rental.reservation.customer.fullName}"/> · <c:out value="${invoice.rental.reservation.vehicle.name}"/>
        · Location L-<c:out value="${invoice.rental.id}"/> · Émise le <c:out value="${invoice.issuedAt.toLocalDate()}"/></p>
    <div class="table-wrap"><table><thead><tr><th scope="col">Désignation</th><th scope="col">Quantité</th><th scope="col">Prix unitaire</th><th scope="col">Montant</th></tr></thead><tbody><tr><td>Location</td><td><c:out value="${invoice.plannedRentalDays}"/> j</td><td><fmt:formatNumber value="${invoice.vehicleDailyRate}" minFractionDigits="2" maxFractionDigits="2"/></td><td><fmt:formatNumber value="${invoice.rentalAmount}" minFractionDigits="2" maxFractionDigits="2"/></td></tr><c:forEach items="${invoice.rental.reservation.equipmentLines}" var="line"><tr><td><c:out value="${line.equipment.name}"/></td><td><c:out value="${line.quantity}"/> × <c:out value="${invoice.plannedRentalDays}"/> j</td><td><fmt:formatNumber value="${line.bookedDailyPrice}" minFractionDigits="2" maxFractionDigits="2"/></td><td><fmt:formatNumber value="${line.bookedDailyPrice * line.quantity * invoice.plannedRentalDays}" minFractionDigits="2" maxFractionDigits="2"/></td></tr></c:forEach><tr><td>Pénalité de retard</td><td><c:out value="${invoice.lateDays}"/> j</td><td><c:out value="${invoice.lateFeeRatePct}"/> % / j</td><td><fmt:formatNumber value="${invoice.lateFeeAmount}" minFractionDigits="2" maxFractionDigits="2"/></td></tr></tbody></table></div>
    <dl class="totals">
        <div><dt>Sous-total hors TVA</dt><dd><fmt:formatNumber value="${invoice.subtotal}" minFractionDigits="2" maxFractionDigits="2"/> <c:out value="${invoice.currencyCode}"/></dd></div>
        <div><dt>TVA (<c:out value="${invoice.vatRatePct}"/> %)</dt><dd><fmt:formatNumber value="${invoice.vatAmount}" minFractionDigits="2" maxFractionDigits="2"/> <c:out value="${invoice.currencyCode}"/></dd></div>
        <div><dt>Total TTC</dt><dd><fmt:formatNumber value="${invoice.totalAmount}" minFractionDigits="2" maxFractionDigits="2"/> <c:out value="${invoice.currencyCode}"/></dd></div>
    </dl>
    <button type="button" class="primary no-print" data-print>Imprimer / Enregistrer en PDF</button>
</article>
<%@ include file="/WEB-INF/views/layout/footer.jsp" %>
