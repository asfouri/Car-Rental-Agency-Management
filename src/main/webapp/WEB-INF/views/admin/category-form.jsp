<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<c:set var="pageTitle" value="Catégorie"/>
<%@ include file="/WEB-INF/views/layout/header.jsp" %>
<a href="${base}/admin-categories" class="back">← Catégories</a><section class="card"><h1>${empty category ? 'Nouvelle catégorie' : 'Modifier la catégorie'}</h1><form method="post" class="form-grid" action="${base}/admin-category-save" ><input type="hidden" name="_csrf" value="${csrf}"><input type="hidden" name="id" value="<c:out value="${category.id}"/>"><label>Nom<input name="name" type="text" value="<c:out value="${(pageContext.request.method == 'POST' ? param.name : (category.name))}"/>" required maxlength="80"></label><label>Description<textarea name="description" maxlength="500"><c:out value="${(pageContext.request.method == 'POST' ? param.description : (category.description))}"/></textarea></label><div class="actions"><button type="submit" class="primary">Enregistrer</button><a href="${base}/admin-categories" class="secondary">Annuler</a></div></form></section>
<%@ include file="/WEB-INF/views/layout/footer.jsp" %>
