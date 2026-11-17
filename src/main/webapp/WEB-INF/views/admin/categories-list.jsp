<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<c:set var="pageTitle" value="Catégories"/>
<%@ include file="/WEB-INF/views/layout/header.jsp" %>
<div class="title-row section-heading"><h1>Catégories de véhicules</h1><a href="${base}/admin-category" class="primary">Nouvelle catégorie</a></div><section class="card"><div class="table-wrap"><table><thead><tr><th scope="col">Nom</th><th scope="col">Description</th><th scope="col">Véhicules</th><th scope="col">Actions</th></tr></thead><tbody><c:forEach items="${categories}" var="c"><tr><td><c:out value="${c.name}"/></td><td><c:out value="${c.description}"/></td><td><c:out value="${counts[c.id]}"/></td><td><div class="actions"><a href="${base}/admin-category?id=${c.id}" class="secondary">Modifier</a><form method="post" class="inline" action="${base}/admin-category-delete" data-confirm="Supprimer cette catégorie ?"><input type="hidden" name="_csrf" value="${csrf}"><input type="hidden" name="id" value="<c:out value="${c.id}"/>"><button type="submit" class="danger">Supprimer</button></form></div></td></tr></c:forEach></tbody></table></div><c:if test="${empty categories}"><p class="empty">Aucune catégorie.</p></c:if></section>
<%@ include file="/WEB-INF/views/layout/footer.jsp" %>
