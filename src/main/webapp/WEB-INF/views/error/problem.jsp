<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<c:set var="pageTitle" value="Demande impossible"/>
<%@ include file="/WEB-INF/views/layout/header.jsp" %>
<section class="card"><h1>Impossible de traiter cette demande</h1><c:if test="${empty error}"><p>Une erreur est survenue. Réessayez dans un instant.</p></c:if><a href="${base}/home" class="secondary">Retour à l’accueil</a></section>
<%@ include file="/WEB-INF/views/layout/footer.jsp" %>
