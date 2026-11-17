<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<c:set var="pageTitle" value="Maintenance"/>
<%@ include file="/WEB-INF/views/layout/header.jsp" %>
<a href="${base}/agent-fleet" class="back">← Flotte</a>
<h1>Journal de maintenance</h1><p class="muted"><c:out value="${vehicle.name}"/> · <c:out value="${vehicle.licencePlate}"/></p>
<div class="split">
<section class="card"><div class="table-wrap"><table><thead><tr><th scope="col">Date</th><th scope="col">Type</th><th scope="col">Coût</th><th scope="col">Kilométrage</th><th scope="col">Remarques</th></tr></thead><tbody><c:forEach items="${records}" var="record"><tr><td><c:out value="${record.performedOn}"/></td><td><c:out value="${record.maintenanceType}"/></td><td><fmt:formatNumber value="${record.cost}" minFractionDigits="2" maxFractionDigits="2"/> MAD</td><td><c:out value="${record.mileage}"/></td><td><c:out value="${record.notes}"/></td></tr></c:forEach></tbody></table></div><c:if test="${empty records}"><p class="empty">Aucune opération enregistrée.</p></c:if></section>
<section class="card"><h2>Ajouter une opération</h2><form method="post" class="form-grid" action="${base}/agent-maintenance-save" ><input type="hidden" name="_csrf" value="${csrf}"><input type="hidden" name="id" value="<c:out value="${vehicle.id}"/>"><label>Date<input name="date" type="date" value="<c:out value="${(pageContext.request.method == 'POST' ? param.date : (today))}"/>" required max="${today}"></label><label>Type<input name="type" type="text" value="<c:out value="${param.type}"/>" required maxlength="100"></label><div class="fields two"><label>Coût (MAD)<input name="cost" type="number" value="<c:out value="${param.cost}"/>" min="0" step="0.01" required></label><label>Kilométrage<input name="mileage" type="number" value="<c:out value="${(pageContext.request.method == 'POST' ? param.mileage : (vehicle.currentMileage))}"/>" required min="0"></label></div><label>Remarques<textarea name="notes" maxlength="4000"><c:out value="${param.notes}"/></textarea></label><button type="submit" class="primary">Ajouter</button></form></section>
</div>
<%@ include file="/WEB-INF/views/layout/footer.jsp" %>
