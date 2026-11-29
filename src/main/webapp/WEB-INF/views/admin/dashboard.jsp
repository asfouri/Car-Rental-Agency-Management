<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<c:set var="pageTitle" value="Dashboard"/>
<%@ include file="/WEB-INF/views/layout/header.jsp" %>

<section class="dashboard-heading">
    <div class="dashboard-title">
        <span class="eyebrow">VUE D’ENSEMBLE</span>
        <h1>Tableau de bord</h1>
        <p>Suivez les revenus et l’activité de votre flotte.</p>
    </div>
    <form method="get" class="dashboard-period" action="${base}/admin-dashboard">
        <label for="dashboard-year">Année</label>
        <div class="dashboard-period-controls">
            <input id="dashboard-year" name="year" type="number" value="<c:out value="${report.year}"/>" required min="1000" max="9998">
            <button type="submit" class="primary">Afficher</button>
        </div>
    </form>
</section>

<section class="metrics dashboard-metrics" aria-label="Indicateurs clés">
    <article class="card metric-card metric-revenue">
        <div class="metric-top"><span class="metric-label">Revenu du mois</span><span class="metric-icon" aria-hidden="true">↗</span></div>
        <strong class="metric-value"><fmt:formatNumber value="${report.monthRevenue}" minFractionDigits="2" maxFractionDigits="2"/> <span><c:out value="${report.currency}"/></span></strong>
        <span class="metric-note">Période sélectionnée</span>
    </article>
    <article class="card metric-card metric-active">
        <div class="metric-top"><span class="metric-label">Locations en cours</span><span class="metric-icon" aria-hidden="true">▣</span></div>
        <strong class="metric-value"><c:out value="${report.activeRentals}"/></strong>
        <span class="metric-note">Véhicules actuellement loués</span>
    </article>
    <article class="card metric-card metric-occupancy">
        <div class="metric-top"><span class="metric-label">Taux d’occupation</span><span class="metric-icon" aria-hidden="true">◉</span></div>
        <strong class="metric-value"><c:out value="${report.occupancy}"/><span>%</span></strong>
        <span class="metric-note">Part de la flotte utilisée</span>
    </article>
    <article class="card metric-card metric-late">
        <div class="metric-top"><span class="metric-label">Locations en retard</span><span class="metric-icon" aria-hidden="true">!</span></div>
        <strong class="metric-value alert-number"><c:out value="${report.lateRentals}"/></strong>
        <span class="metric-note">À vérifier pour le suivi des retours</span>
    </article>
</section>

<section class="analytics-grid" aria-label="Analyse des revenus">
    <article class="card analytics-card">
        <header class="analytics-header">
            <div><span class="eyebrow">ÉVOLUTION</span><h2>Revenu par mois</h2></div>
            <span class="chart-unit"><c:out value="${report.currency}"/></span>
        </header>
        <div class="chart chart-monthly">
            <c:forEach items="${report.months}" var="entry"><div class="bar-row"><span class="bar-label"><c:out value="${entry.key}"/></span><meter min="0" max="${monthMax}" value="${entry.value}" aria-label="Revenu en <c:out value="${entry.key}"/>"></meter><strong><fmt:formatNumber value="${entry.value}" minFractionDigits="2" maxFractionDigits="2"/></strong></div></c:forEach>
            <c:if test="${empty report.months}"><p class="empty">Aucun revenu pour cette période.</p></c:if>
        </div>
    </article>
    <article class="card analytics-card">
        <header class="analytics-header">
            <div><span class="eyebrow">RÉPARTITION</span><h2>Revenu par catégorie</h2></div>
            <span class="chart-unit"><c:out value="${report.currency}"/></span>
        </header>
        <div class="chart chart-categories">
            <c:forEach items="${report.categories}" var="entry"><div class="bar-row"><span class="bar-label"><c:out value="${entry.key}"/></span><meter min="0" max="${categoryMax}" value="${entry.value}" aria-label="Revenu pour <c:out value="${entry.key}"/>"></meter><strong><fmt:formatNumber value="${entry.value}" minFractionDigits="2" maxFractionDigits="2"/></strong></div></c:forEach>
            <c:if test="${empty report.categories}"><p class="empty">Aucun revenu pour cette période.</p></c:if>
        </div>
    </article>
</section>

<section class="card operations-panel" aria-labelledby="operations-title">
    <header class="operations-header">
        <div><span class="eyebrow">SUIVI OPÉRATIONNEL</span><h2 id="operations-title">Flotte et départs à préparer</h2></div>
        <div class="actions">
            <a class="secondary" href="${base}/agent-reservations">Voir les départs</a>
            <a class="primary" href="${base}/agent-fleet">Gérer la flotte</a>
        </div>
    </header>
    <div class="operations-stats">
        <div><span>Véhicules dans la flotte</span><strong><c:out value="${report.fleetSize}"/></strong></div>
        <div><span>Disponibles</span><strong class="positive-number"><c:out value="${report.availableVehicles}"/></strong></div>
        <div><span>En maintenance</span><strong><c:out value="${report.maintenanceVehicles}"/></strong></div>
        <div><span>Départs confirmés à venir</span><strong><c:out value="${report.upcomingPickups}"/></strong></div>
    </div>
</section>

<%@ include file="/WEB-INF/views/layout/footer.jsp" %>
