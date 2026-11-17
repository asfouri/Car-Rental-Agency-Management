<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<c:set var="pageTitle" value="Dashboard"/>
<%@ include file="/WEB-INF/views/layout/header.jsp" %>

<div class="title-row section-heading"><h1>Tableau de bord</h1>
<form method="get" class="fields" action="${base}/admin-dashboard"><label>Année<input name="year" type="number" value="<c:out value="${report.year}"/>" required min="1000" max="9998"></label><button type="submit" class="primary">Afficher</button></form></div>
<div class="metrics">
<section class="card"><p>Revenu du mois</p><strong><fmt:formatNumber value="${report.monthRevenue}" minFractionDigits="2" maxFractionDigits="2"/> <c:out value="${report.currency}"/></strong></section>
<section class="card"><p>Locations en cours</p><strong><c:out value="${report.activeRentals}"/></strong></section>
<section class="card"><p>Taux d’occupation</p><strong><c:out value="${report.occupancy}"/> %</strong></section>
<section class="card"><p>Locations en retard</p><strong class="alert-number"><c:out value="${report.lateRentals}"/></strong></section></div>
<div class="split"><section class="card"><h2>Revenu par mois</h2><div class="chart">
<c:forEach items="${report.months}" var="entry"><div class="bar-row"><span><c:out value="${entry.key}"/></span><meter min="0" max="${monthMax}" value="${entry.value}" aria-label="<c:out value="${entry.key}"/>"></meter><strong><fmt:formatNumber value="${entry.value}" minFractionDigits="2" maxFractionDigits="2"/></strong></div></c:forEach>
<c:if test="${empty report.months}"><p class="empty">Aucun revenu pour cette période.</p></c:if></div></section><section class="card"><h2>Revenu par catégorie</h2><div class="chart">
<c:forEach items="${report.categories}" var="entry"><div class="bar-row"><span><c:out value="${entry.key}"/></span><meter min="0" max="${categoryMax}" value="${entry.value}" aria-label="<c:out value="${entry.key}"/>"></meter><strong><fmt:formatNumber value="${entry.value}" minFractionDigits="2" maxFractionDigits="2"/></strong></div></c:forEach>
<c:if test="${empty report.categories}"><p class="empty">Aucun revenu pour cette période.</p></c:if></div></section></div>
<%@ include file="/WEB-INF/views/layout/footer.jsp" %>
