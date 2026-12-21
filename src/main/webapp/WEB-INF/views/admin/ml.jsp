<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<c:set var="pageTitle" value="Machine learning"/>
<%@ include file="/WEB-INF/views/layout/header.jsp" %>
<section class="ml-heading">
    <div><span class="eyebrow">AIDE À LA DÉCISION</span><h1>Prévision de la demande</h1><p>Anticipez les locations à venir pour mieux planifier votre flotte.</p></div>
    <form action="${base}/admin-ml-train" method="post" class="ml-train-form">
        <input type="hidden" name="_csrf" value="${csrf}">
        <button class="primary" type="submit">Entraîner et prévoir</button>
        <span>Prévision des 4 prochaines semaines</span>
    </form>
    <c:if test="${not empty successfulRun.modelFilePath}">
    <form action="${base}/admin-ml-refresh" method="post" class="ml-train-form">
        <input type="hidden" name="_csrf" value="${csrf}">
        <button class="secondary" type="submit">Actualiser les prévisions</button>
        <span>Recharge le modèle enregistré, sans réentraîner</span>
    </form>
    </c:if>
</section>

<c:if test="${not empty latestRun and latestRun.status == 'FAILED'}">
    <section class="message error" role="status"><strong>Entraînement non terminé.</strong> <c:out value="${latestRun.errorMessage}"/></section>
</c:if>

<c:choose>
    <c:when test="${empty successfulRun}">
        <section class="card ml-empty-state">
            <span class="ml-empty-icon" aria-hidden="true">↗</span>
            <h2>Votre première prévision</h2>
            <p>Le modèle analysera les locations passées par semaine et par catégorie. Il vérifiera ensuite ses résultats sur les dernières semaines et les comparera à une prévision de référence.</p>
            <p class="muted">Un historique d’au moins 16 semaines est nécessaire pour entraîner le modèle.</p>
        </section>
    </c:when>
    <c:otherwise>
        <section class="metrics dashboard-metrics ml-metrics" aria-label="Qualité du modèle">
            <article class="card metric-card metric-active"><div class="metric-top"><span class="metric-label">Erreur moyenne du modèle (MAE)</span><span class="metric-icon" aria-hidden="true">↘</span></div><strong class="metric-value"><fmt:formatNumber value="${successfulRun.mae}" minFractionDigits="2" maxFractionDigits="2"/></strong><span class="metric-note">Locations d’écart par prévision testée</span></article>
            <article class="card metric-card metric-occupancy"><div class="metric-top"><span class="metric-label">Référence (MAE)</span><span class="metric-icon" aria-hidden="true">≈</span></div><strong class="metric-value"><fmt:formatNumber value="${successfulRun.baselineMae}" minFractionDigits="2" maxFractionDigits="2"/></strong><span class="metric-note"><c:out value="${successfulRun.baselineAlgorithm}"/></span></article>
            <article class="card metric-card metric-revenue"><div class="metric-top"><span class="metric-label">Erreur quadratique du modèle (RMSE)</span><span class="metric-icon" aria-hidden="true">√</span></div><strong class="metric-value"><fmt:formatNumber value="${successfulRun.rmse}" minFractionDigits="2" maxFractionDigits="2"/></strong><span class="metric-note">Locations d’écart, pénalise davantage les grandes erreurs</span></article>
            <article class="card metric-card"><div class="metric-top"><span class="metric-label">Référence (RMSE)</span><span class="metric-icon" aria-hidden="true">≈</span></div><strong class="metric-value"><fmt:formatNumber value="${successfulRun.baselineRmse}" minFractionDigits="2" maxFractionDigits="2"/></strong><span class="metric-note">Indicateur à comparer au RMSE du modèle</span></article>
        </section>
        <p class="ml-evaluation-note">Évaluation chronologique sur <strong><c:out value="${successfulRun.testSamples}"/> semaines</strong> ; entraînement sur <strong><c:out value="${successfulRun.trainSamples}"/> semaines historiques</strong>.</p>

        <section class="card ml-forecast-card">
            <header class="analytics-header"><div><span class="eyebrow">PRÉVISION</span><h2>Locations attendues par catégorie</h2></div><span class="chart-unit">4 SEMAINES</span></header>
            <div class="table-wrap"><table><thead><tr><th scope="col">Catégorie</th><th scope="col">Semaine du</th><th scope="col">Locations prévues</th></tr></thead><tbody>
                <c:forEach items="${forecasts}" var="forecast"><tr><td><strong><c:out value="${forecast.category.name}"/></strong></td><td><c:out value="${forecast.weekStart}"/></td><td><strong><fmt:formatNumber value="${forecast.predictedRentals}" minFractionDigits="2" maxFractionDigits="2"/></strong></td></tr></c:forEach>
            </tbody></table></div>
            <p class="ml-method-note">Modèle : <c:out value="${successfulRun.algorithm}"/> · qualité mesurée sur une validation chronologique. Une MAE plus faible indique une meilleure précision.</p>
            <p class="ml-method-note"><c:choose><c:when test="${not empty successfulRun.modelFilePath}">Modèle enregistré le <c:out value="${successfulRun.finishedAt.toLocalDate()}"/> (un fichier par catégorie) : <code><c:out value="${successfulRun.modelFilePath}"/></code></c:when><c:otherwise>Modèle non enregistré : cet entraînement date d’avant l’enregistrement des modèles. Relancez l’entraînement.</c:otherwise></c:choose></p>
        </section>
    </c:otherwise>
</c:choose>

<c:if test="${not empty runs}">
    <section class="card ml-history-card">
        <header class="analytics-header"><div><span class="eyebrow">HISTORIQUE</span><h2>Entraînements récents</h2></div></header>
        <div class="table-wrap"><table><thead><tr><th scope="col">Date</th><th scope="col">Modèle</th><th scope="col">Statut</th><th scope="col">MAE</th><th scope="col">MAE de référence</th></tr></thead><tbody>
            <c:forEach items="${runs}" var="run"><tr><td><c:out value="${run.startedAt}"/></td><td><c:out value="${run.algorithm}"/></td><td><span class="badge ${run.status}"><c:out value="${run.status}"/></span><c:if test="${run.status == 'FAILED'}"><div class="ml-run-error"><c:out value="${run.errorMessage}"/></div></c:if></td><td><c:if test="${not empty run.mae}"><fmt:formatNumber value="${run.mae}" minFractionDigits="2" maxFractionDigits="2"/></c:if></td><td><c:if test="${not empty run.baselineMae}"><fmt:formatNumber value="${run.baselineMae}" minFractionDigits="2" maxFractionDigits="2"/></c:if></td></tr></c:forEach>
        </tbody></table></div>
    </section>
</c:if>
<%@ include file="/WEB-INF/views/layout/footer.jsp" %>
